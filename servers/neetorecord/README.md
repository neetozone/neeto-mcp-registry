# NeetoRecord MCP server

Find videos by title or by what someone said, read transcripts, and organize recordings into folders.

## Connect to NeetoRecord

1. In your MCP client, add a remote server named `neetorecord`. Choose **Streamable HTTP** and paste the server URL.

   ```text
   https://connect.neetorecord.com/mcp/messages
   ```

2. Sign in to NeetoRecord with OAuth. Enter your workspace subdomain when prompted. For `acme.neetorecord.com`, enter `acme`.
3. Review the workspace and permissions, then approve access. For the examples below, leave **Create and update** and **Delete** unchecked.

See the [client setup guides](https://www.neeto.com/neetorecord/mcp#connect-any-mcp-client) for Claude, ChatGPT, Cursor, Codex, and other clients.

## Connect with VS Code

For a new `.vscode/mcp.json` file, use the configuration below. If the file already has a `servers` object, add just the `neetorecord` entry to it.

```json
{
  "servers": {
    "neetorecord": {
      "type": "http",
      "url": "https://connect.neetorecord.com/mcp/messages"
    }
  }
}
```

Save the file, open Copilot Chat in Agent mode, and try a prompt below. When your browser opens, sign in to NeetoRecord and approve access.

## Try a read-only prompt

- List my five most recent recordings with their titles and dates.
- Find recordings that mention onboarding and summarize the first matching transcript.

[Available tools](https://www.neeto.com/neetorecord/mcp#neetorecord-mcp-tools) · [Troubleshooting](https://www.neeto.com/neetorecord/mcp#troubleshooting) · [Registry manifest](server.json) · [All Neeto servers](../../README.md)
