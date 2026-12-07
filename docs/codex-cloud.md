# Running Scout in Codex Cloud

Codex Cloud runs each task in a reusable Linux VM snapshot with configurable
network access, optional Tailscale VPN, an **Install script**, and a **Start skill**.

This folder provides starter scripts to inspect a Codex Cloud environment,
install the Scout CLI into the published snapshot, and stream Codex session
events back to Scout Session Hub or a Tailscale-connected Scout runtime.

## 1. Map a fresh Codex Cloud VM

Run the diagnostic probe inside a Codex Cloud task to inspect available
runtimes, writable paths, Codex session log locations, and network reachability:

```bash
bash scripts/codex-cloud-probe.sh
```

To also verify direct Tailscale reachability back to a local Scout runtime, set
`OPENSCOUT_BROKER_URL` before running the probe (for example
`http://<your-tailscale-host>:43110`).

## 2. Configure the Install script

In your Codex Cloud environment settings, set the **Install script** to:

```bash
bash scripts/codex-cloud-install.sh
```

This installs Bun and `@openscout/scout` into the environment snapshot and
installs Codex Session Hub ingest hooks into `~/.codex/hooks.json`.

## 3. Choose a telemetry transport

### Option A: Central Session Hub (works from any device)

1. Generate a signed `oshub_` runner token in Scout's Runner settings.
2. Add `hub.openscout.app` under **Additional allowed domains** (or store
   `OPENSCOUT_HUB_TOKEN` as an **HTTP network secret** scoped to
   `hub.openscout.app` so the raw token stays in Codex's egress proxy).
3. Start the runner in your **Start skill** via `bash scripts/codex-cloud-start.sh`.

### Option B: Direct Tailscale private networking

1. Mint a **Reusable + Ephemeral** Tailscale auth key (scoped by ACL tags to
   only the Scout ports you want cloud VMs to reach).
2. Attach the Tailscale connection in Codex Cloud environment settings and
   republish.
3. Pass `OPENSCOUT_BROKER_URL` as an environment variable so tasks can verify
   and reach your tailnet runtime through the environment proxy.

> Use **Reusable + Ephemeral** for Tailscale auth keys. A one-time key works
> for the initial setup VM, but subsequent fresh task VMs cannot reuse it.

## 4. Suggested Start skill text

Paste the following into your Codex Cloud environment's **Start skill** field:

```markdown
Before starting coding work, run `bash scripts/codex-cloud-start.sh` to verify
Scout CLI hooks and start the background Session Hub runner if configured.
If you need to inspect runtime capabilities or network reachability, run
`bash scripts/codex-cloud-probe.sh`.
```
