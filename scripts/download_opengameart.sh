#!/usr/bin/env bash
# OpenGameArt CC0 audio packs used by the smoke project and the asset library.
set -euo pipefail
ROOT="${ASTRA_ENV:-/kaggle/working/astra-env}"
CACHE="$ROOT/cache/assets/opengameart"
OUT="$ROOT/assets/opengameart/audio"
mkdir -p "$CACHE" "$OUT"
cd "$CACHE"

get() { curl -fsSL -A "Mozilla/5.0 (X11; Linux x86_64)" -o "$1" "$2"; }
get rpg_sound_pack.zip https://opengameart.org/sites/default/files/rpg_sound_pack.zip
get RPGsounds_Kenney.zip https://opengameart.org/sites/default/files/RPGsounds_Kenney.zip
get melee_sounds.zip "https://opengameart.org/sites/default/files/melee%20sounds.zip"
get different_steps.zip "https://opengameart.org/sites/default/files/%5Bkdd%5DDifferentSteps_0.zip"
get sword_attacks.zip https://opengameart.org/sites/default/files/sword_-_starninjas_1.zip
get sword_clashes.zip https://opengameart.org/sites/default/files/sword_clash_-_starninjas_0.zip
get creepy_forest.ogg https://opengameart.org/sites/default/files/forest.ogg
get medieval_weapon_impacts.ogg https://opengameart.org/sites/default/files/medieval-weapons-impacts.ogg
for i in 1 2 3 4; do get "wind$i.wav" "https://opengameart.org/sites/default/files/wind$i.wav"; done

for pair in "rpg_sound_pack.zip rpg_sound_pack" "RPGsounds_Kenney.zip RPGsounds_Kenney" \
            "melee_sounds.zip melee_sounds" "different_steps.zip different_steps" \
            "sword_attacks.zip sword_attacks" "sword_clashes.zip sword_clashes"; do
  set -- $pair
  mkdir -p "$OUT/$2"
  unzip -q -o "$1" -d "$OUT/$2"
done
cp wind*.wav creepy_forest.ogg medieval_weapon_impacts.ogg "$OUT/"
find "$OUT" -type d -name "__MACOSX" -prune -exec rm -rf {} +
echo "OpenGameArt audio installed at $OUT"
