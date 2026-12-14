# Neeto MCP Registry

This repository contains Neeto's server configurations for the [Official MCP Registry](https://registry.modelcontextprotocol.io/).

Each product has a `servers/<product>/server.json` file. The directory name matches the part of the Registry name after `com.neeto/`. For example, [NeetoForm](servers/neetoform/server.json) uses `com.neeto/neetoform`.

## Validate configurations

Install [mcp-publisher](https://github.com/modelcontextprotocol/registry/releases/latest) and run this command from the repository root. Validation sends the public metadata to the Registry without publishing it.

```sh
(
  for file in servers/*/server.json; do
    mcp-publisher validate "$file" || exit 1
  done
)
```

## Release a listing

Add `servers/<product>/server.json` or edit the existing file. Use a stable
`MAJOR.MINOR.PATCH` version and increase it for every change to published metadata.
For example, change `1.0.0` to `1.0.1` when correcting a description.

NeetoCI runs [validation](.neetoci/validate.yml) on pull requests. It checks every
manifest against the official validator and compares it to the active Registry
listing. No login is needed.

A change to `servers/*/server.json` on `main` triggers [publishing](.neetoci/publish.yml).
Treat approval to merge as approval to publish. The job validates the whole
batch before signing in, skips identical listings and publishes each missing or
newer listing. It verifies the active latest record after each upload. Rerun a
failed job to pick up pending releases. Removing a file leaves its listing intact.

### One-time setup

1. Connect this repository to NeetoCI and require reviewed merges and a passing
   validation check on `main`. Complete [DNS verification](https://github.com/neetozone/neeto-mcp-registry/issues/2) for
   `neeto.com` and coordinate the [initial release](https://github.com/neetozone/neeto-mcp-registry/issues/3). The first
   publish run includes **all** missing listings.
2. Supply the 64-character Ed25519 hex seed as the NeetoCI environment variable
   `MCP_PRIVATE_KEY` only in trusted publishing jobs. NeetoCI project and global
   variables also reach PR jobs. The validation command unsets the key, but PR
   authors can change that command. Keep the key out of shared settings unless
   everyone who can run code in the project is trusted to publish.
