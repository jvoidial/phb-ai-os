#!/usr/bin/env bash
# Expose the local API through a tunnel and persist the public URL.
# Cloudflare quick tunnel is the default; localhost.run remains a fallback.
set -uo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROVIDER="${PHB_TUNNEL_PROVIDER:-cloudflare}"

CHILD_PID=""
cleanup() {
  [ -n "$CHILD_PID" ] && kill "$CHILD_PID" 2>/dev/null
}
trap cleanup EXIT
trap 'exit 0' TERM INT

if [ "$PROVIDER" = "cloudflare" ]; then
  "$DIR/start_cf_tunnel.sh" &
  CHILD_PID=$!
  wait "$CHILD_PID"
  rc=$?
  CHILD_PID=""
  if [ "$rc" -ne 2 ]; then
    exit "$rc"
  fi
  echo "[tunnel] cloudflared unavailable; falling back to localhost.run" >&2
fi

PORT="${PHB_API_PORT:-8000}"
BASE="${PHB_HOME:-$HOME/.phb}"
OUT="${PHB_TUNNEL_FILE:-$BASE/state/tunnel_url.txt}"
LOG="${PHB_TUNNEL_LOG:-$BASE/logs/tunnel.log}"
mkdir -p "$(dirname "$OUT")" "$(dirname "$LOG")"
: > "$LOG"

if ! command -v ssh >/dev/null 2>&1; then
  case "$(uname -s 2>/dev/null)" in
    Darwin) echo "[tunnel] ssh not found; it ships with macOS (enable Remote Login)" >&2 ;;
    MINGW*|MSYS*|CYGWIN*) echo "[tunnel] ssh not found; install OpenSSH Client in Windows Settings" >&2 ;;
    *) echo "[tunnel] ssh not found; install it with: pkg install openssh (Termux) or sudo apt install openssh-client" >&2 ;;
  esac
  exit 1
fi

ssh -o StrictHostKeyChecking=no -o ServerAliveInterval=30 \
    -R 80:localhost:"$PORT" nokey@localhost.run >>"$LOG" 2>&1 &
CHILD_PID=$!

i=0
while [ "$i" -lt 30 ]; do
  url=$(grep -Eo 'https://[a-z0-9.-]+\.lhr\.life' "$LOG" | head -1 || true)
  if [ -n "${url:-}" ]; then
    echo "$url" > "$OUT"
    echo "[tunnel] $url"
    break
  fi
  sleep 1
  i=$((i + 1))
done

wait "$CHILD_PID"
