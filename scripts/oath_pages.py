#!/usr/bin/env python3
"""Check, stage or locally preview a Godot 4.8 single-threaded Web export."""

import argparse
import re
import shutil
import tempfile
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit

PROJECT = Path(__file__).resolve().parents[1] / "projects/oath"
REQUIRED = {
    "index.html", "index.js", "index.pck", "index.wasm",
    "index.audio.worklet.js", "index.audio.position.worklet.js",
}
ICONS = {"index.png", "index.icon.png", "index.apple-touch-icon.png"}


def validate(web):
    names = REQUIRED | {name for name in ICONS if (web / name).exists()}
    sizes = {}
    for name in sorted(names):
        path = web / name
        if path.is_symlink() or not path.is_file() or not path.stat().st_size:
            raise ValueError(f"Missing, empty or linked file: {path}")
        sizes[name] = path.stat().st_size
    for name, magic in [("index.pck", b"GDPC"), ("index.wasm", b"\0asm\1\0\0\0")]:
        with (web / name).open("rb") as f:
            if f.read(len(magic)) != magic:
                raise ValueError(f"Invalid {name} header")

    html = (web / "index.html").read_text(encoding="utf-8")
    if "$GODOT_" in html or re.search(r"(?:GODOT_THREADS_ENABLED\s*=|threads\s*:)\s*true", html):
        raise ValueError("Check shell substitutions and disable Web thread support")
    if not re.search(r'"executable"\s*:\s*"index"', html):
        raise ValueError("Expected the Godot index executable in the exported shell")
    for name in ("index.pck", "index.wasm"):
        size = re.search(rf'"{re.escape(name)}"\s*:\s*(\d+)', html)
        if not size or int(size[1]) != sizes[name]:
            raise ValueError(f"Shell size mismatch for {name}; re-export Web")
    refs = re.findall(r"""\b(?:src|href)\s*=\s*["']([^"']+)""", html, re.I)
    paths = {urlsplit(ref).path.removeprefix("./") for ref in refs
             if not ref.startswith(("data:", "#"))}
    if "index.js" not in paths or paths - names:
        raise ValueError(f"Expected relative index.js and bundled assets; check {paths - names}")
    print(f"Validated {len(names)} files, {sum(sizes.values()) / 2**20:.2f} MiB in {web}")
    return names


def stage(project, web, names):
    cache = project / ".godot"
    cache.mkdir(exist_ok=True)
    site = cache / "oath-pages"
    if cache.is_symlink() or site.is_symlink():
        raise ValueError("Refusing to stage through symlinks")
    with tempfile.TemporaryDirectory(dir=cache) as tmp:
        new = Path(tmp) / "site"
        new.mkdir()
        for name in names:
            shutil.copyfile(web / name, new / name)
        if (project / "ATTRIBUTION.md").is_file():
            documents = [project / "ATTRIBUTION.md", *sorted(project.glob("*/CREDITS.md")),
                         *sorted((project / "ui").glob("*.txt"))]
            (new / "licenses.txt").write_text("\n\n".join(
                f"=== {p.relative_to(project)} ===\n{p.read_text(encoding='utf-8')}" for p in documents
            ), encoding="utf-8")
            names.add("licenses.txt")
        if site.exists():
            site.rename(Path(tmp) / "previous")
        new.rename(site)
    print(f"Staged {site}")
    return site


def preview(site, names, port):
    class Preview(SimpleHTTPRequestHandler):
        extensions_map = {".wasm": "application/wasm", ".js": "text/javascript"}

        def send_head(self):
            path = urlsplit(self.path).path
            if path == "/Game/":
                path += "index.html"
            if not path.startswith("/Game/") or path[6:] not in names:
                return self.send_error(404)
            self.path = path[5:]
            return super().send_head()

        def end_headers(self):
            self.send_header("Cache-Control", "no-store")
            super().end_headers()

    with ThreadingHTTPServer(("127.0.0.1", port),
                             lambda *args: Preview(*args, directory=site)) as server:
        print(f"http://127.0.0.1:{server.server_port}/Game/ (Ctrl+C to stop)", flush=True)
        server.serve_forever()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project", type=Path, default=PROJECT)
    parser.add_argument("--stage", action="store_true", help="replace .godot/oath-pages")
    parser.add_argument("--serve", action="store_true", help="preview at /Game/")
    parser.add_argument("--port", type=int, default=8060)
    args = parser.parse_args()
    try:
        web = args.project / "build/web"
        names = validate(web)
        site = stage(args.project, web, names) if args.stage else web
        if args.serve:
            preview(site, names, args.port)
    except (OSError, ValueError) as error:
        parser.exit(1, f"Pages: {error}\n")
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
