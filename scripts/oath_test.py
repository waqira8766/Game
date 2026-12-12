#!/usr/bin/env python3
"""Run Oath logic QA in a disposable copy with its own Godot user directory."""
from pathlib import Path
import hashlib
import os
import re
import shutil
import subprocess
import tempfile

root = Path(__file__).resolve().parents[1]
src = root / "projects/oath"
base = Path("/tmp/opencode/oath-tests")
log = root / "validation/oath/logic.log"
stub = """extends Control
var g
var device = 'keyboard'
var focus = 0
func reset(): pass
func movement(_dt): return Vector2.ZERO
"""


def run(project, out, args, marker=None):
    env = dict(PATH=os.environ["PATH"], HOME=str(project.parent),
               GODOT_SILENCE_ROOT_WARNING="1", LANG="C.UTF-8")
    cmd = ["godot", "--headless", "--path", str(project), *args, "--", "--qa"]
    print("$", *cmd, file=out, flush=True)
    proc = subprocess.run(cmd, cwd=project, env=env, text=True, timeout=180,
                          stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    text = re.sub(r"\x1b\[[\d;]*m", "", proc.stdout)
    print(text, file=out)
    print(text[-2600:] if marker else text[-500:])
    errors = re.findall(r"^.*(?:ERROR:|SCRIPT ERROR|Parse Error|CRASH HANDLER).*$",
                        text, re.M)
    print(f"exit={proc.returncode} error_lines={len(errors)}", file=out, flush=True)
    return not (proc.returncode or errors or (marker and marker not in text))


def main():
    base.mkdir(exist_ok=True)
    log.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=base) as tmp, log.open("w") as out:
        project = Path(tmp) / "oath"
        shutil.copytree(src, project, ignore=shutil.ignore_patterns(
            ".godot", ".git", "build", ".gdignore", "*.credentials*", "*.keystore"))
        shutil.copytree(root / "plugins/Gut/addons/gut", project / "addons/gut")
        ui = project / "interface.gd"
        if not ui.exists():
            ui.write_text(stub)
            print("UI: movement/reset stub", file=out)
        else:
            print("UI: interface.gd", file=out)
        for name in ["game", "story", "traverse", "watch", "interface", "inputs",
                     "sound", "test/run", "test/test_logic"]:
            f = project / (name + ".gd")
            if f.exists():
                print(hashlib.sha256(f.read_bytes()).hexdigest(), name, file=out)
        ok = run(project, out, ["--import", "--quiet"])
        ok &= run(project, out, ["--quit-after", "1200", "-s", "res://test/run.gd"],
                  "OATH_LOGIC_DONE")
        if not ok:
            raise SystemExit(f"QA failed, see {log}")


if __name__ == "__main__":
    main()
