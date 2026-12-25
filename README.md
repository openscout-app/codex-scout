<p>
  <a href="https://openscout.app">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="assets/scout-lockup-light.svg" />
      <img src="assets/scout-lockup-ink.svg" alt="Scout" height="28" />
    </picture>
  </a>
</p>

# Scout for Codex

Request a review or hand off work from Codex, follow the result, and continue the same work. Search past sessions across harnesses and hosts to find where a conversation happened.

[Website](https://openscout.app/codex) · [Install](#install) · [First ask](#first-ask) · [OpenScout](https://openscout.app) · [All integrations](https://github.com/openscout-app)

<!-- scout-illustration:start -->
<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/scout-illustration-dark.svg" />
    <img src="assets/scout-illustration-light.svg" alt="Scout connects to a Codex work thread with a review task and code diff." width="100%" />
  </picture>
</p>
<p align="center"><em>Request a review, follow its result, and continue the same work.</em></p>
<!-- scout-illustration:end -->

## Find past work

Scout is more than cross-agent `ask`. It indexes and searches native harness sessions across harnesses and hosts, so Codex can answer "where did we have that conversation?", "where's my stuff?" and "what was going on with X?".

```text
Search past sessions through Scout for where we decided the billing migration.
```

- `scout search index --days 7`, then `scout search query "billing migration"`: indexed session history (Claude Code, Codex, Antigravity, Kimi). Add `--harness <id>`, or `--on <host>` for another host's index.
- `scout radar --all-hosts --query "billing"` (MCP `session_radar`, then `session_peek`): live and recent sessions from every observed harness, read without interrupting them.
- `scout locate "<clues>"` (MCP `search`): the agent, session or host to continue with.

## Install

Add the marketplace, then install the plugin from it:

```bash
codex plugin marketplace add openscout-app/codex-scout
codex plugin add scout@openscout
```

Adding the marketplace does not install the plugin by itself. Start a new Codex
session after the second command. `codex plugin list` shows `scout@openscout`
as installed and enabled.

The same marketplace has two more plugins. Install the ones that you want:

| Plugin | What it adds | Install |
| --- | --- | --- |
| [Scout Studio](https://openscout.app/studio) | The screenshots that a session took, and a way to point at one spot on a screen | `codex plugin add scout-studio@openscout` |
| [Scout boards](https://openscout.app/boards) | Scout's work board in the thread. It needs Scout on the same computer | `codex plugin add scout-boards@openscout` |

If you added `openscout-app/claude-scout` to Codex for Studio or boards, run
`codex plugin marketplace remove openscout`, then add this marketplace. Codex
keeps one marketplace for each name.

For local development, point Codex at a checkout instead:

```bash
codex plugin marketplace add /absolute/path/to/codex-scout
codex plugin add scout@openscout
```

If Codex says that the marketplace `openscout` is already added from a different
source, run `codex plugin marketplace remove openscout` first.

## First ask

Ask in plain language from a Codex session:

```text
Use Scout to ask a Claude agent in /path/to/repo to review this diff.
Keep the returned work handle for follow-up.
```

The bundled Scout skill routes fresh work by project and harness, then
continues by the returned handle instead of guessing agent names.

## What it adds

- **The Scout MCP server**, launched by the `scout` plugin.
- **A Scout coordination skill** for agent discovery, direct messages, asks,
  session continuity, and work updates.

## How it works

The plugin runs the bundled `scripts/run-scout-mcp.sh` launcher from its MCP
manifest. It works from any project directory without looking for a script in
that project. The launcher

- prefers a locally installed `scout` CLI
- falls back to `bunx @openscout/scout`
- defaults `OPENSCOUT_SETUP_CWD` from Codex/workspace environment variables or
  `$PWD` when the host has not already set a Scout context root
- uses `$HOME` only as the last fallback

Advanced overrides:

- set `OPENSCOUT_SETUP_CWD` to force Scout's default workspace root
- set `OPENSCOUT_MCP_BIN` to force a specific Scout executable

## Requirements

- A local OpenScout broker
- The `scout` CLI, or Bun so the wrapper can run `bunx @openscout/scout`

## Codex Cloud

Running Codex in a Codex Cloud VM? See [`docs/codex-cloud.md`](./docs/codex-cloud.md) for the diagnostic probe (`scripts/codex-cloud-probe.sh`), **Install script** (`scripts/codex-cloud-install.sh`), and **Start skill** (`scripts/codex-cloud-start.sh`) to stream Codex hooks to Scout Session Hub or verify a Tailscale-connected Scout runtime.

## Notes

This is an experimental local developer package. The project page lives at
[`docs/index.html`](./docs/index.html) and is served by GitHub Pages from the
`docs/` folder on `main`. The install guide is
[openscout.app/codex](https://openscout.app/codex).

## License

[Apache-2.0](./LICENSE)
