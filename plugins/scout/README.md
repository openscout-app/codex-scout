# Codex Scout

Codex Scout packages OpenScout's Codex integration as an installable Codex
plugin instead of requiring users to hand-enter a manual MCP server command.

The repository is named `codex-scout`. The Codex-facing plugin name is `scout`,
which keeps the installed integration short and product-level.

What it provides:

- a Codex plugin manifest so Scout can show up in the plugin catalog
- an MCP manifest that launches `scout mcp`
- a bundled `scout` skill so Codex knows when to ask agents or launch profiles (`fable`, `opus`, `kimi`, `grok`), reply, wait on flights, search past sessions across harnesses and hosts (`scout search query "..."`, `session_radar`, `session_peek`, `scout locate "<clues>"`), and publish visual progress with `show`

## Install

Add the marketplace, then install the plugin from it:

```bash
codex plugin marketplace add openscout-app/codex-scout
codex plugin add scout@openscout
```

For local development:

```bash
codex plugin marketplace add /absolute/path/to/codex-scout
codex plugin add scout@openscout
```

Start a new Codex session after the install. The guide is
[openscout.app/codex](https://openscout.app/codex).

Launch behavior:

- prefers a locally installed `scout` CLI
- falls back to `bunx @openscout/scout`
- defaults `OPENSCOUT_SETUP_CWD` from Codex/workspace environment variables or `$PWD` when the host has not already set a Scout context root
- uses `$HOME` only as the last fallback

Advanced overrides:

- set `OPENSCOUT_SETUP_CWD` to force Scout's default workspace root
- set `OPENSCOUT_MCP_BIN` to force a specific Scout executable
