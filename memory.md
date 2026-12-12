# Astra Environment Memory

**Last verified:** 2026-12-12 04:55 UTC
**Workspace:** `/kaggle/working/astra-env`
**Status:** READY for Godot production on CPU-only Kaggle, with the documented exceptions in `VALIDATION.md`.
**Production:** `projects/oath/` — The Forgotten Oath, original Godot 4.8 campaign. Setup notes below are historical.

### Production checkpoint 1

The city, cast, interiors, 24 objectives, score, menus and controls are integrated. The first 49 MiB single-threaded Web build exported and the native Compatibility run produced title, gameplay and menu stills. The camera test revealed a blocked archive entrance view. Next pass: camera collision, rooftop silhouettes, gameplay regression checks and browser QA. Runtime uses GDScript state, dialogue and camera control rather than plugin dependencies. Keep publishing manual; no new publication is authorized.

### Production checkpoint 2

Added terrace gardens, roof lanes, cloth pennants, smoke, birds and time-of-night grading. Recessed both interior doorways and constrained camera travel. Distant patrols now lose alert. Headless shutdown no longer leaves playing Ogg resources. GUT passed 11 tests / 2,279 assertions with five scripted routes and all four endings. `scripts/oath_route.gd` completes the two opening objectives via input events. `scripts/oath_run.gd` steers Leon from the opening through The Long Rope without teleportation (236.65 simulated seconds with perfect sprinting and dialogue advanced immediately, no deaths). This is an automated speedrun, not player pacing. Web prefs/checkpoints use a synchronous local mirror alongside `user://` for refresh resilience.

---

### Production checkpoint 3

Browser desktop and three-contact tablet emulation passed. Per-touch camera deltas replaced browser-relative values. Native-only occlusion avoids an unsupported Web feature. Revised Markos' appearance and dialogue framing, added boss health feedback and checked the staged Git tree via an isolated clean export. Continuous route: 237.03 simulated seconds; final GUT suite passed. The user authorized the game push and Pages publication. Pages configured for GitHub Actions. See `BENCHMARK.md` and `PAGES.md`.

### Publication

Game commit `b6da088` deployed via Actions run 48937187440. Live touch browser verification passed at https://waqira8766.github.io/Game/ (menu → prologue → rooftop). Evidence in `validation/oath/live.*`.

## 1. Machine

| Item | Value |
|---|---|
| OS | Ubuntu 24.04.5 LTS (Noble), kernel `6.18.55+` |
| CPU | 4 vCPU Intel Xeon @ 2.20 GHz, x86_64 |
| RAM | 31 GiB |
| GPU | **None** (no CUDA / no hardware graphics accelerator) |
| Disk | 20 GB volume on `/kaggle/working`, ~9.7 GB free after setup |
| Display | Xvfb `:99`, 1920x1080x24 |
| Graphics | Mesa 25.2.8 **llvmpipe** (LLVM 20.1.2), OpenGL 4.5 / GLES 3.2; Vulkan 1.3 **lavapipe** CPU device |
| Browser GPU | Chromium **SwiftShader** (ANGLE Vulkan SwiftShader), WebGL 2.0 confirmed |

There is no GPU. Do not plan around EEVEE hardware rendering, Metal, CUDA, or real-time ray tracing. Godot's **Compatibility** renderer plus Mesa llvmpipe / SwiftShader is the supported path.

---

## 2. Primary toolchain

| Tool | Version | Path |
|---|---|---|
| Godot (primary) | **4.8.stable.official.6b1d9928d** | `/kaggle/working/astra-env/tools/godot/godot4` (`godot`) |
| Godot (sidecar) | **4.7.2.stable.official.ed1daf0bf** | `/kaggle/working/astra-env/tools/godot47/godot47` (`godot47`) |
| HTML5 templates | 4.8.stable and 4.7.2.stable | `/kaggle/working/astra-env/tools/godot/templates/`, installed to `~/.local/share/godot/export_templates/` |
| Rust / Cargo | 1.100.1 | `/root/.cargo/bin/` (`rustc`, `cargo` symlinked in `/usr/local/bin`) |
| Python | 3.13.18 | `/usr/bin/python3` |
| Node.js / npm | 22.23.4 / 10.8.2 | `/tools/node/bin/` |
| Playwright | 1.66.0 | `/kaggle/working/astra-env/tools/npm/bin/playwright` |
| Chromium | 160.0.8195.19 | `/kaggle/working/astra-env/tools/playwright-browsers/chromium-1259/chrome-linux64/chrome` |
| glTF Transform | 4.5.1 | `/kaggle/working/astra-env/tools/npm/bin/gltf-transform` |
| gltfpack (meshoptimizer) | 1.3 | `/kaggle/working/astra-env/tools/bin/gltfpack` |
| Git / LFS | 2.43.0 / 3.4.1 | `/usr/bin/git` |
| FFmpeg | 6.1.1 | `/usr/bin/ffmpeg` |
| ImageMagick | 6.9.12-98 | `/usr/bin/convert` |
| Xvfb | 21.1.12 | `/usr/bin/Xvfb` |
| ripgrep / fd / jq | 14.1.0 / 9.0.0 / 1.7 | `/usr/bin/rg`, `/usr/local/bin/fd`, `/usr/bin/jq` |

Full version and path table: `TOOLS.md`.

---

## 3. Sculta ecosystem (native binaries)

| Engine | Binary | Version | Installed path | License |
|---|---|---|---|---|
| Sculta | `forma` (release name; `sculta` alias) | 0.4.6 | `tools/bin/forma` | GPL-3.0 |
| BoneDry | `bonedry` | 0.2.0 | `tools/bin/bonedry` | MIT |
| Hullyeah | `hullyeah`, `hullyeah-mcp` | 0.4.0 | `tools/bin/` | MIT OR Apache-2.0 |
| Jolteon | `jolteon`, `jolteon-mcp` | 0.1.0 (built from source) | `tools/bin/` | MIT |
| RootCause | `rootcause` | 0.1.0 (built from source) | `tools/bin/` | MIT |
| Sculta WASM/MCP | `sculta-3d`, `sculta-mcp` | 0.4.6 | `tools/npm/bin/` | GPL-3.0 |

**Naming gotcha:** Sculta v0.4.6 still publishes its native CLI as `forma` after the Forma→Sculta rename. `sculta` is a symlink to `forma`; `sculta --version` reports `forma 0.4.6`. The source repo binary target is named `sculta`, but the precompiled release is `forma`. This is documented, not a broken install.

All five MCP servers answered a JSON-RPC `initialize` handshake. Example configs are in `TOOLS.md`.

---

## 4. Plugins (pinned, compatibility-tested)

| Plugin | Tag / commit | Godot 4.8 | HTML5 | Decision |
|---|---|---|---|---|
| Dialogue Manager | v4.2.0 `bbf9d2a` | yes | yes | Approved |
| Phantom Camera | v0.12.1.1 `eca3b05` | yes | yes | Approved (autoload required) |
| Godot State Charts | v0.22.5 `76d226a` | yes | yes | Approved |
| GUT | v9.7.1 `aeb5d4f` | yes | test-only | Approved for tests; exclude from export |
| LimboAI | v1.8.1 `e45e60e` + web WASM | runtime yes | yes (side.wasm) | Approved for runtime/web; **headless editor import exits 134** |

The LimboAI editor-import crash happens **after** assets import successfully, on both Godot 4.8 and 4.7.2, with the v1.8.1 prebuilt GDExtension. Runtime and HTML5 export were tested successfully. Do not re-run `--import` with LimboAI enabled in a loop; use an already-imported project or disable LimboAI while importing. No v1.9.0 prebuilt release exists yet.

---

## 5. Assets

- **1.2 GB** organized in `assets/`.
- **354 glTF + 1,449 GLB + 326 images + 184 audio files** validated: 0 missing references, 0 corrupt files.
- Quaternius CC0: Medieval Village MegaKit, Fantasy Props MegaKit, Modular Character Outfits – Fantasy, Universal Base Characters, Universal Animation Library 1 + 2.
- Kenney CC0: 14 kits / 1,444 GLB via the `shorepine/kenney` mirror (kenney.nl blocks datacenter IPs).
- Poly Haven CC0: 12 medieval props, 8 PBR texture sets, 3 HDRIs.
- OpenGameArt CC0: 8 packs, 184 audio files (swords, impacts, melee, footsteps, wind, forest ambience, RPG SFX).
- Mixamo and Freesound were **not** downloaded: both require authenticated accounts. Details in `ASSETS.md`.

---

## 6. Reference repositories

Eight gameplay references are cloned under `repos/reference/`. License caution:

- Reusable: `cozy-stylized-village-assassin` (MIT), `Godot-Third-Person-Controller` (MIT).
- Copyleft: `parkour-game` (AGPL-3.0 + commercial dual), `ParkourCharacterController` (GPL-3.0), `ProjectUltraversal` (GPL-3.0, archived).
- **No license / all rights reserved:** `Souls-Like-Controller`, `blacksite`, `Roots`. Treat these as read-only reference; do not copy code or assets into a shipped game.

Full table with commits and capabilities: `REPOSITORIES.md`.

---

## 7. Skills

- 4 repositories, **584 unique skills / 665 SKILL.md files** indexed.
- Search: `skill-search godot animation`, `skill-search --engine godot --limit 20`, or `python3 skills/skill_search.py`.
- Index: `skills/skills_index.json` and `skills/skills_index.tsv`.
- Router entry point: `skills/awesome-gamedev-agent-skills/router/SKILL.md`.

Details: `SKILLS.md`.

---

## 8. Validated pipeline

All of the following actually ran; evidence is in `logs/` and `VALIDATION.md`:

1. Sculta modeled a 3-part crate, exported GLB + PNG + SVG in **1.07 ms**.
2. Hullyeah welded/conditioned it, generated 3 convex hulls and a Godot `.tscn` in **1.8 ms**.
3. BoneDry generated a 15-joint skinned biped + 16-frame walk clip, exported Godot GLB.
4. Jolteon CPU-rendered the crate and hero (`strict=PASS`).
5. RootCause generated an 18,050-tri terrain + 600-instance forest and exported GLB; `init-kit godot4` and `generate scots_pine` also ran.
6. glTF Transform optimized a 142.9 KB animated GLB to 37.2 KB; gltfpack produced a 3.1 KB meshopt-compressed GLB.
7. Godot imported Sculta, Hullyeah, BoneDry, RootCause, Poly Haven, Kenney and Jolteon outputs in one project: 17 meshes, 1 skinned mesh, 1 animation clip.
8. A Godot 4.8 **Compatibility** HTML5 build (62 MB) ran in Chromium/SwiftShader with zero page errors, a visible scene, walking, and interaction.
9. Native Godot ran under Xvfb + Mesa llvmpipe, OpenGL 4.5.

---

## 9. First commands for Astra

```bash
cd /kaggle/working/astra-env
cat README.md
cat VALIDATION.md
cat ASSETS.md
cat SKILLS.md

# Smoke-test the toolchain again
godot --version
sculta --version
bonedry --version
hullyeah --version
jolteon --help | head
rootcause spec | head

# Search skills
skill-search godot third person controller

# Run the existing HTML5 smoke project
cd projects/astra-smoke
godot --headless --path . --export-release Web build/web/index.html
python3 /kaggle/working/astra-env/scripts/serve_web.py 8099 build/web &
node /kaggle/working/astra-env/scripts/test_web.mjs
```

Start the actual game in a **new** project directory under `projects/`; keep the smoke projects as regression fixtures.

---

## 10. Do not repeat / known traps

- Do **not** install Blender. Sculta + Hullyeah + BoneDry + Jolteon cover modeling, conditioning, rigging and rendering headlessly.
- Do **not** expect GPU rendering. Godot `gl_compatibility` only; test with `LIBGL_ALWAYS_SOFTWARE=1` and Chromium SwiftShader.
- Do **not** push to GitHub without authorization. A local git repository is prepared; no push has been made.
- Do **not** commit `assets/`, `tools/`, `repos/`, `plugins/`, `skills/` checkouts, `.godot/`, `build/`, or `cache/` to the docs repo; `.gitignore` already excludes them.
- Do **not** run LimboAI `--import` unattended; see §4.
- Quaternius downloads go through itch.io and are rate-limited (HTTP 429). Add delays; core packs are already downloaded.
- Google Drive folders for the older Quaternius packs (Knight, Dungeon, RPG Characters, separate Modular Weapons) returned Drive quota/permission errors. Core weapons/characters are covered by the packs already present.
- Native audio has no ALSA device; `AudioStreamPlayer` load is verified but audible output is not. Browser audio may require a user gesture (autoplay policy).
- `setup.sh` is syntax-checked and mirrors the executed steps, but it was not run end-to-end from a clean disk; supervise the first run.

---

## 11. Workspace map

```
astra-env/
├── memory.md  TOOLS.md  REPOSITORIES.md  ASSETS.md  SKILLS.md  VALIDATION.md  setup.sh
├── README.md
├── tools/        Godot 4.8 + 4.7.2, Playwright browsers, npm tools, ecosystem binaries
├── repos/        sculta-ecosystem/, reference/
├── plugins/      five pinned plugin checkouts
├── skills/       four skill repos + searchable index
├── assets/       quaternius/, kenney/, polyhaven/, opengameart/
├── projects/     astra-smoke/, ecosystem-import/, plugin-smoke/, plugin-web-test/, limbo-web-test/, sculta-tests/
├── scripts/      downloaders, validators, web server, Playwright tests
├── logs/         import/export/run logs, screenshots, test JSON
├── cache/        installer archives and helper manifests
└── docs/         (reserved)
```

---

## 12. Handover state

**Ready:** modeling, mesh conditioning, rigging/animation, CPU rendering, procedural world generation, glTF optimization, Godot 3D import, HTML5 export, Chromium/SwiftShader validation, five plugins, 584 searchable skills, 1.2 GB licensed assets.

**Documented exceptions:** LimboAI headless editor import crash; Mixamo/Freesound unavailable; Quaternius Drive packs unavailable; native audio unverified audibly; GPU-only paths unsupported; software-render performance low.

No untested component is marked working in this document.

---

## 13. Git persistence

- Local git repository at `/kaggle/working/astra-env` on branch `main`, tracking `origin/main`.
- `origin`: `https://github.com/waqira8766/Game.git`.
- **Pushed** after explicit authorization; first push was commit `d7e5769` (includes the earlier merge of the remote placeholder `README.md`). Check `git log` / `git ls-remote origin main` for the current head.
- `.gitignore` excludes `tools/`, `repos/`, `plugins/`, skill checkouts, `assets/`, `cache/`, `logs/`, `.godot/`, `build/`, archives, and secrets. The GitHub tree is ~4.6 MB of docs/scripts/smoke source/evidence, not the 5.3 GB local payload.
- The 5.3 GB payload is reproducible with `setup.sh` + `scripts/download_assets.sh`; third-party asset URLs and licenses are in `ASSET_LICENSE_MANIFEST.md`.
