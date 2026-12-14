#!/usr/bin/env bash
set -euo pipefail
umask 077

# Only op needs the service account token. Keep it out of child processes.
op_token=${OP_SERVICE_ACCOUNT_TOKEN:-}
unset OP_SERVICE_ACCOUNT_TOKEN MCP_PRIVATE_KEY

# Isolate the publisher's cached login and remove it even if a release fails.
workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT
export HOME="$workdir" PATH="$workdir:$PATH"

case "$(uname -m)" in
  x86_64)
    arch=amd64
    publisher_sha=a0d546ee7d174b8c47465be5053df11992faf805cc13fb76720cb5c7b446247f
    op_sha=bf8618bc435d44f024459f31c7e6c55f7497dcc4f05caf0168c59edd1facc751
    ;;
  aarch64|arm64)
    arch=arm64
    publisher_sha=007ca578333b03b4c6d0e1b166932aadfcb2683c3e3d7da80d3d0edac3c5c9ae
    op_sha=1c346b87679da8e9457a0a2895501c5a3b9289f00f3bfdfdfdffd485eddf9857
    ;;
  *) echo "Unsupported runner architecture" >&2; exit 1 ;;
esac

download() {
  curl --fail --silent --show-error --location --retry 3 --max-time 120 "$1" -o "$2"
  printf '%s  %s\n' "$3" "$2" | sha256sum -c -
}

download "https://github.com/modelcontextprotocol/registry/releases/download/v1.8.30/mcp-publisher_linux_${arch}.tar.gz" \
  "$workdir/publisher.tar.gz" "$publisher_sha"
tar -xzf "$workdir/publisher.tar.gz" -C "$workdir" mcp-publisher

if [[ $1 == publish ]]; then
  download "https://cache.agilebits.com/dist/1P/op2/pkg/v2.43.0/op_linux_${arch}_v2.43.0.zip" \
    "$workdir/op.zip" "$op_sha"
  unzip -q "$workdir/op.zip" op -d "$workdir"
  export OP_SERVICE_ACCOUNT_TOKEN="$op_token"
fi

python3 .neetoci/registry.py "$1"
