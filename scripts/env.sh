#!/usr/bin/env bash
# Source this file to get the Astra environment on PATH.
export ASTRA_ENV="${ASTRA_ENV:-/kaggle/working/astra-env}"
export PATH="$ASTRA_ENV/tools/bin:$ASTRA_ENV/tools/npm/bin:/root/.cargo/bin:$PATH"
export PLAYWRIGHT_BROWSERS_PATH="$ASTRA_ENV/tools/playwright-browsers"
export DISPLAY="${DISPLAY:-:99}"
# Start Xvfb if it is not already running.
if ! pgrep -f "Xvfb $DISPLAY" >/dev/null 2>&1; then
  Xvfb "$DISPLAY" -screen 0 1920x1080x24 -nolisten tcp >"$ASTRA_ENV/logs/xvfb.log" 2>&1 &
  sleep 1
fi
echo "Astra env: $ASTRA_ENV | Godot $(godot --version 2>/dev/null) | DISPLAY=$DISPLAY"
