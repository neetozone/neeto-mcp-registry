# Neeto MCP servers

Connect your AI assistant to a Neeto workspace using the Model Context Protocol (MCP). Neeto hosts each server, so you can connect without cloning this repository or running a server locally.

## Connect a product

Choose a product for setup instructions and example prompts. If your client supports remote MCP servers, you can also copy the server URL directly into its settings.

| Setup guide | What you can do | Server URL |
| --- | --- | --- |
| [NeetoCal](servers/neetocal) | Check availability and reschedule bookings | `https://connect.neetocal.com/mcp/messages` |
| [NeetoDesk](servers/neetodesk) | Triage tickets and draft replies | `https://connect.neetodesk.com/mcp/messages` |
| [NeetoForm](servers/neetoform) | Find forms and summarize submissions | `https://connect.neetoform.com/mcp/messages` |
| [NeetoInvoice](servers/neetoinvoice) | Track time and invoice clients | `https://connect.neetoinvoice.com/mcp/messages` |
| [NeetoKB](servers/neetokb) | Search, draft, and publish articles | `https://connect.neetokb.com/mcp/messages` |
| [NeetoRecord](servers/neetorecord) | Find recordings and read transcripts | `https://connect.neetorecord.com/mcp/messages` |

## Choose how to connect

All six servers use **Streamable HTTP**. Use the URL above as written, even if your workspace has a different subdomain.

| Authentication | When to use it | Clients covered in the product guides |
| --- | --- | --- |
| OAuth | Sign in as yourself and choose what the assistant can do within your role. | Claude, ChatGPT, Claude Code, Codex, Cursor, VS Code |
| Workspace API key | Run automation that needs access to the entire workspace. | Claude Code, Codex, Cursor, VS Code |

For read-only access, use OAuth and leave **Create and update** and **Delete** unchecked. A workspace API key skips individual role checks. Keep it out of chats, shared configuration files, and commits.

Open a product guide above for API key instructions, client configuration examples, and sample prompts.

## Maintain a registry listing

Each product folder contains a setup guide and a `server.json` manifest for the [Official MCP Registry](https://registry.modelcontextprotocol.io/).

1. Create or update `servers/<product>/README.md` and `servers/<product>/server.json`. Link new products in the table above.
2. Match the manifest's `name` and `repository.subfolder` to its folder. For example, [NeetoForm](servers/neetoform/server.json) uses `com.neeto/neetoform` and `servers/neetoform`.
3. If you change a published manifest, increase its version. A documentation-only change needs no version bump.
4. Install [mcp-publisher](https://github.com/modelcontextprotocol/registry/releases/latest) and validate the manifest from the repository root. This command does not publish anything.

   ```sh
   mcp-publisher validate servers/neetoform/server.json
   ```

5. Open a pull request. When a manifest changes, NeetoCI validates all listings and checks their versions against the registry.

After a manifest change reaches `main`, NeetoCI publishes new and updated listings, skips unchanged ones, and verifies each published version. Deleting a file leaves its public listing in place.

## Maintain a ChatGPT plugin

`openai/<product>` holds the plugin package for the ChatGPT and Codex directory: `plugin.json` (listing text and review test cases), `mcp.json` (server URL and OAuth settings) and `assets/`.

1. Edit the files and increase `version` in `plugin.json`.
2. Build the ZIP from the product folder:

   ```sh
   cd openai/neetocal && zip -qrX ../../neetocal-openai-plugin.zip plugin.json mcp.json assets
   ```

3. Upload the ZIP to the product's plugin on the [OpenAI Platform](https://platform.openai.com/plugins) and submit it for review. NeetoCI does not publish these packages.

Keep reviewer sign-in details out of this repository. Enter them only on the OpenAI Platform.
