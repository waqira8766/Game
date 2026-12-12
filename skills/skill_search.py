#!/usr/bin/env python3
"""Search Astra's indexed agent skills.
Examples:
  ./skill_search.py godot animation
  ./skill_search.py --engine godot --limit 20
  ./skill_search.py --name inventory --show-path
"""
import argparse, json, re
from pathlib import Path

ROOT = Path(__file__).resolve().parent
INDEX = ROOT / "skills_index.json"

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("terms", nargs="*", help="keywords (all must match)")
    ap.add_argument("--engine", default=None, help="godot|bevy|unity|unreal|general|discipline/art|web/other-engine")
    ap.add_argument("--repo", default=None, help="filter by repository name")
    ap.add_argument("--limit", type=int, default=25)
    ap.add_argument("--show-path", action="store_true", help="print full SKILL.md path")
    args = ap.parse_args()
    data = json.loads(INDEX.read_text())
    terms = [t.lower() for t in args.terms]
    rows = []
    for e in data["entries"]:
        if args.engine and e["engine"] != args.engine:
            continue
        if args.repo and not any(s["repo"] == args.repo for s in e["sources"]):
            continue
        hay = (e["name"] + " " + e["description"] + " " + " ".join(e["keywords"])).lower()
        if all(t in hay for t in terms):
            rows.append(e)
    for e in rows[: args.limit]:
        src = e["sources"][0]
        print(f"{e['name']:<46} {e['engine']:<18} {src['repo']}")
        print(f"  {e['description'][:240]}")
        if args.show_path:
            print(f"  {ROOT / src['path']}")
    print(f"\n{len(rows)} match(es); showing {min(len(rows), args.limit)}. Index: {INDEX}")

if __name__ == "__main__":
    main()
