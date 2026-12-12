# Asset License Manifest

**Generated:** 2026-12-12
**Scope:** every third-party asset file downloaded into `/kaggle/working/astra-env/assets/`.
**Validation:** 354 glTF, 1,449 GLB, 326 images, 184 audio; 0 missing references, 0 corrupt files (`logs/asset-validation.json`).

Legend: **CC0** = Creative Commons Zero 1.0 Universal, public-domain dedication, commercial use allowed, attribution not required. **OGA-BY** = OpenGameArt Attribution license.

---

## 1. Quaternius — CC0 1.0

Source pages: https://quaternius.com and the linked itch.io downloads.

| Local pack | Source URL | License file | Files | Attribution |
|---|---|---|---:|---|
| `quaternius/medieval-village-megakit/` | https://quaternius.itch.io/medieval-village-megakit (free Standard download) | `Medieval Village MegaKit[Standard]/License_Standard.txt` | 176 glTF + 176 FBX + textures | Quaternius |
| `quaternius/fantasy-props-megakit/` | https://quaternius.itch.io/fantasy-props-megakit (free Standard download) | `License_Standard.txt` | 94 glTF + 94 FBX + textures | Quaternius |
| `quaternius/modular-character-outfits-fantasy/` | https://quaternius.itch.io/modular-character-outfits-fantasy (free Standard download) | `Modular Character Outfits - Fantasy[Standard]/License_Standard.txt` | 54 glTF + 54 FBX + textures | Quaternius |
| `quaternius/universal-base-characters/` | https://quaternius.itch.io/universal-base-characters (free Standard download) | `Universal Base Characters[Standard]/License_Standard.txt` | 18 glTF + 26 FBX + textures | Quaternius |
| `quaternius/universal-animation-library/` | https://quaternius.itch.io/universal-animation-library (free Standard download) | `Universal Animation Library[Standard]/License.txt` | 2 GLB + 2 FBX, 43 clips each | Quaternius |
| `quaternius/universal-animation-library-2/` | https://quaternius.itch.io/universal-animation-library-2 (free Standard download) | `Universal Animation Library 2[Standard]/License.txt` | 3 GLB + 3 FBX, 43 clips each | Quaternius |

**License text (all six):** “CC0 1.0 Universal (CC0 1.0) Public Domain Dedication — https://creativecommons.org/publicdomain/zero/1.0/”.

**Archive integrity (archives pruned after extraction; hashes retained):**

```
8b6f7e806d222e585478f0e1bdc6b271bbc7bc6f84dd6af8ca703a7c64f0cb1e  fantasy-props-megakit.zip
e60dea67c10f30dccccfbff92a7933f5ea5cfe99be0e2a0fa5118cceabeec5c4  medieval-village-megakit.zip
24af2a21a5180488b12b6e4df613fb98746b987225f9feb088edbdedae0e3bb3  modular-character-outfits-fantasy.zip
4008ea208a604773a2b2177d965f0f5d3195498b5bf838c3f5785d68e95f2a68  universal-animation-library-2.zip
cc73fc4e495b82958207316596317a3f40b9fa38065bde1027937452da537724  universal-animation-library.zip
fdbf1804c90dfc1ea03e992bff7da2dfd1a79318e13270a660180f9308455f40  universal-base-characters.zip
```

The extracted files remain; archives were deleted to save ~569 MB. `ARCHIVE_SHA256.txt` is stored in the same directory.

---

## 2. Kenney — CC0 1.0

- **Original source:** https://kenney.nl/assets (3D category)
- **Mirror used:** https://github.com/shorepine/kenney, commit `3694c6879e487c108f55677be7dd2ca75b07cc3b`
- **Mirror license file:** `/kaggle/working/astra-env/assets/kenney/LICENSE.txt` (CC0 1.0; “You can use this content for personal, educational, and commercial purposes”)
- **Files:** 1,444 GLB across 14 kits + `Textures/colormap.png` per kit + `kits.tsv`
- **Attribution:** Kenney (not required)

Kit slugs: `building`, `castle`, `fantasy-town`, `furniture`, `graveyard`, `mini-characters`, `mini-forest`, `modular-buildings`, `modular-dungeon`, `nature`, `prototype`, `retro-fantasy`, `survival`, `weapon`.

The mirror excludes Kenney's FBX-only skinned character kits; those are not present. Rigged characters come from Quaternius and BoneDry.

---

## 3. Poly Haven — CC0 1.0

Source: https://polyhaven.com. Per-asset authors are recorded in `assets/polyhaven/polyhaven_manifest.json`.

### Models (12)

| Asset ID | Author(s) | Local path |
|---|---|---|
| `wooden_crate_01` | James Ray Cock | `polyhaven/models/wooden_crate_01/` |
| `wooden_barrels_01` | James Ray Cock | `polyhaven/models/wooden_barrels_01/` |
| `treasure_chest` | Rico Cilliers | `polyhaven/models/treasure_chest/` |
| `wooden_lantern_01` | James Ray Cock | `polyhaven/models/wooden_lantern_01/` |
| `large_castle_door` | Tina | `polyhaven/models/large_castle_door/` |
| `modular_fort_01` | Rico Cilliers | `polyhaven/models/modular_fort_01/` |
| `gothic_statue` | Benny Weimer | `polyhaven/models/gothic_statue/` |
| `kite_shield` | Ulan Cabanilla | `polyhaven/models/kite_shield/` |
| `antique_estoc` | James Ray Cock, Ulan Cabanilla | `polyhaven/models/antique_estoc/` |
| `ornate_medieval_mace` | Ulan Cabanilla | `polyhaven/models/ornate_medieval_mace/` |
| `cannon_01` | Yann Kervran, James Ray Cock | `polyhaven/models/cannon_01/` |
| `wooden_table_02` | Serhii Khromov | `polyhaven/models/wooden_table_02/` |

Each model folder contains a `*_1k.gltf`, `.bin`, and diffuse/normal/ARM textures at 1k. Model IDs link to `https://polyhaven.com/a/<id>`.

### Textures (8 PBR sets)

| Asset ID | Author(s) | Local path |
|---|---|---|
| `medieval_blocks_02` | Rob Tuytel | `polyhaven/textures/medieval_blocks_02/` |
| `medieval_wood` | Rob Tuytel | `polyhaven/textures/medieval_wood/` |
| `old_stone_wall_02` | Charlotte Baglioni | `polyhaven/textures/old_stone_wall_02/` |
| `plastered_wall_03` | Rob Tuytel | `polyhaven/textures/plastered_wall_03/` |
| `clay_roof_tiles_02` | Amal Kumar | `polyhaven/textures/clay_roof_tiles_02/` |
| `cobblestone_floor_04` | Rob Tuytel | `polyhaven/textures/cobblestone_floor_04/` |
| `wood_floor_worn` | Dimitrios Savva | `polyhaven/textures/wood_floor_worn/` |
| `thatch_roof_angled` | Rob Tuytel, Dimitrios Savva | `polyhaven/textures/thatch_roof_angled/` |

Each set includes diffuse, OpenGL normal, roughness, AO and packed ARM at 1k.

### HDRIs (3)

| Asset ID | Author | Local file |
|---|---|---|
| `studio_small_03` | Greg Zaal | `polyhaven/hdris/studio_small_03_1k.hdr` |
| `forest_slope` | Andreas Mischok | `polyhaven/hdris/forest_slope_1k.hdr` |
| `kloofendal_48d_partly_cloudy` | Greg Zaal | `polyhaven/hdris/kloofendal_48d_partly_cloudy_1k.hdr` |

All Poly Haven assets are CC0; attribution appreciated but not required. Download script: `scripts/download_polyhaven.py`; it verifies each file against the API-provided MD5 where available.

---

## 4. OpenGameArt — CC0 / dual

Source: https://opengameart.org. Audio only.

| Local path | Source page | Author | License | Files |
|---|---|---|---|---:|
| `opengameart/audio/rpg_sound_pack/` | https://opengameart.org/content/rpg-sound-pack | artisticdude | CC0 | 96 |
| `opengameart/audio/RPGsounds_Kenney/` | https://opengameart.org/content/50-rpg-sound-effects | Kenney | CC0 | 51 |
| `opengameart/audio/sword_attacks/` | https://opengameart.org/content/20-sword-sound-effects-attacks-and-clashes | StarNinjas | CC0 | 10 |
| `opengameart/audio/sword_clashes/` | https://opengameart.org/content/20-sword-sound-effects-attacks-and-clashes | StarNinjas | CC0 | 10 |
| `opengameart/audio/different_steps/` | https://opengameart.org/content/different-steps-on-wood-stone-leaves-gravel-and-mud | TinyWorlds | CC0 | 8 |
| `opengameart/audio/melee_sounds/` | https://opengameart.org/content/3-melee-sounds | remaxim | CC0 | 3 |
| `opengameart/audio/wind1.wav` … `wind4.wav` | https://opengameart.org/content/wind1 | Luke.RUSTLTD | CC0 | 4 |
| `opengameart/audio/creepy_forest.ogg` | https://opengameart.org/content/creepy-forest-f | Augmentality (Brandon Morris) | **CC0 or OGA-BY 3.0 (dual)** | 1 |
| `opengameart/audio/medieval_weapon_impacts.ogg` | https://opengameart.org/content/medieval-sound-effects-weapon-impacts | Ben Jaszczak & Brian Nelson | CC0 | 1 |

`creepy_forest.ogg` is the only dual-licensed item. This environment relies on the CC0 option; if the downstream project wants zero ambiguity, credit the author or replace the file.

---

## 5. Not downloaded / excluded

| Source | Reason | Local status |
|---|---|---|
| Mixamo (Adobe) | Requires authenticated Adobe account | none |
| Freesound | Requires account/API token; unauthenticated files are previews | none |
| Quaternius older Drive packs | Google Drive quota/permission errors | none |
| kenney.nl direct | HTTP 403 to datacenter IP | mirror only |
| Any repository with no license | e.g. Souls-Like-Controller, blacksite, Roots | not copied into assets |

---

## 6. Compliance notes

1. **CC0** assets may be used commercially, modified, and redistributed without attribution. The project nevertheless credits the sources above.
2. **OGA-BY 3.0** (only if the dual-license option is not used for `creepy_forest.ogg`) requires attribution and a license notice. Keep this manifest with the build.
3. **GPL/AGPL** reference repositories are **not** assets and are not linked into the smoke projects. Do not copy their code into a proprietary game without complying with the license.
4. **“All rights reserved”** reference repos (`Roots`, `Souls-Like-Controller`, `blacksite`) are read-only references; no files from them are used.
5. Asset file integrity and reference resolution are validated; visual/art-direction approval is a separate production decision.
