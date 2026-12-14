#!/usr/bin/env bash
# Expose the local API through a localhost.run SSH tunnel and persist the URL.
set -uo pipefail

PORT="${PHB_API_PORT:-8000}"
OUT="${PHB_TUNNEL_FILE:-$HOME/.phb/state/tunnel_url.txt}"
LOG="${PHB_TUNNEL_LOG:-$HOME/.phb/logs/tunnel.log}"
mkdir -p "$(dirname "$OUT")" "$(dirname "$LOG")"
: > "$LOG"

if ! command -v ssh >/dev/null 2>&1; then
  echo "[tunnel] ssh not found; install it with: pkg install openssh" >&2
  exit 1
fi

ssh -o StrictHostKeyChecking=no -o ServerAliveInterval=30 \
    -R 80:localhost:"$PORT" nokey@localhost.run 2>&1 | tee -a "$LOG" &
SSH_PID=$!

for _ in $(seq 1 30); do
  url=$(grep -Eo 'https://[a-z0-9.-]+\.lhr\.life' "$LOG" | head -1 || true)
  if [ -n "${url:-}" ]; then
    echo "$url" > "$OUT"
    echo "[tunnel] $url"
    break
  fi
  sleep 1
done

wait "$SSH_PID"
