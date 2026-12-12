#!/usr/bin/env python3
"""Normalize Quaternius glTF texture references, then validate all local assets."""
import json, os, shutil, subprocess, sys
from pathlib import Path
from collections import Counter, defaultdict

ASSETS = Path(os.environ.get("ASTRA_ENV", "/kaggle/working/astra-env")) / "assets"
fixes, missing, errors = [], defaultdict(list), []

# 1) Copy referenced textures beside Quaternius .gltf files when the pack ships them in ../Textures.
for gltf in sorted((ASSETS / "quaternius").rglob("*.gltf")):
    try:
        doc = json.loads(gltf.read_text())
    except Exception as e:
        errors.append(f"JSON_PARSE {gltf}: {e}")
        continue
    for img in doc.get("images", []):
        uri = img.get("uri")
        if not uri or uri.startswith("data:"):
            continue
        target = gltf.parent / uri
        if target.exists():
            continue
        candidates = list((ASSETS / "quaternius").rglob(Path(uri).name))
        candidates = [c for c in candidates if c != target]
        if len(candidates) == 1:
            shutil.copy2(candidates[0], target)
            fixes.append(str(target.relative_to(ASSETS)))
        elif candidates:
            preferred = [c for c in candidates if "Texture" in str(c)]
            if len(preferred) >= 1:
                shutil.copy2(preferred[0], target)
                fixes.append(str(target.relative_to(ASSETS)))
            else:
                missing[str(gltf.relative_to(ASSETS))].append(uri)
        else:
            missing[str(gltf.relative_to(ASSETS))].append(uri)

# 2) Validate glTF/GLB structure and referenced buffers/images.
stats = Counter()
for gltf in sorted(ASSETS.rglob("*.gltf")):
    stats["gltf"] += 1
    try:
        doc = json.loads(gltf.read_text())
    except Exception as e:
        errors.append(f"GLTF_INVALID {gltf}: {e}")
        continue
    for buf in doc.get("buffers", []):
        uri = buf.get("uri")
        if uri and not uri.startswith("data:") and not (gltf.parent / uri).exists():
            missing[str(gltf.relative_to(ASSETS))].append(uri)
    for img in doc.get("images", []):
        uri = img.get("uri")
        if uri and not uri.startswith("data:") and not (gltf.parent / uri).exists():
            missing[str(gltf.relative_to(ASSETS))].append(uri)

for glb in sorted(ASSETS.rglob("*.glb")):
    stats["glb"] += 1
    try:
        b = glb.read_bytes()
        if b[:4] != b"glTF" or int.from_bytes(b[4:8], "little") != 2:
            errors.append(f"GLB_HEADER {glb}")
            continue
        n = int.from_bytes(b[12:16], "little")
        doc = json.loads(b[20:20+n])
        if not doc.get("meshes"):
            errors.append(f"GLB_NO_MESH {glb}")
    except Exception as e:
        errors.append(f"GLB_INVALID {glb}: {e}")

# 3) Validate images and audio.
try:
    from PIL import Image
    for ext in ("*.png", "*.jpg", "*.jpeg", "*.webp"):
        for img in ASSETS.rglob(ext):
            stats["image"] += 1
            try:
                with Image.open(img) as im:
                    im.verify()
            except Exception as e:
                errors.append(f"IMAGE_INVALID {img}: {e}")
except Exception as e:
    errors.append(f"PIL_MISSING: {e}")

for ext in ("*.wav", "*.ogg", "*.mp3", "*.flac"):
    for aud in ASSETS.rglob(ext):
        stats["audio"] += 1
        r = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration",
                            "-of", "csv=p=0", str(aud)], capture_output=True, text=True)
        if r.returncode != 0 or not r.stdout.strip():
            errors.append(f"AUDIO_INVALID {aud}: {r.stderr.strip()[:120]}")

report = {
    "stats": dict(stats),
    "textures_copied": len(fixes),
    "missing_references": {k: v[:10] for k, v in list(missing.items())[:50]},
    "missing_count": sum(len(v) for v in missing.values()),
    "errors": errors[:100],
    "error_count": len(errors),
    "fix_sample": fixes[:10],
}
Path("/kaggle/working/astra-env/logs/asset-validation.json").write_text(json.dumps(report, indent=2))
print(json.dumps(report, indent=2))
