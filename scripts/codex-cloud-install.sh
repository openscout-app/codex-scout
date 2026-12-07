#!/usr/bin/env bash
set -euo pipefail

# Codex Cloud Install Script for OpenScout.
# Runs during environment setup so Bun, the Scout CLI, and Codex hooks are
# baked into the published container snapshot.

export BUN_INSTALL="${BUN_INSTALL:-$HOME/.bun}"
export PATH="$BUN_INSTALL/bin:$HOME/.local/bin:$PATH"

if ! command -v bun >/dev/null 2>&1; then
  echo "[scout-cloud] Installing Bun..."
  curl -fsSL https://bun.sh/install | bash
fi

if ! command -v scout >/dev/null 2>&1; then
  echo "[scout-cloud] Installing @openscout/scout..."
  bun add -g @openscout/scout
fi

echo "[scout-cloud] Scout CLI: $(command -v scout) ($(scout --version 2>/dev/null || echo unknown))"

echo "[scout-cloud] Installing Codex Session Hub ingest hooks..."
scout hub hooks install --harness codex

HUB_URL="${OPENSCOUT_HUB_URL:-https://hub.openscout.app}"
HUB_SPACE="${OPENSCOUT_HUB_SPACE:-default}"
HUB_LABEL="${OPENSCOUT_HUB_LABEL:-codex-cloud}"

if [ -n "${OPENSCOUT_HUB_TOKEN:-}" ]; then
  echo "[scout-cloud] Enrolling with Session Hub (${HUB_URL}, space=${HUB_SPACE}, label=${HUB_LABEL})..."
  scout hub join "$HUB_URL" --space "$HUB_SPACE" --label "$HUB_LABEL" --accept
else
  echo "[scout-cloud] OPENSCOUT_HUB_TOKEN not set during setup; skipping Session Hub join."
  echo "[scout-cloud] Add OPENSCOUT_HUB_TOKEN as an HTTP Network Secret or env var to stream telemetry."
fi

echo "[scout-cloud] Setup complete."
