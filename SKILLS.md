# Agent Skills Index

**Root:** `/kaggle/working/astra-env/skills/`
**Indexed:** 2026-12-12
**Totals:** **584 unique skills** from **665 `SKILL.md` files** across 4 repositories.
**Machine index:** `skills/skills_index.json` (full descriptions and source paths) and `skills/skills_index.tsv` (fast grep).
**Rebuild:** `python3 skills/build_index.py`

---

## 1. Quick search

```bash
# Search all fields (name, description, keywords)
skill-search godot third person controller
skill-search --engine godot --limit 20
skill-search inventory --show-path
skill-search shader --repo game-dev-skills

# Or directly
python3 /kaggle/working/astra-env/skills/skill_search.py godot animation
```

`skill-search` is a symlink to `skills/skill_search.py`. Results print the skill name, engine tag, source repo, description and optionally the full `SKILL.md` path.

To load a skill manually, read its `SKILL.md` (and only the references it asks for). Example:

```bash
sed -n '1,200p' skills/Game-Dev-Agentic-Skills/skills/godot-3d-lighting/SKILL.md
```

---

## 2. Sources and counts

| Repository | License | SKILL.md files | Unique entries | Focus |
|---|---|---:|---:|---|
| `awesome-gamedev-agent-skills` | Apache-2.0 | 80 | 80 | 79 cross-engine skills + a master router; checked on real engines |
| `Game-Dev-Agentic-Skills` | LGPL-3.0 | 184 | 184 | Godot 4.7+ and Bevy 0.20+; 27 genre blueprints; Analyst/Auditor/Builder personas |
| `game-dev-skills` | NOASSERTION (mixed; see repo) | 392 | 392 | 100 top-level skills + 94 Blender sub-skills + 79 awesome sub-skills + 78 studio sub-skills + 41 Python CLIs |
| `godot-ai-skills` | MIT | 9 | 9 | Godot 4.6 production: director, gameplay, AAA graphics, UI, 3D/audio/image generation, QA/release |
| **Total** | | **665** | **584** | deduplicated by `name + description` |

### Index by engine tag

| Tag | Unique skills |
|---|---:|
| `godot` | 211 |
| `discipline/art` | 176 |
| `bevy` | 84 |
| `general` | 69 |
| `web/other-engine` | 25 |
| `unity` | 12 |
| `unreal` | 7 |

The engine tag is heuristic: a Blender technical-art skill that mentions Godot may be tagged `godot`. Use the description and path, not the tag alone.

---

## 3. Recommended entry points

| Need | Skill | Path |
|---|---|---|
| Route any request | `router` | `awesome-gamedev-agent-skills/router/SKILL.md` |
| End-to-end Godot director | `godot-game-director` | `godot-ai-skills/skills/godot-game-director/` |
| Godot 3D fundamentals | `godot-3d-essentials` | `awesome-gamedev-agent-skills/skills/godot/` |
| TPS controller / camera | `godot-camera-systems`, `phantom-camera` | `Game-Dev-Agentic-Skills/skills/`, `game-dev-skills/skills/` |
| Combat | `godot-combat-system`, `godot-ability-system` | `Game-Dev-Agentic-Skills/skills/` |
| AnimationTree | `godot-animation-tree-mastery` | `Game-Dev-Agentic-Skills/skills/` |
| AAA look | `godot-aaa-graphics-builder`, `godot-3d-lighting`, `godot-shaders-basics` | `godot-ai-skills`, `Game-Dev-Agentic-Skills` |
| UI | `godot-game-ui-designer`, `godot-ui-theming` | `godot-ai-skills`, `Game-Dev-Agentic-Skills` |
| Save/load | `godot-save-load-systems`, `save-systems` | `Game-Dev-Agentic-Skills`, `awesome-gamedev-agent-skills` |
| Dialogue | `godot-dialogue-system`, `dialogue-systems` | `Game-Dev-Agentic-Skills`, `awesome-gamedev-agent-skills` |
| AI / navigation | `godot-ai-navigation`, `godot-navigation-pathfinding` | `Game-Dev-Agentic-Skills` |
| Performance | `godot-performance-optimization`, `godot-debug-profiling` | `Game-Dev-Agentic-Skills` |
| HTML5 / web | `godot-platform-web`, `godot-export-builds`, `godot-export` | `Game-Dev-Agentic-Skills`, `awesome-gamedev-agent-skills` |
| Testing | `godot-gdscript-headless-testing`, `godot-testing-patterns` | `awesome-gamedev-agent-skills`, `Game-Dev-Agentic-Skills` |
| Genre blueprint | `godot-genre-action-rpg`, `godot-genre-stealth`, `godot-genre-shooter`, `godot-genre-platformer`, `godot-genre-open-world` | `Game-Dev-Agentic-Skills/skills/` |
| 3D asset optimization | `glb-forge` | `game-dev-skills/skills/glb-forge/` |

List all Godot entries:

```bash
skill-search --engine godot --limit 500
```

---

## 4. Using skills with this environment

- Skills are **instructions**, not installed runtimes. Read the selected `SKILL.md` before coding.
- The `router` in `awesome-gamedev-agent-skills` is the recommended first read for any new feature.
- `Game-Dev-Agentic-Skills` targets Godot 4.7+; this environment has 4.8 and 4.7.2. Treat API snippets as 4.7-era and verify against 4.8 docs/classes.
- `godot-ai-skills` targets 4.6 and may reference older APIs; verify.
- Some skills invoke external paid services or missing tools:
  - `godot-3d-generator` uses the Tripo API.
  - `godot-image-generator` / image-generation skills need an image provider.
  - Blender sub-skills need Blender, which is intentionally **not installed**.
  - `game-dev-skills` includes Python CLI tools and Node libraries that are not all installed globally; check each skill's README before relying on it.
- Prefer the local engines for asset work: Sculta (modeling), Hullyeah (conditioning), BoneDry (rigging/animation), Jolteon (rendering), RootCause (world).
- For Godot API facts, the skills themselves recommend fetching `https://docs.godotengine.org/en/stable/`; use that for 4.8-specific signatures.

---

## 5. Licensing of skills

| Repo | License | Practical note |
|---|---|---|
| `awesome-gamedev-agent-skills` | Apache-2.0 | Permissive; retain NOTICE/LICENSE |
| `godot-ai-skills` | MIT | Permissive |
| `Game-Dev-Agentic-Skills` | LGPL-3.0 | Copyleft library license; if you redistribute modified skill code, review obligations |
| `game-dev-skills` | NOASSERTION | Mixed/third-party sub-packs; check each sub-skill and `LICENSES.txt` before shipping code |

Skills are reference material and may contain code snippets. Do not assume a snippet's license is the repository license; check the skill's own notices where present.

---

## 6. Index schema

`skills_index.json`:

```json
{
  "generated": "2026-12-12",
  "total_unique": 584,
  "total_files": 665,
  "entries": [
    {
      "name": "godot-3d-lighting",
      "description": "...",
      "engine": "godot",
      "keywords": ["..."],
      "sources": [
        {"repo": "Game-Dev-Agentic-Skills", "path": ".../SKILL.md", "license": "LGPL-3.0"}
      ]
    }
  ]
}
```

`skills_index.tsv` columns: `name`, `engine`, `repos`, `description`, `path` — convenient for `rg`, `fzf`, spreadsheets or a custom router.
