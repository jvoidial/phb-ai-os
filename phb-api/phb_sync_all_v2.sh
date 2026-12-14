#!/usr/bin/env bash
# Copy the PHB science layer into the API and Vortex repos and push.
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
API_REPO="${PHB_API_REPO:-$ROOT}"
VORTEX_REPO="${PHB_VORTEX_REPO:-$ROOT/../phb-godcode-vortex}"

FILES=(
  "phb_science_plugin.py"
  "phb_science_registry.py"
  "phb_science_validate.py"
  "phb_api_science_integration.py"
  "phb_godcode_science_bridge.py"
)

sync_files() {
  repo="$1"
  if [ ! -d "$repo/.git" ]; then
    echo "[PHB SYNC] skip $repo (not a git repo)"
    return 0
  fi
  echo "[PHB SYNC] Syncing to $repo"
  for f in "${FILES[@]}"; do
    src="$ROOT/$f"
    dst="$repo/$f"
    if [ ! -f "$src" ]; then
      echo "[PHB SYNC] WARNING: $f not found"
    elif [ "$src" = "$dst" ]; then
      echo "[PHB SYNC] $f already in place"
    else
      cp "$src" "$dst"
      echo "[PHB SYNC] Copied $f -> $repo/"
    fi
  done
  (cd "$repo" && git add . && { git commit -m "PHB Science Layer Sync: $(date)" || true; } && git push)
}

sync_files "$API_REPO"
sync_files "$VORTEX_REPO"
echo "[PHB SYNC] Complete."
