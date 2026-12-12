# Asset Inventory

**Root:** `/kaggle/working/astra-env/assets/`
**Total:** ~1.2 GB, **354 glTF / 1,449 GLB / 326 images / 184 audio files**
**Validation:** `logs/asset-validation.json` — **0 missing references, 0 corrupt files**.
**Full license table:** `ASSET_LICENSE_MANIFEST.md`.

All downloaded assets are intended for a medieval / fantasy third-person action game. No Blender assets were used and Blender is not installed.

---

## 1. Summary by source

| Source | License | Packs / items | Model/audio count | Size | Path |
|---|---|---|---:|---:|---|
| **Quaternius** | CC0 1.0 | 6 packs (Medieval Village, Fantasy Props, Outfits, Base Characters, UAL1, UAL2) | 342 glTF + 5 GLB | 863 MB | `assets/quaternius/` |
| **Kenney** | CC0 1.0 | 14 3D kits | 1,444 GLB | 34 MB | `assets/kenney/3d/` |
| **Poly Haven** | CC0 1.0 | 12 props, 8 PBR texture sets, 3 HDRIs | 23 items, 122 files | 76 MB | `assets/polyhaven/` |
| **OpenGameArt** | CC0 (one dual CC0/OGA-BY) | 8 audio packs | 184 WAV/OGG | 54 MB | `assets/opengameart/audio/` |

All four sources permit commercial use without royalties. CC0 does not require attribution; authors are still credited in the manifest as good practice.

---

## 2. Quaternius (CC0)

### Packs

| Pack | Local path | glTF | GLB | FBX | Size | Contents |
|---|---|---:|---:|---:|---:|---|
| Medieval Village MegaKit (Standard) | `quaternius/medieval-village-megakit/` | 176 | 0 | 176 | 169 MB | Modular walls, doors, windows, floors, roofs, balconies, props, vines; 2 m grid; PBR textures |
| Fantasy Props MegaKit (Standard) | `quaternius/fantasy-props-megakit/` | 94 | 0 | 94 | 157 MB | Crates, barrels, chests, furniture, swords, axes, shields, tools, candles, banners |
| Modular Character Outfits – Fantasy | `quaternius/modular-character-outfits-fantasy/` | 54 | 0 | 54 | 430 MB | Modular fantasy outfits (peasant/ranger/knight/mage), skinned to a humanoid rig |
| Universal Base Characters | `quaternius/universal-base-characters/` | 18 | 0 | 26 | 131 MB | 6 base bodies (male/female, 3 proportions), 20 hairstyles/beards; humanoid rigs |
| Universal Animation Library 1 | `quaternius/universal-animation-library/` | 0 | 2 | 2 | 61 MB | 43 humanoid clips per GLB (idle, walk, jog, sprint, jump, roll, sword, spell, hits, deaths, sitting, etc.) |
| Universal Animation Library 2 | `quaternius/universal-animation-library-2/` | 0 | 3 | 3 | 70 MB | 43 additional clips per GLB; same humanoid skeleton |

### Facts verified

- All six packs are **CC0 1.0** (their bundled `License*.txt` files say so).
- The glTF files ship with bare texture names while textures live in a sibling `Textures/` directory. The setup normalized this by copying referenced textures beside the `.gltf` files, so they now import without manual repair.
- `Universal Base Characters` includes two full-body skinned meshes (`Superhero_Female_FullBody.gltf`, `Superhero_Male_FullBody.gltf`, 1 skin each) plus hairstyles/eyebrows rigged to the head bone.
- `UAL1_Standard.glb` and `UAL2_Standard.glb` each contain **1 skinned mesh, 1 skin (65 joints), 43 animations**. Godot imports the clips with `_Loop` stripped (`Idle_Loop` → `Idle`, `Walk_Loop` → `Walk`) — verified in the smoke project.
- The weapons need is covered by Fantasy Props MegaKit (swords, axes, shields, bows) and Kenney Weapon Kit.
- Older Quaternius packs distributed only through Google Drive (Animated Knight, Modular Dungeon, RPG Characters, separate Modular Weapons) were **not** acquired: Drive returned quota/permission errors for those public folders. The core character, outfit, animation, environment and weapon needs are still covered.

### Import notes

- Quaternius models are Y-up after glTF export and use real-world-ish metres. Modular walls are ~2 m wide.
- Texture sets use `T_*_BaseColor`, `T_*_Normal`, `T_*_ORM` (or `_Roughness`). Godot 4 imports the glTF PBR material graph; ORM is interpreted as occlusion/roughness/metallic packed when authored that way.
- The `550 MB` outfit expansion includes legacy duplicate texture copies; it is safe to prune `Legacy/` if disk pressure appears.

---

## 3. Kenney (CC0)

Source: the **`shorepine/kenney`** GitHub mirror of the Kenney library (commit `3694c6879e487c108f55677be7dd2ca75b07cc3b`), because `kenney.nl` returns HTTP 403 from this datacenter IP. The mirror's `LICENSE.txt` confirms CC0 and preserves Kenney's kits.

| Kit | Models | Size | Use |
|---|---:|---:|---|
| castle | 76 | 2.2 MB | Walls, gates, siege engines, towers |
| fantasy-town | 167 | 2.8 MB | Walls, roofs, stalls, fountains, trees, lanterns, windmill |
| modular-buildings | 108 | 1.0 MB | Building shells and pieces |
| building | 79 | 1.1 MB | Exteriors |
| modular-dungeon | 39 | 7.2 MB | Dungeon corridors/rooms |
| graveyard | 91 | 3.4 MB | Gravestones, fences, props |
| furniture | 140 | 2.2 MB | Interior props |
| nature | 329 | 3.6 MB | Trees, rocks, plants |
| mini-forest | 22 | 880 KB | Small forest set |
| mini-characters | 26 | 3.4 MB | Static low-poly characters |
| prototype | 145 | 2.1 MB | Greybox blocks |
| retro-fantasy | 105 | 1.3 MB | Retro-style fantasy kit |
| survival | 80 | 1.5 MB | Survival props |
| weapon | 37 | 2.0 MB | Melee/ranged weapons |

All GLBs reference `Textures/colormap.png`; the kit's `Textures/` folder is preserved beside the models. Imported successfully in Godot (windmill, wall, roof, stall, fountain, tree, lantern, cart).

**Not included:** Kenney skinned/animated character FBX packs are excluded from the mirror. Rigged characters come from Quaternius and BoneDry.

---

## 4. Poly Haven (CC0)

Real-world PBR quality, 1k resolution chosen to keep the workspace and HTML5 build small. Higher resolutions can be fetched with `scripts/download_polyhaven.py` by changing `1k` to `2k/4k`.

### Props (12, 49 MB)

| Asset | Author | Files |
|---|---|---|
| Wooden Crate 01 | James Ray Cock | glTF + bin + 3 textures |
| Wooden Barrels 01 | James Ray Cock | glTF + bin + 3 textures |
| Treasure Chest | Rico Cilliers | glTF + bin + 3 textures |
| Wooden Lantern 01 | James Ray Cock | glTF + bin + 3 textures |
| Large Castle Door | Tina | glTF + bin + 3 textures |
| Modular Fort 01 | Rico Cilliers | glTF + bin + 3 textures |
| Gothic Statue | Benny Weimer | glTF + bin + 3 textures |
| Kite Shield | Ulan Cabanilla | glTF + bin + 3 textures |
| Antique Estoc | James Ray Cock, Ulan Cabanilla | glTF + bin + 3 textures |
| Ornate Medieval Mace | Ulan Cabanilla | glTF + bin + 3 textures |
| Cannon 01 | Yann Kervran, James Ray Cock | glTF + bin + 3 textures |
| Wooden Table 02 | Serhii Khromov | glTF + bin + 3 textures |

Each model lives in `assets/polyhaven/models/<id>/` with a `*_1k.gltf` and its textures. Verified with `gltf-transform inspect` and imported into Godot (treasure chest, 5 meshes).

### PBR textures (8 sets, 23 MB)

`medieval_blocks_02` (Rob Tuytel), `medieval_wood` (Rob Tuytel), `old_stone_wall_02` (Charlotte Baglioni), `plastered_wall_03` (Rob Tuytel), `clay_roof_tiles_02` (Amal Kumar), `cobblestone_floor_04` (Rob Tuytel), `wood_floor_worn` (Dimitrios Savva), `thatch_roof_angled` (Rob Tuytel, Dimitrios Savva).

Sets include diffuse, OpenGL normal, roughness, AO and packed ARM at 1k. Path: `assets/polyhaven/textures/<id>/`.

### HDRIs (3, 5 MB)

- `studio_small_03` (Greg Zaal) — neutral product/character lighting.
- `forest_slope` (Andreas Mischok) — outdoor forest lighting.
- `kloofendal_48d_partly_cloudy` (Greg Zaal) — overcast outdoor sky.

Path: `assets/polyhaven/hdris/*_1k.hdr`. Godot can import `.hdr` as environment; Jolteon can consume it with `--env`.

---

## 5. OpenGameArt audio (CC0)

Path: `assets/opengameart/audio/`. 184 files, 54 MB, all validated by `ffprobe`.

| Pack | Files | Author | License | Content |
|---|---:|---|---|---|
| `rpg_sound_pack/` | 96 | artisticdude | CC0 | RPG combat, magic, UI, doors, monsters, world |
| `RPGsounds_Kenney/` | 51 | Kenney | CC0 | RPG interface/combat SFX |
| `sword_attacks/` | 10 | StarNinjas | CC0 | Sword swings/attacks |
| `sword_clashes/` | 10 | StarNinjas | CC0 | Sword clashes/parries |
| `different_steps/` | 8 | TinyWorlds | CC0 | Footsteps on wood, stone, leaves, gravel, mud |
| `melee_sounds/` | 3 | remaxim | CC0 | Melee weapon hits |
| `wind1.wav` … `wind4.wav` | 4 | Luke.RUSTLTD | CC0 | Wind ambience loops |
| `creepy_forest.ogg` | 1 | Augmentality (Brandon Morris) | CC0 / OGA-BY 3.0 (dual) | 3:36 forest ambience |
| `medieval_weapon_impacts.ogg` | 1 | Ben Jaszczak & Brian Nelson | CC0 | 7:22 medieval weapon impact montage |

For `creepy_forest.ogg`, the page offers CC0 and OGA-BY 3.0; this project relies on the CC0 option. If a downstream release wants to remove ambiguity, credit "Augmentality (Brandon Morris)" or replace the file.

Native audio playback has no ALSA device in this container; files load in Godot but audible output was not verified. Browser audio may require a user gesture due to autoplay policy.

---

## 6. Sources not acquired (explicitly documented)

| Source | Status | Reason | Workaround |
|---|---|---|---|
| **Mixamo** | Not downloaded | Requires an authenticated Adobe account; no anonymous API/download path | Quaternius Universal Animation Library (86 clips), BoneDry procedural clips |
| **Freesound** | Not downloaded | Requires account/API token; unauthenticated downloads are previews only | OpenGameArt CC0 packs, Kenney RPG audio |
| Quaternius Animated Knight / Modular Dungeon / RPG Characters / separate Modular Weapons | Not downloaded | Public Google Drive folders returned quota/permission errors (`gdown` could not fetch files) | Quaternius base characters + outfits + animations, Kenney castle/dungeon kits, Fantasy Props weapons |
| kenney.nl direct downloads | Blocked | HTTP 403 from datacenter IP | `shorepine/kenney` CC0 mirror, pinned commit |

No asset was copied from a repository with an unclear or restrictive license.

---

## 7. Recommended asset workflow

```bash
# 1. Inspect any glTF/GLB before import
gltf-transform inspect asset.glb

# 2. Optimize / dedupe / compress for web
gltf-transform optimize in.glb out.glb --compress meshopt --texture-compress webp

# or meshoptimizer's gltfpack
gltfpack -i in.glb -o out.glb -cc

# 3. Mesh conditioning / collision hulls / Godot scene
hullyeah eval --in in.glb -e 'm = load("-") | weld | fix_normals | decimate(tris=2000) | decompose(max_hulls=8) | physics()' \
  --glb out.glb --tscn out.tscn --png preview.png

# 4. Import into Godot and verify
godot --headless --path <project> --import
```

**Compression caveat:** gltfpack and glTF Transform both produced valid meshopt-compressed files, but Godot import of `EXT_meshopt_compression`/quantized GLBs was **not** separately tested. The tested Godot import path uses uncompressed glTF/GLB. Validate compressed files in Godot before shipping them.

---

## 8. Attribution

CC0 does not require attribution. If the project wants a credits screen, use:

- Quaternius — https://quaternius.com (CC0)
- Kenney — https://kenney.nl (CC0)
- Poly Haven — https://polyhaven.com (CC0; individual authors in the manifest)
- OpenGameArt contributors — authors listed in §5 (CC0)

The complete per-file provenance, source URL and license is in `ASSET_LICENSE_MANIFEST.md`.
