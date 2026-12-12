# The Forgotten Oath — cast

## Use

Add an instance of `res://actor.gd` to the scene tree, then call `setup(kind, variant)` once. Supported roles: `hero`, `guard`, `boss`, `civilian`, `brother`, `mentor`. Integer variants select complexion, hair, cloth, height and/or idle phase depending on role. The origin is at the feet; local forward is −Z. Move and turn the outer Node3D in gameplay code.

Call `act(action)` every tick. Identical consecutive states keep their playback position. Available states: `idle`, `walk`, `run`, `crouch`, `sneak`, `jump`, `fall`, `roll`, `vault`, `climb`, `hang`, `dive`, `attack`, `left`, `right`, `parry`, `hit`, `dead`, `talk`, `finisher`. The controller owns timing and recovery. Climb and vault use the same one-metre mantle at different rates. The hero draws the sword for combat; guards and bosses carry it visibly.

## Assets

[Quaternius](https://quaternius.com/) — [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). Adapted from the local Standard packs:

- **Universal Base Characters**: cropped male/female heads and hands, eyes, brows, hairstyles and beard. `male.jpg` and `female.jpg` are reduced skin atlases.
- **Modular Character Outfits – Fantasy**: ranger outfit, hood and peasant outfits. Recoloured and downsampled textures: `night.jpg`, `watch.jpg`, `broadcloth.jpg`, `weave.jpg`.
- **Fantasy Props MegaKit**: `Sword_Bronze`, recoloured and bound to the animated hand.
- **Universal Animation Library 1 & 2**: 19 selected clips, rest-frame rotation corrections, pelvis height adjustment and redundant tracks removed. Two derived loops add overhead reach and diving poses.

`troupe.glb` combines the above with original skinned split coat panels, wrapped sash and scarf, twin streamers, brooch, sentinel armour, crown and shoulder ornaments. The five-joint streamer rig uses a **BoneDry 0.2.0** cyclic hinge bake (`Breeze`, 1.6 s, 20 fps, ±10°), phase-offset down the chain and mixed with pose-specific lift. Its curves are embedded in the animation tracks; no runtime plugin is needed. Godot imports the GLB as a scene with one skeleton and AnimationPlayer. Shared materials and the soft contact shadow are created in `actor.gd`.
