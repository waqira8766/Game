# The Forgotten Oath — production benchmark

**Build:** Godot 4.8 stable (`6b1d9928d`), GDScript, Compatibility, single-thread WebAssembly, no native extension. CPU-only Kaggle. This report covers `projects/oath`, independently of the older setup smoke tests in `VALIDATION.md`. Evidence is in `validation/oath/` unless stated otherwise.

## What ran

[Live deployment](https://waqira8766.github.io/Game/) at `b6da088`: [GitHub Actions](https://github.com/waqira8766/Game/actions/runs/48937187440) build 19 s, deploy 10 s. Chromium mobile emulation at 896×504 loaded the public site, tapped New game, skipped the prologue and rendered the rooftop. HTML, JS, PCK and WASM all returned 200, WASM MIME correct, no recorded errors. See `live.json` and `live.jpg`.

| Test | Result | Evidence |
|---|---|---|
| Isolated import, boot and game regressions | 11/11 GUT tests, 2,279 assertions, zero engine/script error lines | `logic.log`, `logic.md` |
| Campaign logic | Five routes through 24 objectives; all four endings; five-fragment threshold and eight-fragment coda; both options on all three decisions | `test/test_logic.gd` positions the player for each objective, drives combat and progression, reloads at midpoint and epilogue |
| Continuous traversal | **All 24** in sequence from a new game, ending **The Long Rope**, zero deaths, no position changes by the test | `campaign.log`, `scripts/oath_run.gd` steers the virtual stick, supplies commands and rapidly advances dialogue at fixed simulation steps |
| First two crossings by input events | 11 checks passed including gamepad button simulation, keyboard sprint, catch and pull-up, inspection, autosave, reload and pause | `route.log` |
| Movement & combat | Jump, vault, climb, ledge grab, pull-up/drop, roll, dive, parry, counter, enemy wind-up, red dodge, both bosses, death and retry | GUT; also camera/bounds checks over 120 simulated seconds |
| Stealth and economy | Lure, investigation, detection, silent strike, blending, hiding, disengagement, captive gates, purchases, equipment, healing and persistent inventory | GUT |
| Native rendering | Mesa llvmpipe Compatibility, 1280×720. Screens include title, prologue, rooftop, street, archive, cistern, boss, map, pause, controls, inventory, shop, layout, death and ending | `stills.log`, JPGs; scenes selected by `scripts/oath_stills.gd`. Title / rooftop / cistern luminance standard deviation 56.8 / 66.4 / 24.5 (8-bit) |
| Web release | Export succeeded; ~49.3 MiB uncompressed including 32,012,415-byte WASM. Static validation checks nine files, sizes, headers, paths; staged notices in `licenses.txt` | `scripts/oath_pages.py`, `PAGES.md` |
| Desktop Chromium / Playwright | 1120×630: intro, advance/skip, jump, landing, movement, inventory, map and pause; zero page, console-error or failed-request entries | `desktop.json`, `desktop-*.jpg` |
| Tablet browser emulation | 1024×640: touch preset screen, resize, reposition, intro, virtual stick plus look, third-finger strike command, pause, reload preferences and continue. Zero recorded errors. The strike was registered while airborne, not a confirmed hit. | `tablet.json`, `tablet-*.jpg` |
| Clean build | Rebuilt the staged Git tree in an empty directory, verified 81 media hashes, imported, ran headless, exported and tested the ZIP. Final release: 49.19 MiB before transport compression. | `clean.log`, `scripts/oath_clean.py` |
| Deployment preparation | Manual workflow reviewed and actionlint run during creation. Preview served on loopback under `/Game/`, `application/wasm`, no COOP/COEP requirement. | `.github/workflows/oath-pages.yml`; see the Actions run for remote deployment status |

## Interpretation

The continuous test took **237.03 simulated seconds** with sprint, immediate navigation, ideal timing and near-instant dialogue. This is a route check, not a human playtime measurement. The 20–30-minute goal remains unverified. The campaign uses a compact 25-block district plus archive and cistern; the wider city is scenery. This is original historical fiction rather than a surveyed reconstruction.

The local Web screenshot and control tests ran before the final conversation framing, mentor costume and boss HUD adjustments. Browser status samples reached the main menu at 4.14 s desktop / 3.33 s tablet. Active SwiftShader samples mostly reported 1–2 FPS. Initial failures exposed a touch delta issue and a test assuming Leon was still on a roof after running; the fix uses per-contact position differences and tests jump before moving. Native `gallery.log` covers staged visual checks in later chapters, not independently played browser routes.

The CPU renderer sampled **2 FPS** at the native rooftop capture (422 draw calls / 412,662 primitives including shadows and UI) and 2–4 FPS in several other captures. These are point samples, not a device benchmark. Mesh LOD generation, material/zone batching, multi-mesh effects, culled animation, staggered AI, texture reduction and selectable render scale reduce work. Web defaults to 60% internal 3D resolution, no dynamic shadows, cap 30 FPS. Native has occluder boxes; the official Web template lacks occlusion culling, so Web uses visibility ranges, frustum culling and batches. **No Redmi Pad Pro, physical controller or hardware audio output was available.** The Adreno 710 target is unverified.

### Remaining limitations

- Major buildings, interiors, pillars, doors and traversal obstacles constrain travel. Small decoration, awnings, railings, people and foliage can intersect characters or camera. Edge cases include tight wall turns and overlapping figures during conversations. Some climbing poses repeat or stretch on high walls.
- Patrols use a local sight and movement model. They can search the last observed position and share alerts, but cannot climb after Leon or plan complex detours across districts. Civilians follow local loops with conversation and fear reactions. Bosses use two timing and guard patterns.
- Scenes use subtitles and animated 3D camera cuts with player-controlled line advance. No voice cast. Music, ambience and cues are included; subjective mix and Android autoplay require listening on hardware.
- Settings adjust the group size/opacity, individual positions and input response. Finger reach, physical stick feel, browser fullscreen/orientation permissions, and sustained frame pacing need real-device checks. Browser storage depends on the origin and local storage settings.

## Reproduce from the prepared workspace

```sh
cd /kaggle/working/astra-env
godot --headless --path projects/oath --import
python3 scripts/oath_test.py
godot --headless --path projects/oath --fixed-fps 60 --script ../../scripts/oath_route.gd -- --qa
godot --headless --path projects/oath --script ../../scripts/oath_run.gd -- --qa
DISPLAY=:99 LIBGL_ALWAYS_SOFTWARE=1 godot --audio-driver Dummy --path projects/oath --script ../../scripts/oath_stills.gd -- --qa
DISPLAY=:99 LIBGL_ALWAYS_SOFTWARE=1 godot --audio-driver Dummy --path projects/oath --script ../../scripts/oath_gallery.gd -- --qa
mkdir -p projects/oath/build/web
godot --headless --path projects/oath --export-release Web build/web/index.html
python3 scripts/oath_pages.py --stage --serve
```

In another terminal:

```sh
cd /kaggle/working/astra-env
PLAYWRIGHT_BROWSERS_PATH="$PWD/tools/playwright-browsers" node scripts/oath_web.mjs
```

The GUT runner requires the environment's pinned `plugins/Gut`; browser tests use the environment's Node Playwright and bundled Chromium. They are test dependencies only. `?benchmark` exposes read-only snapshots, not game commands. QA scripts use separate save names.

## Production and sourcing notes

The indexed director, gameplay, UI, stealth, combat, save, Web, graphics, optimization and release skills informed the checks. The MIT third-person orbit reference was adapted to analytic city geometry. Runtime uses a custom GDScript watch state machine, dialogue timeline and orbit camera. No LimboAI import, plugin autoload, external service, Blender, GPU or unverified meshopt extension is required.

See `projects/oath/ATTRIBUTION.md` and the four local credits manifests. Sculta → Hullyeah → Jolteon supplied the urn mesh, convex hull reference and CPU inspection. Adventure movement uses simplified analytic obstacles. BoneDry contributed streamer motion, Quaternius the skinned cast and clips, RootCause the garden cards. Poly Haven materials and OpenGameArt sounds were adapted locally. The illustration service returned a credential error; the title illustration is original local artwork from `scripts/oath_paint.py`. Icons are authored SVG paths. `MEDIA.sha256` records the runtime media.

### Self-assessment (0–3)

| Category | Score | Observation |
|---|---:|---|
| Art direction | 2 | Shared brass, red and indigo palette, recurring seal and cloth motif |
| Hero/player | 2 | Bespoke coat and scarf, readable silhouette and skinned gestures |
| Obstacles/enemies | 1 | Recognizable armour but repeated patrol silhouettes |
| Rewards/interactables | 2 | Distinct arched door, trade carpet, fragment and chest |
| World/environment | 2 | Detailed vistas and interiors; repeating rectangular insulae |
| Materials/textures | 2 | Painted, tiled and downsampled surface detail |
| Lighting/render | 2 | Graded chapters and lantern pools; reduced Web shadows |
| VFX/motion | 2 | Smoke, flock, cloth movement, combat and landing feedback |
| UI/HUD | 2 | Illustrated menu, bespoke glyphs and configurable input |
| Performance evidence | 1 | Software captures and counters; physical mobile performance unmeasured |

Average **1.8/3**. The indexed premium gate is not met. The director's automated report audit also expects external provider credential probes; those were not performed. No external API keys were required for the chosen local production pipeline.

**Skill-loading and reference ledger:** indexed `godot-ai-skills/skills/godot-game-director`, gameplay workflows, physics selection, UI patterns and mobile fit, debug/profile, QA/release checklists and visual scorecard; `Game-Dev-Agentic-Skills` stealth, combat, save and Web patterns. These were consulted as design references, not shipped code. **Phase ledger:** gameplay systems and content integrated; graphics inspected and revised; UI implemented; QA and release checks recorded above. Hardware and public deployment remain outside the verified scope.
