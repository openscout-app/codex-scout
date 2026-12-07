#!/usr/bin/env bash
set -euo pipefail

HUB_URL="${OPENSCOUT_HUB_URL:-https://hub.openscout.app}"
BROKER_URL="${OPENSCOUT_BROKER_URL:-}"

echo "=== 1. SYSTEM & RESOURCES ==="
uname -a
whoami
id
nproc 2>/dev/null || true
free -h 2>/dev/null || true
df -h / "$HOME" /tmp 2>/dev/null || true
ls -la "$HOME" "$(pwd)"

echo ""
echo "=== 2. RUNTIMES & TOOLS ==="
for bin in node npm npx bun python3 git curl jq tmux ssh sshd tailscale scout scoutd codex; do
  printf "%-10s %s\n" "$bin" "$(command -v "$bin" 2>/dev/null || echo MISSING)"
done
node -v 2>/dev/null || true
bun -v 2>/dev/null || true
scout --version 2>/dev/null || true

echo ""
echo "=== 3. CODEX INTERNALS, SKILLS, HOOKS & SESSION LOGS ==="
env | grep -iE 'CODEX|OPENAI|PROXY|TAILSCALE|SCOUT|HOME|PATH' \
  | sed -E 's/([A-Za-z0-9_]*(TOKEN|KEY|SECRET|PASS|AUTH)[A-Za-z0-9_]*)=.*/\1=<redacted>/I' \
  | sort || true
ls -la "$HOME/.codex" 2>/dev/null || echo "no ~/.codex directory"
ls -la "$HOME/.codex/skills" 2>/dev/null || echo "no ~/.codex/skills directory"
test -f "$HOME/.codex/config.toml" && echo "found ~/.codex/config.toml ($(wc -l < "$HOME/.codex/config.toml") lines)" || echo "no ~/.codex/config.toml"
test -f "$HOME/.codex/hooks.json" && echo "found ~/.codex/hooks.json" || echo "no ~/.codex/hooks.json"
find "$HOME/.codex" /tmp /var/log -maxdepth 3 \
  \( -name '*.jsonl' -o -name '*codex*' -o -name '*rollout*' \) 2>/dev/null \
  | head -n 40 || true
ps aux 2>/dev/null | head -n 25 || true

echo ""
echo "=== 4. NETWORK & REACHABILITY ==="
ip -4 addr show 2>/dev/null | grep inet || true
if curl -fsS --max-time 5 "${HUB_URL%/}/healthz" >/dev/null 2>&1; then
  echo "Hub reachable: ${HUB_URL%/}/healthz"
else
  echo "Hub unreachable: ${HUB_URL%/}/healthz"
fi

if [ -n "$BROKER_URL" ]; then
  if curl -fsS --max-time 5 "${BROKER_URL%/}/health" >/dev/null 2>&1; then
    echo "Broker reachable: ${BROKER_URL%/}/health"
  else
    echo "Broker unreachable: ${BROKER_URL%/}/health"
  fi
else
  echo "OPENSCOUT_BROKER_URL not set (skipping direct Tailscale broker check)"
fi

echo ""
echo "=== 5. WRITABLE INSTALL PATHS ==="
for dir in /usr/local/bin "$HOME/.local/bin" "$HOME/.bun/bin"; do
  if [ -d "$dir" ] && [ -w "$dir" ]; then
    echo "writable: $dir"
  elif mkdir -p "$dir" 2>/dev/null && [ -w "$dir" ]; then
    echo "created+writable: $dir"
  else
    echo "not writable: $dir"
  fi
done
