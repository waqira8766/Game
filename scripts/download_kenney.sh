#!/usr/bin/env bash
# Kenney CC0 3D kits via the shorepine/kenney mirror (kenney.nl 403s datacenter IPs).
set -euo pipefail
ROOT="${ASTRA_ENV:-/kaggle/working/astra-env}"
CACHE="$ROOT/cache/assets"
mkdir -p "$CACHE" "$ROOT/assets/kenney"
if [ -d "$ROOT/assets/kenney/3d/fantasy-town" ]; then
  echo "SKIP Kenney (already present)"
  exit 0
fi
rm -rf "$CACHE/kenney-src"
GIT_TERMINAL_PROMPT=0 git clone --filter=blob:none --sparse --depth 1 \
  https://github.com/shorepine/kenney.git "$CACHE/kenney-src"
cd "$CACHE/kenney-src"
git sparse-checkout set 3d/castle 3d/fantasy-town 3d/weapon 3d/mini-characters 3d/nature \
  3d/graveyard 3d/furniture 3d/retro-fantasy 3d/modular-dungeon 3d/building 3d/survival \
  3d/modular-buildings 3d/mini-forest 3d/prototype
cp -r 3d "$ROOT/assets/kenney/3d"
cp LICENSE.txt "$ROOT/assets/kenney/LICENSE.txt" 2>/dev/null || true
cp 3d/kits.tsv "$ROOT/assets/kenney/kits.tsv" 2>/dev/null || true
echo "Kenney kits installed at $ROOT/assets/kenney/3d"
