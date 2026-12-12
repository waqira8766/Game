# Oath — headless logic QA

**Pass:** 11/11 GUT tests, 2,279 assertions, 267.22 simulated play seconds.
Godot 4.8 stable, GUT 9.7.1, Linux headless, real `interface.gd` and `inputs.gd`.
Import and bounded smoke + GUT each exited 0 with zero `SCRIPT ERROR` / `ERROR:` lines.
Source hashes, commands and summary: [logic.log](logic.log).

Run from `/kaggle/working/astra-env`:

```sh
python3 scripts/oath_test.py
```

The runner copies the project and prepared GUT into a new temporary directory
under `/tmp/opencode/oath-tests`, sets a private HOME and uses `-- --qa`.
It supplies a minimal control only when `interface.gd` is missing. `test/.gdignore`
keeps GUT-dependent scripts out of the source project import. The runner imports
the copy, boots the main scene for 60 frames, frees it and runs GUT via its API.
The tests instantiate `main.tscn` and drive commands, physics, motion and dialogue
at 60 Hz with explicit positioning between objectives. This checks game logic;
routes between objectives, physical devices, rendered UI, audio quality and
exports need separate playtests.

| Coverage | Result |
|---|---|
| 24 steps per run, both options at each choice, responsive dialogue, midpoint and epilogue reload | 5 runs passed |
| Three Fares (8), The Return Tide (4), The Long Rope (0), The Lower Landing (5 and 8); all-fragment coda | Passed |
| Jump, roll cooldown, crate vault, climb, rooftop hang → pull up / drop, tower dive, four doors, boundaries, two minutes of simulation and orbit samples | Passed |
| Guard and rescue gates, both boss patterns, normal attack, parry, counter, red dodge, stealth strike, blending, lure cooldown, detection and nearby hiding | Passed |
| Shop funds, unique gear, health, inventory use, pause/map, airborne checkpoint protection, death, retry, cleanup | Passed |

## Findings

1. **Fixed: stale combat on return.** `test_distant_hay_shelter` now asserts the
   patrol resets on return. Alert the first patrol,
   relocate to hay `(-36,0,34)` outside 42 units, hide for 600 ticks, then
   re-enter at `(-12,0,-39)` and hide before the next tick. Expected: suspicion
   has decayed. Observed: the combat timer stayed at 3.9667 s for 10 seconds,
   then alert returned to 1.0 while hidden. `watch.gd:306–313` skips timer
   updates for culled guards in the original build. The new build expires the combat timer and records patrol/0.0 on reactivation.
   The test uses positioning to isolate this behavior; normal escape travel may
   allow the timer to expire before culling.
2. **Fixed: direct headless shutdown.** The final build skips loop playback on the headless display driver. In the initial stub copy, booting with
   `godot --headless --path <copy> --quit-after 60 --verbose -- --qa` reached
   `OATH_READY`, then reported 12 leaked instances / 6 resources still in use
   for `oath.ogg`, `pulse.ogg`, and `wind.ogg` despite exit 0. See
   [logic-direct-exit.log](logic-direct-exit.log). Freeing the scene and allowing
   12 process frames before quitting was clean. Check teardown of `sound.gd`
   loops; no evidence here of leaks accumulating during play.
3. **Resolved during development.** An early interface snapshot had five-argument
   `wrap()` calls that collided with the built-in ([excerpt](logic-interface.log)).
   The later `paragraph()` revision loaded successfully.

## Reference ledger

All loaded successfully; no failures. Paths relative to `skills/godot-ai-skills/skills/godot-qa-release/`.

| Loaded | Path |
|---|---|
| Yes | `SKILL.md` (located with `skill-search godot-qa-release --show-path`) |
| Yes | `references/qa-release-checklists.md` |
| Yes | `references/checklists/playtest-qa.md` |
