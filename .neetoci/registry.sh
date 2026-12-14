#!/usr/bin/env bash
set -euo pipefail
umask 077

die() { echo "$*" >&2; exit 1; }

[[ $# == 1 && ( $1 == validate || $1 == publish ) ]] || die "Usage: $0 validate|publish"

# Isolate the publisher's cached login and clean it up even on failure.
workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT
export HOME="$workdir" PATH="$workdir:$PATH"

sha=007ca578333b03b4c6d0e1b166932aadfcb2683c3e3d7da80d3d0edac3c5c9ae
curl -fsSL --retry 3 --max-time 120 -o "$workdir/publisher.tar.gz" \
  https://github.com/modelcontextprotocol/registry/releases/download/v1.8.30/mcp-publisher_linux_arm64.tar.gz
printf '%s  %s\n' "$sha" "$workdir/publisher.tar.gz" | sha256sum -c -
tar -xzf "$workdir/publisher.tar.gz" -C "$workdir" mcp-publisher

# Saves the Registry's latest record for a listing to $latest; succeeds if it equals the file.
latest="$workdir/latest.json"
published() {
  local name status
  name=$(jq -r '.name | @uri' "$1")
  status=$(curl -sS --retry 3 --max-time 30 -o "$latest" -w '%{http_code}' \
    "https://registry.modelcontextprotocol.io/v0.1/servers/$name/versions/latest?include_deleted=true")
  case "$status" in
    200) jq -e '._meta["io.modelcontextprotocol.registry/official"] |
           .status == "active" and .isLatest == true' "$latest" >/dev/null ||
           die "$1: latest Registry version is not active" ;;
    404) jq -e '.status == 404' "$latest" >/dev/null || die "$1: unexpected Registry 404 response" ;;
    *) die "$1: Registry lookup failed (HTTP $status)" ;;
  esac
  jq -e --slurpfile candidate "$1" '.server == $candidate[0]' "$latest" >/dev/null
}

pending=()
for file in servers/*/server.json; do
  echo "Validating $file"
  dir=${file%/server.json}
  name=com.neeto/${dir#servers/}
  [[ -f "$file" && ! -L "$file" && ! -L "$dir" ]] || die "$file: must be a regular file, not a symlink"
  mcp-publisher validate "$file"
  jq -e --arg name "$name" '.name == $name' "$file" >/dev/null || die "$file: expected name $name"

  if published "$file"; then
    echo "Skipping $file (already published)"
    continue
  fi
  jq -e --slurpfile candidate "$file" '
    def version: .version | split(".") | map(tonumber);
    ($candidate[0].version | test("^(0|[1-9][0-9]*)([.](0|[1-9][0-9]*)){2}$")) and
    (.status == 404 or ($candidate[0] | version) > (.server | version))
  ' "$latest" >/dev/null || die "$file: use a higher MAJOR.MINOR.PATCH version for changed metadata"
  pending+=("$file")
done

[[ $1 == publish && ${#pending[@]} -gt 0 ]] || exit 0

mcp-publisher login dns --domain neeto.com

for file in "${pending[@]}"; do
  mcp-publisher publish --skip-existing "$file"
  for delay in 0 2 5 10; do
    sleep "$delay"
    if published "$file"; then
      echo "Verified $file as active and latest"
      continue 2
    fi
  done
  die "$file: published listing does not match the latest Registry record"
done
