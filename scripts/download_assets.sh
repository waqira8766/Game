#!/usr/bin/env bash
# Download and verify all third-party assets used by the Astra environment.
# Usage: bash download_assets.sh [--no-quaternius]
set -euo pipefail
ROOT="${ASTRA_ENV:-/kaggle/working/astra-env}"
cd "$ROOT"

echo "== Poly Haven =="
python3 scripts/download_polyhaven.py

echo "== Kenney =="
bash scripts/download_kenney.sh

echo "== OpenGameArt audio =="
bash scripts/download_opengameart.sh

if [ "${1:-}" != "--no-quaternius" ]; then
  echo "== Quaternius (itch.io; may pause for rate limits) =="
  PLAYWRIGHT_BROWSERS_PATH="$ROOT/tools/playwright-browsers" \
    node scripts/download_quaternius.mjs
fi

echo "== Normalize + validate =="
python3 scripts/validate_assets.py
echo "Assets ready. See ASSET_LICENSE_MANIFEST.md"
