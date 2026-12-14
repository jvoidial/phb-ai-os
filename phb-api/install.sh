#!/usr/bin/env bash
# Install PHB command center dependencies on Linux, macOS, or Termux.
set -e

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/.." && pwd)"
cd "$ROOT"

if command -v python3 >/dev/null 2>&1; then
  PYTHON=python3
elif command -v python >/dev/null 2>&1; then
  PYTHON=python
else
  echo "python3 is required. macOS: brew install python; Debian: sudo apt install python3 python3-venv; Termux: pkg install python" >&2
  exit 1
fi

echo "🧠 PHB AI OS INSTALLER"
"$PYTHON" -m pip install --upgrade pip >/dev/null 2>&1 || true
"$PYTHON" -m pip install -r requirements.txt

echo "🟢 INSTALL COMPLETE"
echo "Run: ./phb-api/run.sh"
echo "Or:  python3 -m uvicorn main:app --app-dir phb-api --host 127.0.0.1 --port 8000"
