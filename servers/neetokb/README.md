# NeetoKB MCP server

Search your knowledge base, draft articles, and schedule updates to your help center.

## Connect to NeetoKB

1. In your MCP client, add a remote server named `neetokb`. Choose **Streamable HTTP** and paste the server URL.

   ```text
   https://connect.neetokb.com/mcp/messages
   ```

2. Sign in to NeetoKB with OAuth. Enter your workspace subdomain when prompted. For `acme.neetokb.com`, enter `acme`.
3. Review the workspace and permissions, then approve access. For the examples below, leave **Create and update** and **Delete** unchecked.

See the [client setup guides](https://www.neeto.com/neetokb/mcp#connect-any-mcp-client) for Claude, ChatGPT, Cursor, Codex, and other clients.

## Connect with VS Code

For a new `.vscode/mcp.json` file, use the configuration below. If the file already has a `servers` object, add just the `neetokb` entry to it.

```json
{
  "servers": {
    "neetokb": {
      "type": "http",
      "url": "https://connect.neetokb.com/mcp/messages"
    }
  }
}
```

Save the file, open Copilot Chat in Agent mode, and try a prompt below. When your browser opens, sign in to NeetoKB and approve access.

## Try a read-only prompt

- Which published articles mention password resets? Include their links.
- List the articles scheduled for publication this week.

[Available tools](https://www.neeto.com/neetokb/mcp#neetokb-mcp-tools) · [Troubleshooting](https://www.neeto.com/neetokb/mcp#troubleshooting) · [Registry manifest](server.json) · [All Neeto servers](../../README.md)
