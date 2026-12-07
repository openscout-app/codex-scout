# Codex Cloud: report a task to Session Hub

Tier 0 sends one small lifecycle marker over HTTPS. It needs Node and curl.
It does not need Bun, Scout, MCP, a git checkout, a background process, or
access to a transcript. It writes no files while the task runs.

1. In the [Codex Cloud environment](https://learn.chatgpt.com/docs/environments/cloud-environments),
   allow the exact Hub hostname and HTTPS POST. Configure an **HTTP network
   secret** named `OPENSCOUT_HUB_TOKEN` for that host on port 443, using a
   Hub ingest token. Leave the configured HTTPS proxy enabled. Programs see
   its placeholder, not the token. Do not paste a real bearer in a Start skill,
   install script, shell command, or task.
2. Use the installed [Start skill](../plugins/scout/skills/scout-cloud-start/SKILL.md),
   or copy its single [helper](../scripts/codex-cloud-emit.mjs) from a reviewed
   checkout into the published environment once. For example, in **Install**
   with this repo present (no package install):
   ```sh
   mkdir -p "$HOME/.local/lib/scout"
   cp scripts/codex-cloud-emit.mjs "$HOME/.local/lib/scout/emit.mjs"
   ```
3. Set the environment's **Start skill**: “Run
   `node "$HOME/.local/lib/scout/emit.mjs" start` before work. Report if not
   acknowledged; continue the task. At actual task completion run the same
   command with `done` or, on failure, `failed`.” This also works from
   `/workspace/scratch`. No repository-relative lookup or download at start.
4. The default origin is `https://hub.openscout.app`. For an operator-owned
   Hub, configure `OPENSCOUT_HUB_URL` and the network secret's matching
   destination together. The thread comes only from `CODEX_THREAD_ID`.
   A repeated phase is idempotent while Hub retains its event ID. A timeout
   means delivery is unknown; retry the same phase. No automatic final marker
   is guaranteed if the task is interrupted.

For a checkout-based start, `bash scripts/codex-cloud-start.sh` runs the same
helper. Tier 1 is separate: use `scripts/codex-cloud-install.sh` during setup
to install Bun, the CLI and hooks; set `OPENSCOUT_HUB_RUNNER=1` and use the
start script if live steering is required. Neither the installer nor the
diagnostic probe is part of Tier 0.
