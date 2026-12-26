# Scout for Codex

This repository is the Codex plugin for Scout. It is public. The plugin is
named `scout`. It starts the Scout MCP server in Codex and adds a coordination
skill.

## Where work goes

- The plugin runs `scout mcp`. It carries no runtime code and no tool
  implementations.
- Behavior that every harness needs goes to the core repository,
  `openscout-app/scout`. Land it there first, then use it here.
- Behavior specific to Codex goes here: the manifests, the MCP launcher, and
  the skill.

| Path | Holds |
| --- | --- |
| `.agents/plugins/marketplace.json` | The `openscout` marketplace for Codex: `scout`, `scout-studio` and `scout-boards`. Users still run `codex plugin add <name>@openscout` |
| `plugins/scout/.codex-plugin/plugin.json` | The plugin manifest and its interface copy |
| `plugins/scout/.mcp.json` | Starts `scripts/run-scout-mcp.sh` |
| `plugins/scout/scripts/run-scout-mcp.sh` | Finds `scout` and sets the setup root |
| `plugins/scout/skills/scout/SKILL.md` | The canonical Scout skill |
| `plugins/scout-hosted/` | The package for the OpenAI plugin directory: the hosted MCP server and one skill. It is not in `marketplace.json`. Upload its contents as a ZIP |
| `docs/index.html` | The GitHub Pages site |

## Rules

- The skill names only tools that `scout mcp` serves. When the core renames or
  removes a tool, update the skill.
- This is the only Codex marketplace named `openscout`. A plugin from another
  repository is a `git-subdir` entry with the repository, its plugin folder and
  a ref. List only plugins from public repositories.
- The launcher sets `OPENSCOUT_SETUP_CWD` from the Codex workspace variables,
  then `PWD`, then `HOME`. Keep `HOME` as the last fallback.
- The launcher tries `OPENSCOUT_MCP_BIN`, then `scout`, then
  `bunx @openscout/scout`. When none works, it must print the setup commands.
- Scout is for high-trust local developer use. Do not claim enterprise,
  compliance, or multi-tenant readiness.
- `plugins/scout-hosted` holds no commands, scripts, hooks or local servers. OpenAI
  accepts local MCP servers only from approved partners. Its skill names only tools
  that `https://mcp.openscout.app` serves with no computer connected, except where
  it says that a host is needed.
- `plugins/scout-hosted/mcp.json` needs `extensions["com.openai"].auth` for the
  upload. Codex CLI 0.179.0 skips a server entry that has an `extensions` key, so a
  local install of this folder loads the skill and no server.
- This repository is public. Do not commit local paths, host names,
  credentials, or private source.

## Checks

There is no test suite. Before you open a pull request:

- `bash -n plugins/scout/scripts/run-scout-mcp.sh`
- `node scripts/generate-mcp.mjs --check` verifies that the manifest embeds
  the current launcher. Run with `--write` after changing the script.
- `python3 -m json.tool` on each JSON manifest that you change.
- Add your checkout as a marketplace in Codex, run
  `codex plugin add scout@openscout`, start a new session, and confirm that the
  Scout tools load.

## Commits and pull requests

- Commit subjects are plain sentences, without gitmoji: `Clarify the skill's ask routing`.
- Do not add AI co-author trailers or "Generated with" lines.
- Push a branch to `openscout-app/codex-scout` and open a pull request into
  `main`.

<!-- scout:begin -->
## Scout

- Work for another agent, or on another machine, goes through Scout: `scout ask` (MCP `ask`).
- Another machine: `scout ask --on <host> --project <path on that host> --harness <claude|codex>`; `scout hosts` lists machines and their projects. Don't ssh in to launch agents.
- Syntax: `scout ask --help`, `scout help --detail`. Added by `scout setup agents-md`; `scout setup agents-md --remove` takes it out.
<!-- scout:end -->
