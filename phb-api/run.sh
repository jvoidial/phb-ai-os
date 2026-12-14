#!/usr/bin/env bash
# Start the PHB command center from any directory.
set -e

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
cd "$ROOT"
export PYTHONPATH="$ROOT/..${PYTHONPATH:+:$PYTHONPATH}"

HOST="${PHB_HOST:-127.0.0.1}"
PORT="${PHB_PORT:-8000}"

if command -v pkill >/dev/null 2>&1; then
  pkill -f "uvicorn main:app" >/dev/null 2>&1 || true
  sleep 1
fi

echo "🧠 PHB AI OS STARTING on $HOST:$PORT"
exec python3 -m uvicorn main:app \
  --host "$HOST" \
  --port "$PORT" \
  --log-level info \
  --access-log
