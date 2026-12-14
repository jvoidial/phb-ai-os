#!/usr/bin/env bash
# Expose the local API through a Cloudflare quick tunnel.
# Quick tunnels need no account or token and return a trycloudflare.com URL.
set -uo pipefail

PORT="${PHB_API_PORT:-8000}"
BASE="${PHB_HOME:-$HOME/.phb}"
OUT="${PHB_TUNNEL_FILE:-$BASE/state/tunnel_url.txt}"
LOG="${PHB_TUNNEL_LOG:-$BASE/logs/cloudflared.log}"
BIN="${PHB_CLOUDFLARED:-$BASE/bin/cloudflared}"
mkdir -p "$(dirname "$OUT")" "$(dirname "$LOG")" "$(dirname "$BIN")"

install_cloudflared() {
  if [ -x "$BIN" ]; then return 0; fi
  if command -v cloudflared >/dev/null 2>&1; then
    BIN="$(command -v cloudflared)"
    return 0
  fi
  case "$(uname -m)" in
    aarch64|arm64) asset=cloudflared-linux-arm64 ;;
    armv7l|armv7)  asset=cloudflared-linux-arm ;;
    x86_64|amd64)  asset=cloudflared-linux-amd64 ;;
    *) echo "[tunnel] unsupported architecture: $(uname -m)" >&2; return 1 ;;
  esac
  url="https://github.com/cloudflare/cloudflared/releases/latest/download/$asset"
  echo "[tunnel] downloading $asset" >&2
  if curl -fL --retry 3 --connect-timeout 15 -o "$BIN.tmp" "$url"; then
    chmod +x "$BIN.tmp" && mv "$BIN.tmp" "$BIN"
    return 0
  fi
  rm -f "$BIN.tmp"
  return 1
}

install_cloudflared || exit 2

CHILD=""
cleanup() {
  [ -n "$CHILD" ] && kill "$CHILD" 2>/dev/null
}
trap cleanup EXIT
trap 'exit 0' TERM INT

fails=0
while true; do
  : > "$LOG"
  "$BIN" tunnel --url "http://127.0.0.1:$PORT" --no-autoupdate >>"$LOG" 2>&1 &
  CHILD=$!
  url=""
  for _ in $(seq 1 45); do
    url=$(grep -Eo 'https://[a-z0-9-]+\.trycloudflare\.com' "$LOG" | head -1 || true)
    [ -n "$url" ] && break
    kill -0 "$CHILD" 2>/dev/null || break
    sleep 1
  done
  if [ -n "$url" ]; then
    echo "$url" > "$OUT"
    echo "[tunnel] $url"
    fails=0
  else
    fails=$((fails + 1))
    echo "[tunnel] no URL yet (attempt $fails)" >&2
    kill "$CHILD" 2>/dev/null
    if [ "$fails" -ge 2 ]; then
      echo "[tunnel] cloudflared could not establish a tunnel" >&2
      exit 2
    fi
  fi
  wait "$CHILD" 2>/dev/null
  sleep 5
done
