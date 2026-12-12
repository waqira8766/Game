#!/usr/bin/env bash
# =============================================================================
# Astra Godot Environment — reproducible CPU-only installer
# Target: Ubuntu 24.04 (Kaggle), x86_64, no GPU.
#
# Usage:
#   bash setup.sh                 # full install (may take 20-40 min)
#   ASTRA_SKIP_ASSETS=1 bash setup.sh
#   ASTRA_RUN_TESTS=1 bash setup.sh
#
# Everything is installed under /kaggle/working/astra-env unless ASTRA_ENV is set.
# =============================================================================
set -euo pipefail

ROOT="${ASTRA_ENV:-/kaggle/working/astra-env}"
export ASTRA_ENV="$ROOT"
export DEBIAN_FRONTEND=noninteractive
export PATH="$ROOT/tools/bin:$ROOT/tools/npm/bin:/root/.cargo/bin:$PATH"
export PLAYWRIGHT_BROWSERS_PATH="$ROOT/tools/playwright-browsers"
LOG="$ROOT/logs/setup.log"

mkdir -p "$ROOT"/{tools/bin,tools/godot,tools/godot47,tools/npm,tools/playwright-browsers,\
repos/sculta-ecosystem,repos/reference,plugins,skills,assets,projects,scripts,logs,cache}
exec > >(tee -a "$LOG") 2>&1

log() { printf '\n\033[1;36m== %s ==\033[0m\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }
get() { curl -fsSL --retry 3 --retry-delay 2 -o "$1" "$2"; }

log "Astra environment setup: $ROOT"
date -u

# -----------------------------------------------------------------------------
# 1. System packages
# -----------------------------------------------------------------------------
log "System packages"
apt-get update -qq
apt-get install -y -qq \
  git-lfs imagemagick xvfb mesa-utils libgl1-mesa-dri libglx-mesa0 libegl-mesa0 \
  libgles2 libglu1-mesa mesa-vulkan-drivers libvulkan1 vulkan-tools \
  ripgrep fd-find jq build-essential pkg-config cmake ninja-build libssl-dev \
  libx11-dev libxcursor-dev libxinerama-dev libxrandr-dev libxi-dev \
  libasound2-dev libpulse-dev unzip zip p7zip-full libfontconfig1 libdbus-1-3 \
  libudev1 libnss3 libatk1.0-0 libatk-bridge2.0-0 libcups2 libdrm2 libgbm1 \
  libxkbcommon0 libxcomposite1 libxdamage1 libxfixes3 libxrandr2 libpango-1.0-0 \
  libcairo2 fonts-liberation libappindicator3-1 libu2f-udev x11-utils
git lfs install --skip-repo >/dev/null 2>&1 || true
ln -sf /usr/bin/fdfind /usr/local/bin/fd
python3 -m pip install -q pyyaml gdown 2>/dev/null || true

# -----------------------------------------------------------------------------
# 2. Godot 4.8 + 4.7.2 and matching HTML5 templates
# -----------------------------------------------------------------------------
install_godot() {
  local ver="$1" tag="$2" dir="$3" bin="$4"
  if [ -x "$dir/$bin" ]; then
    log "Godot $ver already installed"
    return 0
  fi
  log "Godot $ver"
  mkdir -p "$dir" "$ROOT/cache"
  local zip="$ROOT/cache/Godot_v${ver}-stable_linux.x86_64.zip"
  local tpz="$ROOT/cache/Godot_v${ver}-stable_export_templates.tpz"
  [ -f "$zip" ] || get "$zip" "https://github.com/godotengine/godot/releases/download/${tag}/Godot_v${ver}-stable_linux.x86_64.zip"
  [ -f "$tpz" ] || get "$tpz" "https://github.com/godotengine/godot/releases/download/${tag}/Godot_v${ver}-stable_export_templates.tpz"
  ( cd "$dir" && unzip -oq "$zip" )
  mv -f "$dir/Godot_v${ver}-stable_linux.x86_64" "$dir/$bin" 2>/dev/null || true
  chmod +x "$dir/$bin"
  local tdir="$ROOT/tools/godot/templates/${ver}.stable"
  mkdir -p "$tdir" "$HOME/.local/share/godot/export_templates/${ver}.stable"
  unzip -j -o "$tpz" "templates/web_*.zip" "templates/version.txt" -d "$tdir" >/dev/null
  cp "$tdir"/* "$HOME/.local/share/godot/export_templates/${ver}.stable/"
  rm -f "$tpz" "$zip"
}

install_godot 4.8 4.8-stable "$ROOT/tools/godot" godot4
install_godot 4.7.2 4.7.2-stable "$ROOT/tools/godot47" godot47
ln -sf "$ROOT/tools/godot/godot4" /usr/local/bin/godot
ln -sf "$ROOT/tools/godot47/godot47" /usr/local/bin/godot47

# -----------------------------------------------------------------------------
# 3. Rust
# -----------------------------------------------------------------------------
if ! have rustc; then
  log "Rust stable (rustup, minimal)"
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs -o /tmp/rustup.sh
  sh /tmp/rustup.sh -y --profile minimal --default-toolchain stable --no-modify-path
fi
ln -sf /root/.cargo/bin/rustc /usr/local/bin/rustc
ln -sf /root/.cargo/bin/cargo /usr/local/bin/cargo
ln -sf /root/.cargo/bin/rustup /usr/local/bin/rustup
export PATH="/root/.cargo/bin:$PATH"

# -----------------------------------------------------------------------------
# 4. Node tooling, Playwright, Chromium, glTF tools
# -----------------------------------------------------------------------------
log "Node tooling"
npm config set prefix "$ROOT/tools/npm" >/dev/null
npm install -g @gltf-transform/cli playwright sculta-3d
ln -sf "$ROOT/tools/npm/bin/gltf-transform" /usr/local/bin/gltf-transform
ln -sf "$ROOT/tools/npm/bin/playwright" /usr/local/bin/playwright
ln -sf "$ROOT/tools/npm/bin/sculta-3d" /usr/local/bin/sculta-3d
ln -sf "$ROOT/tools/npm/bin/sculta-3d-mcp" /usr/local/bin/sculta-3d-mcp
ln -sf "$ROOT/tools/npm/bin/sculta-mcp" /usr/local/bin/sculta-mcp

if [ ! -d "$PLAYWRIGHT_BROWSERS_PATH/chromium-1259" ] && [ ! -d "$PLAYWRIGHT_BROWSERS_PATH/chromium" ]; then
  log "Playwright Chromium + OS deps"
  playwright install --with-deps chromium
fi

if [ ! -x "$ROOT/tools/bin/gltfpack" ]; then
  log "gltfpack 1.3"
  get "$ROOT/cache/gltfpack-ubuntu.zip" https://github.com/zeux/meshoptimizer/releases/download/v1.3/gltfpack-ubuntu.zip
  unzip -oq "$ROOT/cache/gltfpack-ubuntu.zip" -d "$ROOT/cache/gltfpack"
  install -m755 "$ROOT/cache/gltfpack/gltfpack" "$ROOT/tools/bin/gltfpack"
fi
ln -sf "$ROOT/tools/bin/gltfpack" /usr/local/bin/gltfpack

# -----------------------------------------------------------------------------
# 5. Xvfb
# -----------------------------------------------------------------------------
if ! pgrep -f "Xvfb :99" >/dev/null 2>&1; then
  log "Starting Xvfb :99"
  Xvfb :99 -screen 0 1920x1080x24 -nolisten tcp >"$ROOT/logs/xvfb.log" 2>&1 &
  sleep 1
fi

# -----------------------------------------------------------------------------
# 6. Repositories (pinned)
# -----------------------------------------------------------------------------
clone_at() {
  local url="$1" dest="$2" ref="$3"
  if [ -d "$dest/.git" ]; then
    log "Repo exists: $dest"
    return 0
  fi
  rm -rf "$dest"
  if [[ "$ref" == v* ]]; then
    GIT_TERMINAL_PROMPT=0 GIT_LFS_SKIP_SMUDGE=1 git clone --depth 1 --branch "$ref" "$url" "$dest"
  else
    git init -q "$dest"
    git -C "$dest" remote add origin "$url"
    GIT_TERMINAL_PROMPT=0 GIT_LFS_SKIP_SMUDGE=1 git -C "$dest" fetch --depth 1 origin "$ref"
    git -C "$dest" checkout -q FETCH_HEAD
  fi
}

log "Sculta ecosystem"
clone_at https://github.com/wrong-nebula/sculta "$ROOT/repos/sculta-ecosystem/sculta" f1f298da1bf29461afbb577454a8714f7a1116c7
clone_at https://github.com/wrong-nebula/bonedry "$ROOT/repos/sculta-ecosystem/bonedry" be28c17cebe86d4c6d7d508c2ac3c9a39c2efabc
clone_at https://github.com/wrong-nebula/hullyeah "$ROOT/repos/sculta-ecosystem/hullyeah" da43dee73d5c20b9f2c15b2b71158d02223973be
clone_at https://github.com/wrong-nebula/jolteon "$ROOT/repos/sculta-ecosystem/jolteon" 211fdc43be42782a6597f5432a77b14f6e5b5b29
clone_at https://github.com/wrong-nebula/rootcause "$ROOT/repos/sculta-ecosystem/rootcause" 3c993c50bb1ac86576d937660b1fc7a65131b9a1

log "Reference repositories"
clone_at https://github.com/hasaneyldrm/cozy-stylized-village-assassin "$ROOT/repos/reference/cozy-stylized-village-assassin" be164758df88ca24d214b126847c957c30971635
clone_at https://github.com/dragon-fish/parkour-game "$ROOT/repos/reference/parkour-game" 290cc7c4656b9bd63d234459173fd83faa375b13
clone_at https://github.com/Prashanna135/Souls-Like-Controller "$ROOT/repos/reference/Souls-Like-Controller" 39ca644e999ebf2d5c56ed94517fd1eba1695142
clone_at https://github.com/anandamous/ParkourCharacterController "$ROOT/repos/reference/ParkourCharacterController" 660a85d63aef44d92721da20379c897071bf1aa8
clone_at https://github.com/Jeh3no/Godot-Third-Person-Controller "$ROOT/repos/reference/Godot-Third-Person-Controller" 380d949d2324a4ee6264d96753217ddfbaaab9ab
clone_at https://github.com/nuxdie/blacksite "$ROOT/repos/reference/blacksite" 68c25be2be34a901635fb04161c95e375c7e70a0
clone_at https://github.com/Metal-666/ProjectUltraversal "$ROOT/repos/reference/ProjectUltraversal" ac186445a49961f127809316579b0bf536335e06
clone_at https://github.com/Roanger/Roots "$ROOT/repos/reference/Roots" 71628bb4abbf5ba587f1ad3a721409a85378648b

log "Plugins (release tags)"
clone_at https://github.com/nathanhoad/godot_dialogue_manager "$ROOT/plugins/godot_dialogue_manager" v4.2.0
clone_at https://github.com/ramokz/phantom-camera "$ROOT/plugins/phantom-camera" v0.12.1.1
clone_at https://github.com/derkork/godot-statecharts "$ROOT/plugins/godot-statecharts" v0.22.5
clone_at https://github.com/bitwes/Gut "$ROOT/plugins/Gut" v9.7.1
clone_at https://github.com/limbonaut/limboai "$ROOT/plugins/limboai" v1.8.1
if [ ! -d "$ROOT/plugins/limboai/addons/limboai/bin" ]; then
  get "$ROOT/cache/limboai-gdextension-4.6.zip" https://github.com/limbonaut/limboai/releases/download/v1.8.1/limboai+v1.8.1.gdextension-4.6.zip
  rm -rf /tmp/limboai-extract
  unzip -oq "$ROOT/cache/limboai-gdextension-4.6.zip" -d /tmp/limboai-extract
  mkdir -p "$ROOT/plugins/limboai/addons/limboai"
  cp -r /tmp/limboai-extract/addons/limboai/. "$ROOT/plugins/limboai/addons/limboai/"
fi

log "Agent skills"
clone_at https://github.com/gamedev-skills/awesome-gamedev-agent-skills "$ROOT/skills/awesome-gamedev-agent-skills" 38c4a0267b7fc7e454a53186992ba30d209f04ac
clone_at https://github.com/hbilal9/godot-ai-skills "$ROOT/skills/godot-ai-skills" 4770a8baf392bbf0437536e23e3701f66f659d7c
clone_at https://github.com/mulosbron/game-dev-skills "$ROOT/skills/game-dev-skills" 90044236f53f5f0fd2724d436684aa04aa37d582
clone_at https://github.com/thedivergentai/Game-Dev-Agentic-Skills "$ROOT/skills/Game-Dev-Agentic-Skills" db004d74c40686ca2f7a35fe067b119a9cda593e
python3 "$ROOT/skills/build_index.py"

# -----------------------------------------------------------------------------
# 7. Sculta ecosystem binaries (prebuilt where possible)
# -----------------------------------------------------------------------------
log "Sculta ecosystem binaries"
if [ ! -x "$ROOT/tools/bin/forma" ]; then
  get "$ROOT/cache/forma.tar.gz" https://github.com/wrong-nebula/sculta/releases/download/v0.4.6/forma-linux-x86_64-musl.tar.gz
  tar xzf "$ROOT/cache/forma.tar.gz" -C "$ROOT/tools/bin"
fi
if [ ! -x "$ROOT/tools/bin/bonedry" ]; then
  get "$ROOT/cache/bonedry.tar.gz" https://github.com/wrong-nebula/bonedry/releases/download/v0.2.0/bonedry-linux-x86_64.tar.gz
  tar xzf "$ROOT/cache/bonedry.tar.gz" -C "$ROOT/tools/bin"
fi
if [ ! -x "$ROOT/tools/bin/hullyeah" ]; then
  get "$ROOT/cache/hullyeah.tar.gz" https://github.com/wrong-nebula/hullyeah/releases/download/v0.4.0/hullyeah-v0.4.0-linux-x86_64.tar.gz
  rm -rf /tmp/hullyeah-pkg && mkdir -p /tmp/hullyeah-pkg
  tar xzf "$ROOT/cache/hullyeah.tar.gz" -C /tmp/hullyeah-pkg
  cp /tmp/hullyeah-pkg/*/hullyeah /tmp/hullyeah-pkg/*/hullyeah-mcp "$ROOT/tools/bin/"
fi
chmod +x "$ROOT/tools/bin/"{forma,bonedry,hullyeah,hullyeah-mcp,gltfpack} 2>/dev/null || true

log "Building Jolteon (no release binary)"
( cd "$ROOT/repos/sculta-ecosystem/jolteon" && cargo build --release --bin jolteon --bin jolteon-mcp )
cp "$ROOT/repos/sculta-ecosystem/jolteon/target/release/jolteon" \
   "$ROOT/repos/sculta-ecosystem/jolteon/target/release/jolteon-mcp" "$ROOT/tools/bin/"

log "Building RootCause (no release binary)"
( cd "$ROOT/repos/sculta-ecosystem/rootcause" && cargo build --release )
cp "$ROOT/repos/sculta-ecosystem/rootcause/target/release/rootcause" "$ROOT/tools/bin/"

chmod +x "$ROOT/tools/bin/"*
for t in forma sculta bonedry hullyeah hullyeah-mcp jolteon jolteon-mcp rootcause; do
  [ -x "$ROOT/tools/bin/$t" ] && ln -sf "$ROOT/tools/bin/$t" "/usr/local/bin/$t"
done
ln -sf "$ROOT/tools/bin/forma" /usr/local/bin/sculta

# -----------------------------------------------------------------------------
# 8. Assets
# -----------------------------------------------------------------------------
if [ "${ASTRA_SKIP_ASSETS:-0}" != "1" ]; then
  log "Assets (CC0)"
  bash "$ROOT/scripts/download_assets.sh" || {
    echo "WARNING: asset download incomplete (itch.io rate limits or network). Re-run scripts/download_assets.sh later."
  }
else
  echo "ASTRA_SKIP_ASSETS=1 — assets skipped"
fi

# -----------------------------------------------------------------------------
# 9. Verification
# -----------------------------------------------------------------------------
log "Verification"
godot --version
godot47 --version
rustc --version
cargo --version
python3 --version
node --version
git lfs version
ffmpeg -version | head -1
convert --version | head -1
gltf-transform --version
gltfpack 2>&1 | head -1
forma --version
bonedry --version
hullyeah --version
jolteon --help | head -1
rootcause spec | head -1
DISPLAY=:99 LIBGL_ALWAYS_SOFTWARE=1 glxinfo -B 2>/dev/null | grep -E "Device|OpenGL core profile version" | head -2
vulkaninfo --summary 2>/dev/null | grep -E "deviceName" | head -1

if [ "${ASTRA_RUN_TESTS:-0}" = "1" ] && [ -d "$ROOT/projects/astra-smoke" ]; then
  log "HTML5 smoke test"
  ( cd "$ROOT/projects/astra-smoke" && godot --headless --path . --import >/dev/null &&
    godot --headless --path . --export-release Web build/web/index.html >/dev/null )
  python3 "$ROOT/scripts/serve_web.py" 8099 "$ROOT/projects/astra-smoke/build/web" >/dev/null 2>&1 &
  SRV=$!; sleep 2
  PLAYWRIGHT_BROWSERS_PATH="$PLAYWRIGHT_BROWSERS_PATH" node "$ROOT/scripts/test_web.mjs" | tail -20
  kill $SRV 2>/dev/null || true
fi

log "DONE"
echo "Read $ROOT/memory.md, TOOLS.md, REPOSITORIES.md, ASSETS.md, SKILLS.md, VALIDATION.md"
echo "No game has been developed. No GitHub push has been authorized."
