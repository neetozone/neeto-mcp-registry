# NeetoCal MCP server

Check availability, book meetings, and reschedule appointments from your AI assistant.

Add `neetocal` as a remote MCP server using **Streamable HTTP**. All NeetoCal workspaces use the same URL.

```text
https://connect.neetocal.com/mcp/messages
```

## Choose how to authenticate

### Sign in with OAuth

Use OAuth to work with your own NeetoCal permissions. Leave the API key and authorization header unset. When your client opens a browser, enter your workspace subdomain (for example, `acme` for `acme.neetocal.com`). Review the workspace and approve access.

For read-only access, leave **Create and update** and **Delete** unchecked.

### Use a workspace API key

Use a key for automation that needs access to the entire workspace. **API keys skip individual role checks.** The read-only choices above apply only to OAuth.

1. [Create a key in your NeetoCal workspace](https://help.neetocal.com/articles/api-keys) under **Admin panel → API keys → Add API key**. Name the key, choose **General** if prompted for a type, set an expiry date, and save.
2. Store the key in your client's secret store or an environment variable. Keep it out of chats, shared files, and commits.
3. Configure your client to send `Authorization: Bearer <API_KEY>` with MCP requests. The key identifies the workspace, so you can skip browser sign-in. To switch back to OAuth, remove the API key configuration and reconnect.

## Choose your client

| Client | Authentication | Getting started |
| --- | --- | --- |
| [Claude](https://www.neeto.com/neetocal/ai-tools/neetocal-claude) | OAuth | Find NeetoCal in the Claude directory and select **Connect to Claude**. |
| [ChatGPT](https://www.neeto.com/neetocal/ai-tools/neetocal-chatgpt) | OAuth | In **Plugins**, select **Add → Add custom MCP server**. Enter `neetocal` and the server URL, keep OAuth selected, then create and install the plugin. |
| [Cursor](https://www.neeto.com/neetocal/ai-tools/neetocal-cursor) | OAuth or [API key](https://www.neeto.com/neetocal/ai-tools/neetocal-cursor#connect-with-an-api-key) | Add `neetocal` under `mcpServers` in `~/.cursor/mcp.json`. Set `url` to the server URL above and restart Cursor. For OAuth, select **Authenticate**. |
| [Claude Code](https://www.neeto.com/neetocal/ai-tools/neetocal-claude-code) | OAuth or [API key](https://www.neeto.com/neetocal/ai-tools/neetocal-claude-code#connect-with-an-api-key) | See the [Claude Code command](#claude-code) below. |
| [Codex](https://www.neeto.com/neetocal/ai-tools/neetocal-codex) | OAuth or API key | Use the [Codex example](#codex) below. |
| [VS Code](https://code.visualstudio.com/docs/agents/reference/mcp-configuration) | OAuth or API key | Use the [Copilot example](#vs-code-with-github-copilot) below. |

[More MCP clients](https://www.neeto.com/neetocal/mcp#connect-any-mcp-client)

### Claude Code

For OAuth, run this command in a terminal. The `user` scope makes the server available across your projects.

```sh
claude mcp add --transport http --scope user neetocal https://connect.neetocal.com/mcp/messages
```

Start Claude Code and select `neetocal` in `/mcp`. Follow the sign-in prompt.

### Codex

Add this section to `~/.codex/config.toml`, or update the existing `neetocal` section.

```toml
[mcp_servers.neetocal]
url = "https://connect.neetocal.com/mcp/messages"
```

- **OAuth** — Run `codex mcp login neetocal` and complete sign-in.
- **API key** — Set `NEETOCAL_API_KEY` to the key in the environment where Codex runs. Add `bearer_token_env_var = "NEETOCAL_API_KEY"` under the URL. Skip the login command.

Restart Codex if it was already running.

### VS Code with GitHub Copilot

For **OAuth**, open a Copilot chat in VS Code. Run **Chat: Open Customizations** from the Command Palette, choose **MCP Servers → Add Server**, and enter the HTTP URL above. Choose **Global → Copilot Global** for personal use and sign in when prompted.

For an **API key**, set `NEETOCAL_API_KEY` in the environment where Copilot runs. Use the following in `~/.copilot/mcp-config.json` (or `$COPILOT_HOME/mcp-config.json` if set). If `mcpServers` already exists, add only the `neetocal` entry.

```json
{
  "mcpServers": {
    "neetocal": {
      "type": "http",
      "url": "https://connect.neetocal.com/mcp/messages",
      "headers": {
        "Authorization": "Bearer ${NEETOCAL_API_KEY}"
      },
      "tools": ["*"]
    }
  }
}
```

## Try a read-only prompt in your client

- What bookings do I have today? Show the start time and meeting name for each one.
- List my meeting links and the duration options for each.

[Available tools](https://www.neeto.com/neetocal/mcp#neetocal-mcp-tools) · [Troubleshooting](https://www.neeto.com/neetocal/mcp#troubleshooting) · [Registry manifest](server.json) · [All Neeto servers](../../README.md)
