#!/usr/bin/env bash
set -euo pipefail

# Codex Cloud Start Script for OpenScout (Tier 0 default: zero daemon).
# Tier 0 needs only Node and curl; all CLI and hook setup below is Tier 1.
# Set OPENSCOUT_HUB_RUNNER=1 to opt into Tier 1 (background Session Hub runner).

if [ "${OPENSCOUT_HUB_RUNNER:-0}" != "1" ]; then
  exec node "$(dirname -- "${BASH_SOURCE[0]}")/codex-cloud-emit.mjs" start
fi

export BUN_INSTALL="${BUN_INSTALL:-$HOME/.bun}"
export PATH="$BUN_INSTALL/bin:$HOME/.local/bin:$PATH"

HUB_URL="${OPENSCOUT_HUB_URL:-https://hub.openscout.app}"
HUB_SPACE="${OPENSCOUT_HUB_SPACE:-default}"
HUB_LABEL="${OPENSCOUT_HUB_LABEL:-codex-cloud}"
LOG_FILE="${OPENSCOUT_HUB_RUNNER_LOG:-/tmp/scout-hub-runner.log}"

if ! command -v scout >/dev/null 2>&1; then
  echo "[scout-cloud] scout CLI not found; run scripts/codex-cloud-install.sh during environment setup." >&2
  exit 1
fi

scout hub hooks install --harness codex >/dev/null 2>&1 || true

if [ -n "${OPENSCOUT_HUB_TOKEN:-}" ]; then
  scout hub join "$HUB_URL" --space "$HUB_SPACE" --label "$HUB_LABEL" --accept >/dev/null 2>&1 || true

  if ! scout hub --help 2>&1 | grep -q "runner"; then
    echo "[scout-cloud] Installed Scout CLI does not include hub runner." >&2
    exit 1
  fi
  if ! pgrep -f "scout hub runner" >/dev/null 2>&1; then
    nohup scout hub runner >>"$LOG_FILE" 2>&1 &
    sleep 1
  fi
else
  echo "[scout-cloud] Tier 1 requires OPENSCOUT_HUB_TOKEN." >&2
  exit 1
fi

scout hub status
