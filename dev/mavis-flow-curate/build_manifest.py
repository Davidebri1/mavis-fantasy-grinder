
"""Build the theme manifest + R2 key plan from a curated asset list.

curated.json rows:
  {"file": "<abs path>", "name": "...", "slug": "...", "tags": [...],
   "score": 9.2, "kind": "image"|"video", "category": "...", "tier": 1..4,
   "source": "<original flow filename>"}
"""
import json, os, subprocess, sys, hashlib, re

def real_ext(path):
    """Extension from the actual bytes on disk - never from the assumed kind."""
    with open(path, "rb") as fh:
        head = fh.read(16)
    if head[:3] == b"\xff\xd8\xff": return ".jpg"
    if head[:8] == b"\x89PNG\r\n\x1a\n": return ".png"
    if head[:4] == b"RIFF" and head[8:12] == b"WEBP": return ".webp"
    if head[:4] == b"ftyp": return ".mp4"
    return os.path.splitext(path)[1].lower() or ".bin"

def slugify(s):
    s = s.lower()
    s = re.sub(r"[^a-z0-9]+", "-", s).strip("-")
    return s or "asset"

def probe(path):
    try:
        p = subprocess.run(["ffprobe","-v","error","-print_format","json","-show_streams","-show_format",path],
                           capture_output=True, text=True, timeout=120)
        d = json.loads(p.stdout)
        v = next((x for x in d.get("streams",[]) if x.get("codec_type")=="video"), None)
        if v is None: return {}
        fmt = d.get("format",{})
        num, den = (v.get("avg_frame_rate") or "0/1").split("/")
        try: fps = round(float(num)/float(den), 3)
        except Exception: fps = 0.0
        return {"width": int(v["width"]), "height": int(v["height"]), "fps": fps,
                "duration": round(float(fmt.get("duration") or 0), 2),
                "bytes": int(fmt.get("size") or 0)}
    except Exception as e:
        return {"error": str(e)}

TIER_DIR = {1:"tier-1", 2:"tier-2", 3:"tier-3", 4:"tier-4"}

def build(curated_path, out_path, bucket="collider-themes", metrics_path=None):
    rows = json.load(open(curated_path, encoding="utf-8"))
    metrics = {}
    if metrics_path and os.path.exists(metrics_path):
        metrics = json.load(open(metrics_path, encoding="utf-8"))
    themes, plan = [], []
    used = set()
    for r in rows:
        kind = r["kind"]
        ext = real_ext(r["file"]) if r.get("ext") is None else r["ext"]
        base = slugify(r.get("slug") or r["name"])
        slug = base
        i = 2
        while slug in used:
            slug = f"{base}-{i}"; i += 1
        used.add(slug)
        key = f"{TIER_DIR[int(r['tier'])]}/{'images' if kind=='image' else 'videos'}/{slug}{ext}"
        info = probe(r["file"])
        lm = metrics.get(os.path.basename(r["file"]), {})
        if kind == "video" and lm:
            info["loopStatus"] = "model-cyclic" if lm.get("cyclic") else "source-seamless-not-cyclic"
            info["seamRatio"] = lm.get("seam_ratio")
            info["seamless"] = lm.get("seamless")
            info["cyclic"] = lm.get("cyclic")
            info["cyclePeriodS"] = lm.get("cycle_period_s")
            info["spectralRelPower"] = lm.get("spectral_rel_power")
        themes.append({
            "slug": slug, "name": r["name"], "kind": kind,
            "tags": r.get("tags", []), "score": r.get("score"),
            "tier": r.get("tier"), "tierLabel": r.get("tierLabel"),
            "category": r.get("category"), "source": r.get("source"),
            "key": key, "bucket": bucket,
            "width": info.get("width"), "height": info.get("height"),
            "fps": info.get("fps"), "duration": info.get("duration"),
            "bytes": info.get("bytes"),
            "shortSide": min(info.get("width") or 0, info.get("height") or 0),
            "meetsWallpaperFloor": min(info.get("width") or 0, info.get("height") or 0) >= 1440,
            "loopStatus": info.get("loopStatus"),
            "seamRatio": info.get("seamRatio"),
            "seamless": info.get("seamless"),
            "cyclic": info.get("cyclic"),
            "cyclePeriodS": info.get("cyclePeriodS"),
            "spectralRelPower": info.get("spectralRelPower"),
        })
        plan.append({"key": key, "file": r["file"], "bytes": info.get("bytes")})
    json.dump({"themes": themes}, open(out_path, "w", encoding="utf-8"), indent=1)
    json.dump(plan, open(out_path.replace(".json", "-r2plan.json"), "w", encoding="utf-8"), indent=1)
    print(f"themes={len(themes)} manifest={out_path}")
    return themes

if __name__ == "__main__":
    build(sys.argv[1], sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else "collider-themes", sys.argv[4] if len(sys.argv) > 4 else None)
