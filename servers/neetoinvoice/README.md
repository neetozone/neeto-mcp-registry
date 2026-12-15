# NeetoInvoice MCP server

Log time, check unbilled hours, and generate invoices for clients.

## Connect to NeetoInvoice

1. In your MCP client, add a remote server named `neetoinvoice`. Choose **Streamable HTTP** and paste the server URL.

   ```text
   https://connect.neetoinvoice.com/mcp/messages
   ```

2. Sign in to NeetoInvoice with OAuth. Enter your workspace subdomain when prompted. For `acme.neetoinvoice.com`, enter `acme`.
3. Review the workspace and permissions, then approve access. For the examples below, leave **Create and update** and **Delete** unchecked.

See the [client setup guides](https://www.neeto.com/neetoinvoice/mcp#connect-any-mcp-client) for Claude, ChatGPT, Cursor, Codex, and other clients.

## Connect with VS Code

For a new `.vscode/mcp.json` file, use the configuration below. If the file already has a `servers` object, add just the `neetoinvoice` entry to it.

```json
{
  "servers": {
    "neetoinvoice": {
      "type": "http",
      "url": "https://connect.neetoinvoice.com/mcp/messages"
    }
  }
}
```

Save the file, open Copilot Chat in Agent mode, and try a prompt below. When your browser opens, sign in to NeetoInvoice and approve access.

## Try a read-only prompt

- List my projects and the client for each one.
- Show the unbilled hours for each of my projects.

[Available tools](https://www.neeto.com/neetoinvoice/mcp#neetoinvoice-mcp-tools) · [Troubleshooting](https://www.neeto.com/neetoinvoice/mcp#troubleshooting) · [Registry manifest](server.json) · [All Neeto servers](../../README.md)
