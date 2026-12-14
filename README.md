# Neeto MCP Registry

This repository contains Neeto’s listings for the [Official MCP Registry](https://registry.modelcontextprotocol.io/).

## Add or update a listing

1. Create or edit `servers/<product>/server.json`. Use [NeetoForm](servers/neetoform/server.json) as an example. Its folder is `neetoform` and its Registry name is `com.neeto/neetoform`.
2. If the listing is already published, increase its version. For example, change `1.0.0` to `1.0.1` for a description fix.
3. Open a pull request. NeetoCI checks all listings and flags any changes that need a version bump.

When a `server.json` change lands on `main`, NeetoCI publishes all new and updated listings, skips unchanged ones, and verifies each published version.

Deleting a file leaves the public listing in place.

## Check a listing locally

Install [mcp-publisher](https://github.com/modelcontextprotocol/registry/releases/latest) and run this command from the repository root with your product’s file path.

```sh
mcp-publisher validate servers/neetoform/server.json
```

This checks the listing without publishing it.
