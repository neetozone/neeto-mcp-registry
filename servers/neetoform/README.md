# NeetoForm MCP server

Find forms, review questions, and summarize the responses people have submitted.

## Connect to NeetoForm

1. In your MCP client, add a remote server named `neetoform`. Choose **Streamable HTTP** and paste the server URL.

   ```text
   https://connect.neetoform.com/mcp/messages
   ```

2. Sign in to NeetoForm with OAuth. Enter your workspace subdomain when prompted. For `acme.neetoform.com`, enter `acme`.
3. Review the workspace and permissions, then approve access. For the examples below, leave **Create and update** and **Delete** unchecked.

See the [client setup guides](https://www.neeto.com/neetoform/mcp#connect-any-mcp-client) for Claude, ChatGPT, Cursor, Codex, and other clients.

## Connect with VS Code

For a new `.vscode/mcp.json` file, use the configuration below. If the file already has a `servers` object, add just the `neetoform` entry to it.

```json
{
  "servers": {
    "neetoform": {
      "type": "http",
      "url": "https://connect.neetoform.com/mcp/messages"
    }
  }
}
```

Save the file, open Copilot Chat in Agent mode, and try a prompt below. When your browser opens, sign in to NeetoForm and approve access.

## Try a read-only prompt

- List my forms and show the submission count for each.
- Which questions are on my most recently created form?

[Available tools](https://www.neeto.com/neetoform/mcp#neetoform-mcp-tools) · [Troubleshooting](https://www.neeto.com/neetoform/mcp#troubleshooting) · [Registry manifest](server.json) · [All Neeto servers](../../README.md)
