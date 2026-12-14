#!/usr/bin/env bash
# Expose the local API through a Cloudflare quick tunnel.
# Quick tunnels need no account or token and return a trycloudflare.com URL.
set -uo pipefail

PORT="${PHB_API_PORT:-8000}"
BASE="${PHB_HOME:-$HOME/.phb}"
OUT="${PHB_TUNNEL_FILE:-$BASE/state/tunnel_url.txt}"
LOG="${PHB_TUNNEL_LOG:-$BASE/logs/cloudflared.log}"

case "$(uname -s 2>/dev/null)" in
  MINGW*|MSYS*|CYGWIN*) DEFAULT_BIN="$BASE/bin/cloudflared.exe" ;;
  *) DEFAULT_BIN="$BASE/bin/cloudflared" ;;
esac
BIN="${PHB_CLOUDFLARED:-$DEFAULT_BIN}"
mkdir -p "$(dirname "$OUT")" "$(dirname "$LOG")" "$(dirname "$BIN")"

cloudflared_asset() {
  os="$(uname -s 2>/dev/null)"
  arch="$(uname -m 2>/dev/null)"
  case "$os" in
    Darwin)
      case "$arch" in
        arm64) echo "cloudflared-darwin-arm64.tgz" ;;
        *) echo "cloudflared-darwin-amd64.tgz" ;;
      esac
      ;;
    MINGW*|MSYS*|CYGWIN*)
      case "$arch" in
        aarch64|arm64) echo "cloudflared-windows-arm64.exe" ;;
        *) echo "cloudflared-windows-amd64.exe" ;;
      esac
      ;;
    *)
      case "$arch" in
        aarch64|arm64) echo "cloudflared-linux-arm64" ;;
        armv7l|armv7) echo "cloudflared-linux-arm" ;;
        *) echo "cloudflared-linux-amd64" ;;
      esac
      ;;
  esac
}

install_cloudflared() {
  if [ -x "$BIN" ]; then return 0; fi
  if command -v cloudflared >/dev/null 2>&1; then
    BIN="$(command -v cloudflared)"
    return 0
  fi
  asset="$(cloudflared_asset)"
  url="https://github.com/cloudflare/cloudflared/releases/latest/download/$asset"
  echo "[tunnel] downloading $asset" >&2
  tmp="$BIN.tmp"
  if ! curl -fL --retry 3 --connect-timeout 15 -o "$tmp" "$url"; then
    rm -f "$tmp"
    return 1
  fi
  case "$asset" in
    *.tgz)
      if ! tar -xzf "$tmp" -C "$(dirname "$BIN")"; then
        rm -f "$tmp"
        return 1
      fi
      rm -f "$tmp"
      mv "$(dirname "$BIN")/cloudflared" "$BIN" || return 1
      ;;
    *)
      chmod +x "$tmp" && mv "$tmp" "$BIN" || return 1
      ;;
  esac
  return 0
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
  i=0
  while [ "$i" -lt 45 ]; do
    url=$(grep -Eo 'https://[a-z0-9-]+\.trycloudflare\.com' "$LOG" | head -1 || true)
    [ -n "$url" ] && break
    kill -0 "$CHILD" 2>/dev/null || break
    sleep 1
    i=$((i + 1))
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
