# Astra Godot Environment

CPU-only Godot 4 production environment prepared on Kaggle for the upcoming AAA-inspired medieval action game.

**Status:** READY with documented exceptions. **No game has been developed yet.** Docs, scripts, smoke-project source and validation evidence are pushed to [waqira8766/Game](https://github.com/waqira8766/Game).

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

The workspace intentionally keeps third-party repositories and assets outside git. See `.gitignore`.

**Git:** `main` is pushed to `https://github.com/waqira8766/Game.git`. Only docs, scripts, smoke-project source and small validation evidence are tracked (4.6 MB). The 5.3 GB of local tools, cloned repos, plugins, assets, caches and build output remain intentionally excluded by `.gitignore`; they are reproducible from `setup.sh` and the manifests.
