# The Forgotten Oath

**[Play in your browser](https://waqira8766.github.io/Game/)** · Landscape, WebGL 2

Constantinople, May 1453. Leon's brother has sold the addresses of three safe houses. Before the last boat leaves, Leon must decide who gets a place on it.

![The city at sunset](validation/oath/skyline.jpg)

Open [projects/oath/project.godot](projects/oath/project.godot) in Godot 4.8 or follow [the Web build instructions](PAGES.md). All runtime art, music, animation and code are included. The large environment bootstrap is unnecessary for playing or building the game.

[Controls and guide](GAME.md) · [Benchmark](BENCHMARK.md) · [Attribution](projects/oath/ATTRIBUTION.md) · [Pages](PAGES.md)

## Astra environment reference

Start with:

1. `memory.md` — environment status and handover notes
2. `TOOLS.md` — versions, paths, verification commands
3. `VALIDATION.md` — what was actually tested and what is not supported
4. `REPOSITORIES.md` — cloned code, commits, licenses
5. `ASSETS.md` — 1.2 GB CC0 asset library
6. `SKILLS.md` — 584 searchable agent skills
7. `setup.sh` — full reproducible installer

Quick shell:

```bash
source /kaggle/working/astra-env/scripts/env.sh
godot --version                  # 4.8.stable
sculta --version                 # forma 0.4.6
skill-search godot combat
```

Smoke projects:

| Project | Purpose |
|---|---|
| `projects/astra-smoke/` | Godot HTML5 scene: Sculta crate, BoneDry hero walk, Quaternius NPC idle + modular wall, Kenney props, lighting, camera, WASD + interaction. Exported and tested in Chromium/SwiftShader. |
| `projects/ecosystem-import/` | Imports every ecosystem output (Sculta, Hullyeah, BoneDry, RootCause, Poly Haven, Kenney, Jolteon texture) into Godot. |
| `projects/plugin-smoke/` | Loads all five plugins under Godot 4.8. |
| `projects/plugin-web-test/` | HTML5 export of Dialogue Manager + Phantom Camera + State Charts; tested in Chromium. |
| `projects/limbo-web-test/` | HTML5 export with LimboAI's GDExtension WASM; tested in Chromium. |
| `projects/sculta-tests/` | Native Sculta/Hullyeah/BoneDry/Jolteon/RootCause outputs. |

Key limitations (details in `VALIDATION.md`):

- No GPU: Godot Compatibility renderer + Mesa LLVMpipe / Chromium SwiftShader only.
- LimboAI v1.8.1 runtime and web work, but `godot --headless --import` exits 134 after importing. Use an imported project or disable LimboAI during import.
- Mixamo and Freesound require accounts and were not downloaded.
- Compressed meshopt GLBs were generated but not imported into Godot; test them before shipping.
- Native audio has no ALSA device; audio files load but were not audibly verified.
- Software-rendered HTML5 runs at ~1 FPS for the 62 MB smoke build; this is not a GPU performance measurement.

The workspace intentionally keeps third-party checkouts, original asset packs, cache and exports outside Git. See `.gitignore`.

**Git:** `origin` points to `https://github.com/waqira8766/Game.git`. The [Pages workflow](https://github.com/waqira8766/Game/actions/workflows/oath-pages.yml) runs only on manual dispatch.
