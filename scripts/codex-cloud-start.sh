#!/usr/bin/env bash
set -euo pipefail

# Codex Cloud Start Script for OpenScout.
# Verifies Scout telemetry readiness and starts the background Session Hub
# runner when enrolled and authenticated.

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

if [ -n "${OPENSCOUT_HUB_TOKEN:-}" ]; then
  scout hub join "$HUB_URL" --space "$HUB_SPACE" --label "$HUB_LABEL" --accept >/dev/null 2>&1 || true
  scout hub hooks install --harness codex >/dev/null 2>&1 || true

  if scout hub --help 2>&1 | grep -q "runner"; then
    if ! pgrep -f "scout hub runner" >/dev/null 2>&1; then
      nohup scout hub runner >>"$LOG_FILE" 2>&1 &
      sleep 1
    fi
    echo "[scout-cloud] Session Hub runner active (log: $LOG_FILE)."
  else
    echo "[scout-cloud] Installed scout CLI does not include 'scout hub runner' yet; hooks will spool locally."
  fi
else
  echo "[scout-cloud] OPENSCOUT_HUB_TOKEN not set; skipping Session Hub runner startup."
fi

scout hub status || true
