# The Forgotten Oath 1453 — music and sound

“The Last Vigil” (`oath`, 80 s) and its danger layer (`pulse`, 13⅓ s)
are original instrumental synthesis for this game. Doubled plucked courses,
bowed ensemble and frame drums in D, 72 BPM. `quest`, `secret`, `alert`,
`death` and `end` are original motifs using the same instruments.

OpenGameArt recordings used under [CC0](https://creativecommons.org/publicdomain/zero/1.0/),
trimmed, levelled, resampled and encoded as 24 kHz Ogg Vorbis:

* [Luke.RUSTLTD — Wind1](https://opengameart.org/content/wind1):
  wind1.wav → wind (19 s crossfaded loop).
* [TinyWorlds — Different Steps](https://opengameart.org/content/different-steps-on-wood-stone-leaves-gravel-and-mud):
  stone01 → step.
* [Kenney — 50 RPG Sound Effects](https://opengameart.org/content/50-rpg-sound-effects):
  metalLatch → click, dropLeather → land, clothBelt → roll, chop → hit,
  doorOpen_1 → door. Land and hit include a synthesized low impact.
* [artisticdude — RPG Sound Pack](https://opengameart.org/content/rpg-sound-pack):
  cloth-heavy → leap, swing → swing, coin3 → coin.
* [StarNinjas — Attacks and Clashes](https://opengameart.org/content/20-sword-sound-effects-attacks-and-clashes):
  sword_clash.7 → parry.

`sound.gd` loops oath, pulse and wind at runtime. Other filenames are
one-shot cue IDs. All players feed Master with local gain control.
