#!/usr/bin/env bash
set -euo pipefail
umask 077

mode=${1:-}
case "$mode" in
  validate) unset MCP_PRIVATE_KEY ;;
  publish)
    if [[ ${GH_BRANCH:-} != main || -n ${GH_PULL_REQUEST_NUMBER:-} ]]; then
      echo "Publishing requires a main branch build." >&2
      exit 1
    fi
    # Only the DNS login command needs the signing key.
    export -n MCP_PRIVATE_KEY
    ;;
  *) echo "Usage: $0 validate|publish" >&2; exit 1 ;;
esac

# Isolate the publisher's cached login and clean it up even on failure.
workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT
export HOME="$workdir" PATH="$workdir:$PATH"

sha=007ca578333b03b4c6d0e1b166932aadfcb2683c3e3d7da80d3d0edac3c5c9ae
curl -fsSL --retry 3 --max-time 120 -o "$workdir/publisher.tar.gz" \
  https://github.com/modelcontextprotocol/registry/releases/download/v1.8.30/mcp-publisher_linux_arm64.tar.gz
printf '%s  %s\n' "$sha" "$workdir/publisher.tar.gz" | sha256sum -c -
tar -xzf "$workdir/publisher.tar.gz" -C "$workdir" mcp-publisher

latest="$workdir/latest.json"
fetch_latest() {
  local name status
  name=$(jq -r '.name | @uri' "$1")
  status=$(curl -sS --retry 3 --max-time 30 -o "$latest" -w '%{http_code}' \
    "https://registry.modelcontextprotocol.io/v0.1/servers/$name/versions/latest?include_deleted=true")
  case "$status" in
    200) jq -e '._meta["io.modelcontextprotocol.registry/official"] |
           .status == "active" and .isLatest == true' "$latest" >/dev/null ;;
    404) jq -e '.status == 404' "$latest" >/dev/null ;;
    *) echo "$1: Registry lookup failed (HTTP $status)" >&2; exit 1 ;;
  esac
}

matches_latest() {
  jq -e --slurpfile candidate "$1" '.server == $candidate[0]' "$latest" >/dev/null
}

pending=()
for file in servers/*/server.json; do
  echo "Validating $file"
  product=${file%/server.json}
  [[ -f "$file" && ! -L "$file" && ! -L "$product" ]] || exit 1
  mcp-publisher validate "$file"
  jq -e --arg name "com.neeto/${product#servers/}" '.name == $name' "$file" >/dev/null || {
    echo "$file: expected name com.neeto/${product#servers/}" >&2
    exit 1
  }

  fetch_latest "$file"
  if matches_latest "$file"; then
    echo "Skipping $file (already published)"
    continue
  fi
  jq -e --slurpfile candidate "$file" '
    def version: .version | split(".") | map(tonumber);
    ($candidate[0].version | test("^(0|[1-9][0-9]*)([.](0|[1-9][0-9]*)){2}$")) and
    (.status == 404 or ($candidate[0] | version) > (.server | version))
  ' "$latest" >/dev/null || {
    echo "$file: use a higher MAJOR.MINOR.PATCH version for changed metadata" >&2
    exit 1
  }
  pending+=("$file")
done

if [[ $mode == validate || ${#pending[@]} == 0 ]]; then
  exit 0
fi

if [[ -z ${MCP_PRIVATE_KEY:-} ]]; then
  echo "Set MCP_PRIVATE_KEY in the NeetoCI publish job." >&2
  exit 1
fi
export MCP_PRIVATE_KEY
mcp-publisher login dns --domain neeto.com
unset MCP_PRIVATE_KEY

for file in "${pending[@]}"; do
  mcp-publisher publish --skip-existing "$file"
  for delay in 0 2 5 10; do
    sleep "$delay"
    fetch_latest "$file"
    if matches_latest "$file"; then
      echo "Verified $file as active and latest"
      continue 2
    fi
  done
  echo "$file: published listing does not match the latest Registry record" >&2
  exit 1
done
