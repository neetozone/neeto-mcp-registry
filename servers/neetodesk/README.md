# NeetoDesk MCP server

Search support tickets, catch up on conversations, and draft replies for review.

## Connect to NeetoDesk

1. In your MCP client, add a remote server named `neetodesk`. Choose **Streamable HTTP** and paste the server URL.

   ```text
   https://connect.neetodesk.com/mcp/messages
   ```

2. Sign in to NeetoDesk with OAuth. Enter your workspace subdomain when prompted. For `acme.neetodesk.com`, enter `acme`.
3. Review the workspace and permissions, then approve access. For the examples below, leave **Create and update** and **Delete** unchecked.

See the [client setup guides](https://www.neeto.com/neetodesk/mcp#connect-any-mcp-client) for Claude, ChatGPT, Cursor, Codex, and other clients.

## Connect with VS Code

For a new `.vscode/mcp.json` file, use the configuration below. If the file already has a `servers` object, add just the `neetodesk` entry to it.

```json
{
  "servers": {
    "neetodesk": {
      "type": "http",
      "url": "https://connect.neetodesk.com/mcp/messages"
    }
  }
}
```

Save the file, open Copilot Chat in Agent mode, and try a prompt below. When your browser opens, sign in to NeetoDesk and approve access.

## Try a read-only prompt

- Which open tickets are assigned to me? Group them by priority.
- Summarize the latest conversation on my most recently updated ticket. What does the customer still need?

[Available tools](https://www.neeto.com/neetodesk/mcp#neetodesk-mcp-tools) · [Troubleshooting](https://www.neeto.com/neetodesk/mcp#troubleshooting) · [Registry manifest](server.json) · [All Neeto servers](../../README.md)
