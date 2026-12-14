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
