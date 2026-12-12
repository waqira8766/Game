# Repository Inventory

**Base:** `/kaggle/working/astra-env`
**All clones were shallow (`--depth 1`) and Git LFS smudge was skipped.** Commits below are the exact checked-out tips as of 2026-12-12. Plugins are pinned to release tags.

---

## 1. Sculta ecosystem

Path: `repos/sculta-ecosystem/`

| Repo | Commit | Version | License | Size | Capability / Role |
|---|---|---:|---|---:|---|
| [sculta](https://github.com/wrong-nebula/sculta) | `f1f298da1bf29461afbb577454a8714f7a1116c7` | 0.4.6 | **GPL-3.0** | 24 MB | Pure-Rust headless polyhedral modeling, booleans, bevel/shell/subsurf, glTF/OBJ/STL/STEP/3MF export, zero-GPU studio PNG/SVG renderer, MCP + WASM. Release binary is still named `forma`. |
| [bonedry](https://github.com/wrong-nebula/bonedry) | `be28c17cebe86d4c6d7d508c2ac3c9a39c2efabc` | 0.2.0 | **MIT** | 27 MB | Rigging, skinning (GVB/DQS/CoR), IK, XPBD cloth/hair, procedural walk/run/combat, glTF/Godot/Unity/UE/Spine/USD export, MCP. |
| [hullyeah](https://github.com/wrong-nebula/hullyeah) | `da43dee73d5c20b9f2c15b2b71158d02223973be` | 0.4.0 | **MIT OR Apache-2.0** | 7.4 MB | Mesh conditioning: weld/repair, QEM decimation, LOD, UV atlas, quad retopo, voxel remesh, normal/AO/ORM bake, CoACD hulls, physics/MJCF/URDF/USD, Godot `.tscn`; MCP. |
| [jolteon](https://github.com/wrong-nebula/jolteon) | `211fdc43be42782a6597f5432a77b14f6e5b5b29` | 0.1.0 | **MIT** | 49 MB | Headless CPU 3D renderer (realtime/fast/path-trace), OpenPBR, HDR/EXR, turntable/contact sheets, 9-invariant strict render oracle, MCP; optional Vulkan/Metal deleted on this CPU host. |
| [rootcause](https://github.com/wrong-nebula/rootcause) | `3c993c50bb1ac86576d937660b1fc7a65131b9a1` | 0.1.0 | **MIT** | 134 MB | Procedural nature/world engine: terrain, erosion, trees, ecosystems, rocks, water, roads, wind, impostors, Godot kit; MCP. |

Source checkouts are retained for docs/examples and rebuilding. Prebuilt binaries are used where published; Jolteon and RootCause were built from source because they have no GitHub release binaries.

Build logs: `logs/build-jolteon.log`, `logs/build-rootcause.log`.

### Sculta workflow notes

- `forma spec` / `sculta spec` is the compact language reference.
- `eval --strict --scene --out x.glb --render x.png --draw x.svg` builds, validates, exports, renders and blueprints in one process.
- `--scene` exports all named parts; without it only the last-modified part is exported.
- Hullyeah accepts `.glb/.obj/.stl`, conditions in Z-up metres, and exports Godot Y-up automatically.
- BoneDry's `--out x.godot.glb` writes a Godot-ready skinned GLB plus `.bonemap.tres`.
- Jolteon `render file.glb --mode fast|realtime|pt --out x.png` is CPU-only; `strict=PASS` is its built-in oracle.
- RootCause `eval script.rcp --out glb,quad_png,manifest --out-dir out` emits one file per named asset; use `target("godot4")` for Godot-ready orientation.
- RootCause's optional RootCause environment integration is present as `rootcause mcp`.

---

## 2. Godot plugins

Path: `plugins/` (source), installed copies in test projects.

| Plugin | Tag / commit | License | Godot target | HTML5 | Decision |
|---|---|---|---:|---|---|
| [Dialogue Manager](https://github.com/nathanhoad/godot_dialogue_manager) | `v4.2.0` / `bbf9d2a5f6a9eaa276310eea8b1379a936239d2e` | MIT | 4.6+ | Passed | **Approved** |
| [Phantom Camera](https://github.com/ramokz/phantom-camera) | `v0.12.1.1` / `eca3b05b2124e6936b284b170eacd981b57da414` | MIT | 4.x | Passed | **Approved**; requires `PhantomCameraManager` autoload |
| [Godot State Charts](https://github.com/derkork/godot-statecharts) | `v0.22.5` / `76d226a3efac66a72aea825382b320c94808f409` | MIT | Godot 4 | Passed | **Approved**; a `StateChart` needs exactly one child state |
| [GUT](https://github.com/bitwes/Gut) | `v9.7.1` / `aeb5d4f3f7f0a6c9b5e178876d6c99b791fda605` | MIT | 4.7.x officially | n/a (test-only) | **Approved for tests**; 2/2 smoke tests passed on 4.8 |
| [LimboAI](https://github.com/limbonaut/limboai) | `v1.8.1` / `e45e60e976dafab7f2c15cc341ae366e4cf3352b` + GDExtension release | MIT | 4.6+ | Passed (`index.side.wasm`) | **Approved for runtime/export**; headless `--import` exits 134 |

LimboAI details:

- Prebuilt GDExtension `limboai+v1.8.1.gdextension-4.6.zip` (32 MB) includes Linux, Android, iOS, macOS, Windows and web WASM binaries.
- Web export with `variant/extensions_support=true` produced a 35 MB `index.side.wasm`; Chromium loaded `BTPlayer` and `LimboHSM` successfully.
- `godot --headless --path <limbo-project> --import` exits with code 134 **after** the asset import completes, on both 4.8 and 4.7.2. Runtime and export are unaffected. No v1.9.0 release binaries exist yet.
- Editor GUI use was not validated. For editor sessions, consider disabling LimboAI or using the runtime-tested path.

Plugin source includes `godot-statecharts/addons/gut` (an old 9.0.1 copy for its own tests). When installing State Charts, copy only `addons/godot_state_charts`; do not copy the nested GUT.

---

## 3. Gameplay reference repositories

Path: `repos/reference/`

| Repo | Commit | License | Size | Useful capability | Reuse |
|---|---|---|---:|---|---|
| [cozy-stylized-village-assassin](https://github.com/hasaneyldrm/cozy-stylized-village-assassin) | `be164758df88ca24d214b126847c957c30971635` | **MIT** | 194 MB | Third-person athletic controller, sprint/roll/attack/vault, double jump, 65-bone animation, stylized daylight shader, animated villagers, enterable tower | **Code reusable with attribution** |
| [parkour-game](https://github.com/dragon-fish/parkour-game) | `290cc7c4656b9bd63d234459173fd83faa375b13` | **AGPL-3.0** + commercial dual | 17 MB | Mirror's Edge-measured run/jump/slide/vault/wall-run/ledge-grab/roll, first + third person, one movement stack | Reference or AGPL/commercial license only |
| [Souls-Like-Controller](https://github.com/Prashanna135/Souls-Like-Controller) | `39ca644e999ebf2d5c56ed94517fd1eba1695142` | **No license** | 121 MB | AnimationTree melee state machine, combo chaining, hit reactions, lock-on, weapon swapping, enemy AI | **Reference only — all rights reserved** |
| [ParkourCharacterController](https://github.com/anandamous/ParkourCharacterController) | `660a85d63aef44d92721da20379c897071bf1aa8` | **GPL-3.0** | 105 MB | CharacterBody3D first/third person parkour: walk/run/crouch/jump/vault/climb/wall-run, camera swap | GPL-compatible projects only |
| [Godot-Third-Person-Controller](https://github.com/Jeh3no/Godot-Third-Person-Controller) | `380d949d2324a4ee6264d96753217ddfbaaab9ab` | **MIT** | 9.7 MB | Simple complete FSM third-person controller, camera, properties HUD; fork of Godot-Plush-Character | **Code reusable with attribution** |
| [blacksite](https://github.com/nuxdie/blacksite) | `68c25be2be34a901635fb04161c95e375c7e70a0` | **No license** | 54 MB | Tactical stealth FPS, Godot 4.7, interaction/stealth systems, level | **Reference only** |
| [ProjectUltraversal](https://github.com/Metal-666/ProjectUltraversal) | `ac186445a49961f127809316579b0bf536335e06` | **GPL-3.0** (repo archived) | 78 MB | Parkour with procedural animations, replay system, foot placement | GPL-compatible projects only |
| [Roots](https://github.com/Roanger/Roots) | `71628bb4abbf5ba587f1ad3a721409a85378648b` | **All rights reserved** | 1.1 GB | Cozy multiplayer farming, procedural low-poly worlds, crafting, animals, combat, GD-Sync | **Reference only** |

No reference repository code has been copied into the smoke projects. The only third-party code in the smoke project is the CC0/MIT assets and the five explicitly tested plugins.

---

## 4. Skill repositories

Path: `skills/`

| Repo | Commit | License | Size | Content |
|---|---|---|---:|---|
| [awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills) | `38c4a0267b7fc7e454a53186992ba30d209f04ac` | Apache-2.0 | 14 MB | 79 skills + router across 12 engines, checked against engine releases |
| [godot-ai-skills](https://github.com/hbilal9/godot-ai-skills) | `4770a8baf392bbf0437536e23e3701f66f659d7c` | MIT | 1.2 MB | 9 Godot 4.6 production skills (director, UI, 3D, QA, audio, release) |
| [game-dev-skills](https://github.com/mulosbron/game-dev-skills) | `90044236f53f5f0fd2724d436684aa04aa37d582` | NOASSERTION (repo license file; includes third-party sub-packs) | 90 MB | 100 top-level skills + Blender/awesome/studio sub-skills, 41 Python CLIs, 30 libraries |
| [Game-Dev-Agentic-Skills](https://github.com/thedivergentai/Game-Dev-Agentic-Skills) | `db004d74c40686ca2f7a35fe067b119a9cda593e` | LGPL-3.0 | 41 MB | 184 Godot 4.7+/Bevy 0.20+ skills, 27 genre blueprints, persona orchestration |

Indexing and search are documented in `SKILLS.md`.

---

## 5. Clone manifest

Raw manifests used by the clone script:

- `cache/manifest-sculta.txt`
- `cache/manifest-reference.txt`
- `cache/manifest-plugins.txt`
- `cache/manifest-skills.txt`

Clone logs: `logs/clones/*.log`.

To inspect the current state:

```bash
cd /kaggle/working/astra-env
for d in repos/sculta-ecosystem/* repos/reference/* plugins/* skills/*; do
  [ -d "$d/.git" ] && printf "%-60s %s %s\n" "$d" "$(git -C "$d" rev-parse --short HEAD)" "$(git -C "$d" describe --tags --always)"
done
```
