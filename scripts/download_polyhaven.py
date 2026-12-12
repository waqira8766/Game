#!/usr/bin/env python3
"""Download curated Poly Haven CC0 models, PBR textures and HDRIs at 1k."""
import json, hashlib, os, sys, urllib.request
from pathlib import Path

OUT = Path(os.environ.get("ASTRA_ENV", "/kaggle/working/astra-env")) / "assets/polyhaven"
OUT.mkdir(parents=True, exist_ok=True)
UA = {"User-Agent": "AstraEnv/1.0 (Kaggle CPU workspace)"}

MODELS = ["wooden_crate_01","wooden_barrels_01","treasure_chest","wooden_lantern_01",
          "large_castle_door","modular_fort_01","gothic_statue","kite_shield",
          "antique_estoc","ornate_medieval_mace","cannon_01","wooden_table_02"]
TEXTURES = ["medieval_blocks_02","medieval_wood","old_stone_wall_02","plastered_wall_03",
            "clay_roof_tiles_02","cobblestone_floor_04","wood_floor_worn","thatch_roof_angled"]
HDRIS = ["studio_small_03","forest_slope","kloofendal_48d_partly_cloudy"]

def get(url, dest):
    dest.parent.mkdir(parents=True, exist_ok=True)
    if dest.exists() and dest.stat().st_size > 0:
        return
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=180) as r, open(dest, "wb") as f:
        while True:
            chunk = r.read(1 << 20)
            if not chunk: break
            f.write(chunk)
    print("  downloaded", dest.relative_to(OUT), dest.stat().st_size)

def md5(path):
    h = hashlib.md5()
    with open(path, "rb") as f:
        for c in iter(lambda: f.read(1 << 20), b""): h.update(c)
    return h.hexdigest()

manifest = []
def api(path):
    with urllib.request.urlopen(urllib.request.Request("https://api.polyhaven.com/" + path, headers=UA), timeout=60) as r:
        return json.load(r)

print("== models ==")
for mid in MODELS:
    meta = api(f"info/{mid}")
    files = api(f"files/{mid}")
    pkg_wrap = files["gltf"]["1k"]
    pkg = pkg_wrap.get("gltf", pkg_wrap)
    base = OUT / "models" / mid
    gltf_url = pkg["url"]
    get(gltf_url, base / f"{mid}_1k.gltf")
    for rel, info in pkg["include"].items():
        get(info["url"], base / rel)
        if info.get("md5") and md5(base / rel) != info["md5"]:
            print("  MD5 MISMATCH", rel)
    manifest.append({"type":"model","id":mid,"license":"CC0","authors":meta.get("authors"),
                     "source":f"https://polyhaven.com/a/{mid}","files":"models/"+mid,
                     "texture_res":"1k"})

print("== textures ==")
for tid in TEXTURES:
    meta = api(f"info/{tid}")
    files = api(f"files/{tid}")
    base = OUT / "textures" / tid
    got = []
    for slot in ["Diffuse","nor_gl","Rough","AO","arm"]:
        if slot not in files: continue
        wrap = files[slot]["1k"]
        info = wrap.get("jpg") or wrap.get("png") or wrap.get("hdr") or wrap.get("exr")
        if not info: continue
        url = info["url"]
        fn = base / f"{tid}_{slot.lower()}_1k{os.path.splitext(url.split('?')[0])[1]}"
        get(url, fn)
        if info.get("md5") and md5(fn) != info["md5"]:
            print("  MD5 MISMATCH", fn.name)
        got.append(str(fn.relative_to(OUT)))
    manifest.append({"type":"texture","id":tid,"license":"CC0","authors":meta.get("authors"),
                     "source":f"https://polyhaven.com/a/{tid}","files":got,"texture_res":"1k"})

print("== hdris ==")
for hid in HDRIS:
    meta = api(f"info/{hid}")
    files = api(f"files/{hid}")
    info = files["hdri"]["1k"]["hdr"]
    fn = OUT / "hdris" / f"{hid}_1k.hdr"
    get(info["url"], fn)
    if info.get("md5") and md5(fn) != info["md5"]:
        print("  MD5 MISMATCH", hid)
    manifest.append({"type":"hdri","id":hid,"license":"CC0","authors":meta.get("authors"),
                     "source":f"https://polyhaven.com/a/{hid}","files":"hdris/"+fn.name,"texture_res":"1k"})

(OUT / "polyhaven_manifest.json").write_text(json.dumps(manifest, indent=2))
print("done:", len(manifest), "items")
