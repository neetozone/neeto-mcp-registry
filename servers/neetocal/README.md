# NeetoCal MCP server

Check availability, book meetings, and reschedule appointments from your AI assistant.

## Connect to NeetoCal

1. In your MCP client, add a remote server named `neetocal`. Choose **Streamable HTTP** and paste the server URL.

   ```text
   https://connect.neetocal.com/mcp/messages
   ```

2. Sign in to NeetoCal with OAuth. Enter your workspace subdomain when prompted. For `acme.neetocal.com`, enter `acme`.
3. Review the workspace and permissions, then approve access. For the examples below, leave **Create and update** and **Delete** unchecked.

See the [client setup guides](https://www.neeto.com/neetocal/mcp#connect-any-mcp-client) for Claude, ChatGPT, Cursor, Codex, and other clients.

## Connect with VS Code

For a new `.vscode/mcp.json` file, use the configuration below. If the file already has a `servers` object, add just the `neetocal` entry to it.

```json
{
  "servers": {
    "neetocal": {
      "type": "http",
      "url": "https://connect.neetocal.com/mcp/messages"
    }
  }
}
```

Save the file, open Copilot Chat in Agent mode, and try a prompt below. When your browser opens, sign in to NeetoCal and approve access.

## Try a read-only prompt

- What bookings do I have today? Show the start time and meeting name for each one.
- List my meeting links and the duration options for each.

[Available tools](https://www.neeto.com/neetocal/mcp#neetocal-mcp-tools) · [Troubleshooting](https://www.neeto.com/neetocal/mcp#troubleshooting) · [Registry manifest](server.json) · [All Neeto servers](../../README.md)
