# Running Scout in Codex Cloud

Codex Cloud runs each task in a reusable Linux VM snapshot with configurable
network access, optional Tailscale VPN, an **Install script**, and a **Start skill**.

Start with a quick diagnostic hello world, then run **Tier 0** (Install script +
Hooks + MCP, zero background daemon). Opt into **Tier 1** (`scout hub runner`)
only when you want live push steering or continuous streaming.

## 1. Hello World Diagnostic Probe

Run the diagnostic probe inside a Codex Cloud task to inspect available
runtimes, writable paths, `~/.codex` config/skills/hooks, rollout JSONL
locations, and network reachability:

```bash
bash scripts/codex-cloud-probe.sh
```

To also verify direct Tailscale reachability back to a local Scout runtime, set
`OPENSCOUT_BROKER_URL` before running the probe (for example
`http://<your-tailscale-host>:43110`).

## 2. Tier 0 Setup (Hooks + MCP + Skills, Zero Daemon)

In your Codex Cloud environment settings, set the **Install script** to:

```bash
bash scripts/codex-cloud-install.sh
```

This bakes Bun, `@openscout/scout`, and Codex hooks (`~/.codex/hooks.json`) into
the published snapshot so every new cloud task starts ready with zero background
daemons.

### Choose a telemetry transport

- **Central Session Hub (works from any device):** Add `hub.openscout.app` under
  **Additional allowed domains**, and store an `oshub_` token in
  `OPENSCOUT_HUB_TOKEN` as an **HTTP network secret** scoped to
  `hub.openscout.app` so the raw credential stays inside Codex's egress proxy.
- **Direct Tailscale private networking:** Mint a **Reusable + Ephemeral**
  Tailscale auth key (scoped by ACL tags to only the Scout ports cloud VMs
  should reach), attach Tailscale in environment settings, and pass
  `OPENSCOUT_BROKER_URL` as an environment variable.

> Use **Reusable + Ephemeral** for Tailscale auth keys. A one-time key works for
> the initial setup VM, but subsequent fresh task VMs cannot reuse it.

## 3. Tier 1 (Optional Background Runner)

When you want live push steering (`turn.send`, `permission.decide`, `cancel`)
and continuous background spool draining into Session Hub, set
`OPENSCOUT_HUB_RUNNER=1` in the environment. `scripts/codex-cloud-start.sh` will
then start `scout hub runner` automatically.

## 4. Suggested Start Skill Text

Paste the following into your Codex Cloud environment's **Start skill** field:

```markdown
Before starting coding work, run `bash scripts/codex-cloud-start.sh` to verify
Scout CLI hooks and Tier 0 readiness. If you need to inspect runtime
capabilities, `~/.codex` layout, or network reachability, run
`bash scripts/codex-cloud-probe.sh`.
```
