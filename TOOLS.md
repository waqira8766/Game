# Installed Tools, Versions and Executable Paths

**Verified:** 2026-12-12 04:55 UTC on Ubuntu 24.04.5 LTS, x86_64, 4 vCPU, 31 GiB RAM, no GPU.

`PATH` additions used by this environment:

```bash
export PATH="/kaggle/working/astra-env/tools/bin:/kaggle/working/astra-env/tools/npm/bin:/root/.cargo/bin:$PATH"
export PLAYWRIGHT_BROWSERS_PATH=/kaggle/working/astra-env/tools/playwright-browsers
export DISPLAY=:99
```

---

## 1. Core engines

| Tool | Version | Executable | Verification | Notes |
|---|---|---|---|---|
| Godot | **4.8.stable.official.6b1d9928d** | `/kaggle/working/astra-env/tools/godot/godot4` (symlink `godot`) | `godot --version`; HTML5 export + Chromium run passed | Primary engine, Compatibility renderer |
| Godot | **4.7.2.stable.official.ed1daf0bf** | `/kaggle/working/astra-env/tools/godot47/godot47` (symlink `godot47`) | `godot47 --version`; headless runtime tested | Sidecar for plugin/editor compatibility |
| HTML5 templates 4.8 | `4.8.stable` | `/kaggle/working/astra-env/tools/godot/templates/4.8.stable/` and `~/.local/share/godot/export_templates/4.8.stable/` | Export produced `index.wasm` + `index.pck` | All web variants (threads/nothreads/dlink) |
| HTML5 templates 4.7.2 | `4.7.2.stable` | `/kaggle/working/astra-env/tools/godot/templates/4.7.2.stable/` and `~/.local/share/godot/export_templates/4.7.2.stable/` | Present, matching version | Not yet used for an export |

Godot export templates were extracted from the official `.tpz`; the 1.3 GB archive was pruned after installing the web variants. Full template archives can be re-downloaded by `setup.sh`.

---

## 2. Languages and runtimes

| Tool | Version | Path | Notes |
|---|---|---|---|
| Rust | 1.100.1 (20ddd0171 2026-11-25) | `/root/.cargo/bin/rustc`, symlink `/usr/local/bin/rustc` | `rustup` minimal profile, stable |
| Cargo | 1.100.1 (3acc79c0c 2026-11-05) | `/root/.cargo/bin/cargo`, symlink `/usr/local/bin/cargo` | Built Jolteon + RootCause |
| rustup | current | `/root/.cargo/bin/rustup` | |
| Python | 3.13.18 | `/usr/bin/python3` | pip 26.2.2 at `/usr/local/bin/pip3` |
| Node.js | 22.23.4 | `/tools/node/bin/node` | |
| npm | 10.8.2 | `/tools/node/bin/npm` | prefix `/kaggle/working/astra-env/tools/npm` |
| Java | OpenJDK 21.0.12.1 | `/usr/bin/java` | Present in base image, not required |

Python packages installed for this setup: `gdown 5.2.2` (Google Drive attempts), Pillow/PyYAML available, `playwright` is the Node package (not the Python package). `pip` is available for project dependencies.

---

## 3. Graphics, browser and test stack

| Tool | Version | Path | Verification |
|---|---|---|---|
| Playwright | 1.66.0 | `/kaggle/working/astra-env/tools/npm/bin/playwright` (symlink `/usr/local/bin/playwright`) | Drove Chromium through two Godot web builds |
| Chromium | 160.0.8195.19 (Playwright build 1259) | `/kaggle/working/astra-env/tools/playwright-browsers/chromium-1259/chrome-linux64/chrome` | WebGL 2.0 via SwiftShader |
| Chromium headless shell | 160.0.8195.19 | `/kaggle/working/astra-env/tools/playwright-browsers/chromium_headless_shell-1259/chrome-headless-shell-linux64/chrome-headless-shell` | Used by Playwright headless |
| SwiftShader | bundled `libvk_swiftshader.so` | `.../chrome-linux64/libvk_swiftshader.so` | Renderer reported `ANGLE (Google, Vulkan 1.3.0 (SwiftShader Device (Subzero)))` |
| Mesa | 25.2.8 | system | `glxinfo -B` → llvmpipe, OpenGL 4.5 core, GLES 3.2 |
| LLVMpipe | LLVM 20.1.2, 256-bit | Mesa driver | Native Godot renderer string confirmed |
| Vulkan | 1.3.275 loader; lavapipe device API 1.4.318 | system | `vulkaninfo --summary` → CPU device `llvmpipe` |
| Xvfb | 21.1.12 | `/usr/bin/Xvfb` | `:99` 1920x1080x24 running |

Chromium launch flags used for software WebGL:

```bash
--no-sandbox --use-gl=angle --use-angle=swiftshader --enable-unsafe-swiftshader
```

Native Godot software rendering:

```bash
DISPLAY=:99 LIBGL_ALWAYS_SOFTWARE=1 godot --path <project> --rendering-driver opengl3
```

---

## 4. Media and asset tools

| Tool | Version | Path | Verification |
|---|---|---|---|
| FFmpeg | 6.1.1-3ubuntu5 | `/usr/bin/ffmpeg` | `ffprobe` validated 184 audio files |
| ImageMagick | 6.9.12-98 Q16 | `/usr/bin/convert`, `/usr/bin/identify` | Used for image checks |
| glTF Transform | 4.5.1 | `/kaggle/working/astra-env/tools/npm/bin/gltf-transform` | `inspect`, `optimize --compress meshopt` tested |
| gltfpack (meshoptimizer) | 1.3 | `/kaggle/working/astra-env/tools/bin/gltfpack` | Produced `EXT_meshopt_compression` GLB |
| Git | 2.43.0 | `/usr/bin/git` | Cloned 21 repos |
| Git LFS | 3.4.1 | `/usr/bin/git-lfs` | `git lfs install` run; LFS assets skipped by design |
| ripgrep | 14.1.0 | `/usr/bin/rg` | |
| fd | 9.0.0 (`fdfind` 9.0.0) | `/usr/local/bin/fd` → `/usr/bin/fdfind` | |
| jq | 1.7 | `/usr/bin/jq` | |
| unzip / zip / 7z | system | `/usr/bin/unzip`, `/usr/bin/zip`, `/usr/bin/7z` | Archive extraction |

---

## 5. Build dependencies

Installed via apt: `build-essential` (gcc 13.3.0), `cmake 3.31.10`, `ninja 1.13.2`, `pkg-config 1.8.1`, `libssl-dev`, X11/GL/EGL/GLES headers, `libasound2-dev`, `libpulse-dev`, `libvulkan1`, `mesa-vulkan-drivers`, `vulkan-tools`, Chromium runtime libraries, `fonts-liberation`.

apt logs: `logs/apt-update.log`, `logs/apt-install.log`.

---

## 6. Sculta ecosystem binaries

All are in `/kaggle/working/astra-env/tools/bin/` (also symlinked into `/usr/local/bin`).

| Binary | Version | Size | SHA-256 | Provenance |
|---|---:|---:|---|---|
| `forma` (Sculta) | 0.4.6 | 3.1 MB | `e6d845b1abe43d9f451cdbc8d310b336783b13895e4e7dd2a5cb284b6d88067b` | Prebuilt `forma-linux-x86_64-musl.tar.gz`, release v0.4.6 |
| `bonedry` | 0.2.0 | 2.6 MB | `66dae82876915ee34c7962533b3e59c1ab2b7751d256cb8001628a33b08626cb` | Prebuilt `bonedry-linux-x86_64.tar.gz`, release v0.2.0 |
| `hullyeah` | 0.4.0 | 1.5 MB | `6334f7750112e50a379c248526e479d2d66ebcc44e347d77e8c8e37e55c171e4` | Prebuilt release v0.4.0 |
| `hullyeah-mcp` | 0.4.0 | 1.5 MB | `c56b51ba724f87a75c3949b82fafc5e9639511b5976b456042bcabc6d0396945` | Prebuilt release v0.4.0 |
| `jolteon` | 0.1.0 | 1.9 MB | `1a8acf1ddbb70ad4c8a9dbd4761b0ba219bce0c5c37b56b8ae4447ff34e38661` | Built from commit `211fdc4` |
| `jolteon-mcp` | 0.1.0 | 1.8 MB | `f95d58bf64cb0f826c7b60be279b8c97701697bcf3c48375328e61543e4c59cb` | Built from commit `211fdc4` |
| `rootcause` | 0.1.0 | 3.0 MB | `521d56fc9f90da29fa829d82115de00e9e684f4db41ae69ee3ad1669e7dc8c29` | Built from commit `3c993c5` |
| `gltfpack` | 1.3 | 4.0 MB | `595441045457bf3d069ec14fa807b1034d324db003bd66ac6377977cc11e7da3` | Prebuilt `gltfpack-ubuntu.zip`, meshoptimizer v1.3 |

Aliases/notes:

- `/usr/local/bin/sculta` → `forma` (Sculta's release binary still carries the old `forma` name).
- `/usr/local/bin/sculta-3d` and `/usr/local/bin/sculta-mcp` → npm `sculta-3d@0.4.6` (native + WASM + MCP).
- `bonedry mcp`, `hullyeah-mcp`, `jolteon-mcp`, `rootcause mcp` are native MCP servers.
- All five MCP servers returned a valid `initialize` response in smoke tests.

MCP configuration example (OpenCode / Claude Code / Codex style):

```json
{
  "mcpServers": {
    "sculta":    { "command": "sculta-mcp" },
    "bonedry":   { "command": "bonedry", "args": ["mcp"] },
    "hullyeah":  { "command": "hullyeah-mcp" },
    "jolteon":   { "command": "jolteon-mcp" },
    "rootcause": { "command": "rootcause", "args": ["mcp"] }
  }
}
```

---

## 7. Verification commands

```bash
godot --version                                  # 4.8.stable...
godot47 --version                                # 4.7.2.stable...
godot --headless --path projects/astra-smoke --quit-after 30
sculta --version                                 # forma 0.4.6
bonedry --version                                # bonedry 0.2.0
hullyeah --version                               # hullyeah 0.4.0
jolteon --help | head -3
rootcause spec | head -3
rustc --version && cargo --version
node --version && npm --version
playwright --version
gltf-transform --version
gltfpack 2>&1 | head -1
ffmpeg -version | head -1
convert --version | head -1
DISPLAY=:99 LIBGL_ALWAYS_SOFTWARE=1 glxinfo -B | head -12
vulkaninfo --summary | sed -n '/GPU0/,+8p'
```

Expected graphics strings:

```
Device: llvmpipe (LLVM 20.1.2, 256 bits)
OpenGL core profile version string: 4.5 (Core Profile) Mesa 25.2.8
deviceName = llvmpipe (LLVM 20.1.2, 256 bits)
```

---

## 8. Environment variables

`DISPLAY=:99` is needed for native windowed Godot. `Xvfb :99` is running; if it dies:

```bash
Xvfb :99 -screen 0 1920x1080x24 -nolisten tcp >/kaggle/working/astra-env/logs/xvfb.log 2>&1 &
```

`PLAYWRIGHT_BROWSERS_PATH` must point at the bundled browsers:

```bash
export PLAYWRIGHT_BROWSERS_PATH=/kaggle/working/astra-env/tools/playwright-browsers
```

A convenience shell profile is provided at `/kaggle/working/astra-env/scripts/env.sh`.
