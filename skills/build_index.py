#!/usr/bin/env python3
"""Build a deduplicated, searchable index of all agent skills in the workspace."""
import json, os, re, hashlib
from pathlib import Path

ROOT = Path(os.environ.get("ASTRA_ENV", "/kaggle/working/astra-env")) / "skills"
REPOS = {
    "awesome-gamedev-agent-skills": {"license": "Apache-2.0", "focus": "79 cross-engine game-dev skills + router"},
    "godot-ai-skills": {"license": "MIT", "focus": "Godot 4.6 game production skills"},
    "game-dev-skills": {"license": "NOASSERTION (see repo LICENSE/AGENTS.md)", "focus": "100 top-level skills + Blender/awesome/studio sub-skills + Python CLIs"},
    "Game-Dev-Agentic-Skills": {"license": "LGPL-3.0", "focus": "Godot 4.7+ and Bevy 0.20+ skills, 27 genre blueprints"},
}

def parse_frontmatter(text):
    if not text.startswith("---"):
        return {}
    end = text.find("\n---", 3)
    if end == -1:
        return {}
    fm = text[3:end]
    try:
        import yaml
        data = yaml.safe_load(fm)
        if isinstance(data, dict):
            return {str(k): (" ".join(str(v).split()) if not isinstance(v, (dict, list)) else v)
                    for k, v in data.items()}
    except Exception:
        pass
    out = {}
    for line in fm.splitlines():
        m = re.match(r"^([A-Za-z0-9_-]+):\s*(.*)$", line)
        if m:
            k, v = m.group(1), m.group(2).strip()
            if len(v) >= 2 and v[0] == v[-1] and v[0] in "\"'":
                v = v[1:-1]
            out[k] = v
    return out

def classify(name, path, desc):
    s = f"{name} {path} {desc}".lower()
    if "godot" in s: return "godot"
    if "bevy" in s: return "bevy"
    if "unity" in s: return "unity"
    if "unreal" in s: return "unreal"
    if any(x in s for x in ["three.js", "threejs", "phaser", "pixijs", "pixi", "defold", "love2d", "ebitengine", "roblox", "pygame", "web"]): return "web/other-engine"
    if any(x in s for x in ["blender", "shader", "pixel art", "audio", "ui", "3d", "animation", "level", "lighting", "vfx"]): return "discipline/art"
    return "general"

entries = {}
for repo, meta in REPOS.items():
    base = ROOT / repo
    for p in sorted(base.rglob("SKILL.md")):
        try:
            text = p.read_text(errors="ignore")
        except Exception:
            continue
        fm = parse_frontmatter(text)
        name = fm.get("name") or p.parent.name
        desc = fm.get("description") or ""
        # strip quoted keyword suffixes for compact display but keep searchable
        key = hashlib.sha1((name + "|" + desc).encode()).hexdigest()[:16]
        rel = str(p.relative_to(ROOT))
        e = entries.setdefault(key, {
            "name": name,
            "description": desc,
            "engine": classify(name, rel, desc),
            "sources": [],
            "keywords": sorted(set(re.findall(r"[a-z][a-z0-9_-]{2,}", (name + " " + desc).lower())))[:40],
        })
        e["sources"].append({"repo": repo, "path": rel, "license": meta["license"]})

out = sorted(entries.values(), key=lambda e: (e["engine"], e["name"]))
(ROOT / "skills_index.json").write_text(json.dumps({
    "generated": "2026-12-12",
    "repos": REPOS,
    "total_unique": len(out),
    "total_files": sum(len(e["sources"]) for e in out),
    "entries": out,
}, indent=2))

# Compact TSV for fast grep: name, engine, repos, description, primary path
with open(ROOT / "skills_index.tsv", "w") as f:
    f.write("name\tengine\trepos\tdescription\tpath\n")
    for e in out:
        repos = ",".join(sorted({s["repo"] for s in e["sources"]}))
        desc = re.sub(r"\s+", " ", e["description"]).replace("\t", " ")
        f.write(f"{e['name']}\t{e['engine']}\t{repos}\t{desc}\t{e['sources'][0]['path']}\n")

from collections import Counter
print("unique:", len(out), "files:", sum(len(e["sources"]) for e in out))
print(Counter(e["engine"] for e in out))
print("repos:", Counter(s["repo"] for e in out for s in e["sources"]))
