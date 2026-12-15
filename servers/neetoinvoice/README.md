# NeetoInvoice MCP server

Log time, check unbilled hours, and generate invoices for clients.

Add `neetoinvoice` as a remote MCP server using **Streamable HTTP**. All NeetoInvoice workspaces use the same URL.

```text
https://connect.neetoinvoice.com/mcp/messages
```

## Choose how to authenticate

### Sign in with OAuth

Use OAuth to work with your own NeetoInvoice permissions. Leave the API key and authorization header unset. When your client opens a browser, enter your workspace subdomain (for example, `acme` for `acme.neetoinvoice.com`). Review the workspace and approve access.

For read-only access, leave **Create and update** and **Delete** unchecked.

### Use a workspace API key

Use a key for automation that needs access to the entire workspace. **API keys skip individual role checks.** The read-only choices above apply only to OAuth.

1. [Create a key in your NeetoInvoice workspace](https://help.neetoinvoice.com/articles/api-keys) under **Admin panel → API keys → Add API key**. Name the key, choose **General** if prompted for a type, set an expiry date, and save.
2. Store the key in your client's secret store or an environment variable. Keep it out of chats, shared files, and commits.
3. Configure your client to send `Authorization: Bearer <API_KEY>` with MCP requests. The key identifies the workspace, so you can skip browser sign-in. To switch back to OAuth, remove the API key configuration and reconnect.

## Choose your client

| Client | Authentication | Getting started |
| --- | --- | --- |
| [Claude](https://www.neeto.com/neetoinvoice/ai-tools/neetoinvoice-claude) | OAuth | Find NeetoInvoice in the Claude directory and select **Connect to Claude**. |
| [ChatGPT](https://www.neeto.com/neetoinvoice/ai-tools/neetoinvoice-chatgpt) | OAuth | In **Plugins**, select **Add → Add custom MCP server**. Enter `neetoinvoice` and the server URL, keep OAuth selected, then create and install the plugin. |
| [Cursor](https://www.neeto.com/neetoinvoice/ai-tools/neetoinvoice-cursor) | OAuth or [API key](https://www.neeto.com/neetoinvoice/ai-tools/neetoinvoice-cursor#connect-with-an-api-key) | Add `neetoinvoice` under `mcpServers` in `~/.cursor/mcp.json`. Set `url` to the server URL above and restart Cursor. For OAuth, select **Authenticate**. |
| [Claude Code](https://www.neeto.com/neetoinvoice/ai-tools/neetoinvoice-claude-code) | OAuth or [API key](https://www.neeto.com/neetoinvoice/ai-tools/neetoinvoice-claude-code#connect-with-an-api-key) | See the [Claude Code command](#claude-code) below. |
| [Codex](https://www.neeto.com/neetoinvoice/ai-tools/neetoinvoice-codex) | OAuth or API key | Use the [Codex example](#codex) below. |
| [VS Code](https://code.visualstudio.com/docs/agents/reference/mcp-configuration) | OAuth or API key | Use the [Copilot example](#vs-code-with-github-copilot) below. |

[More MCP clients](https://www.neeto.com/neetoinvoice/mcp#connect-any-mcp-client)

### Claude Code

For OAuth, run this command in a terminal. The `user` scope makes the server available across your projects.

```sh
claude mcp add --transport http --scope user neetoinvoice https://connect.neetoinvoice.com/mcp/messages
```

Start Claude Code and select `neetoinvoice` in `/mcp`. Follow the sign-in prompt.

### Codex

Add this section to `~/.codex/config.toml`, or update the existing `neetoinvoice` section.

```toml
[mcp_servers.neetoinvoice]
url = "https://connect.neetoinvoice.com/mcp/messages"
```

- **OAuth** — Run `codex mcp login neetoinvoice` and complete sign-in.
- **API key** — Set `NEETOINVOICE_API_KEY` to the key in the environment where Codex runs. Add `bearer_token_env_var = "NEETOINVOICE_API_KEY"` under the URL. Skip the login command.

Restart Codex if it was already running.

### VS Code with GitHub Copilot

For **OAuth**, open a Copilot chat in VS Code. Run **Chat: Open Customizations** from the Command Palette, choose **MCP Servers → Add Server**, and enter the HTTP URL above. Choose **Global → Copilot Global** for personal use and sign in when prompted.

For an **API key**, set `NEETOINVOICE_API_KEY` in the environment where Copilot runs. Use the following in `~/.copilot/mcp-config.json` (or `$COPILOT_HOME/mcp-config.json` if set). If `mcpServers` already exists, add only the `neetoinvoice` entry.

```json
{
  "mcpServers": {
    "neetoinvoice": {
      "type": "http",
      "url": "https://connect.neetoinvoice.com/mcp/messages",
      "headers": {
        "Authorization": "Bearer ${NEETOINVOICE_API_KEY}"
      },
      "tools": ["*"]
    }
  }
}
```

## Try a read-only prompt in your client

- List my projects and the client for each one.
- Show the unbilled hours for each of my projects.

[Available tools](https://www.neeto.com/neetoinvoice/mcp#neetoinvoice-mcp-tools) · [Troubleshooting](https://www.neeto.com/neetoinvoice/mcp#troubleshooting) · [Registry manifest](server.json) · [All Neeto servers](../../README.md)
