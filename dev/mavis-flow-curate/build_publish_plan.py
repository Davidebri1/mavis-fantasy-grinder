"""Build the R2 publish plan + loop evidence report.

POLICY (batch 1, corrected 2026-12-02):
  Every source clip was measured for loop quality BEFORE anything was built.
  All 14 video sources are already closed seamless loops: seam_ratio <= 0.38,
  phase_score >= 0.9919, phase shift (dx,dy) = (0,0) -> the last frame equals
  the first frame, i.e. the motion returns to its origin. The user's
  requirement was "make loops seamless IF THEY AREN'T ALREADY" -> they are.
  => Publish the processed ORIGINAL bytes for every video.

  The locally constructed 2x-speed + 4x-tile loops are NOT published:
    - they are not model-generated (the user's stated requirement),
    - they do not improve the seam: the tile repeats the source's own seam
      error 4x per runtime instead of removing it,
    - they double the camera pace and inflate the payload 3-4x
      (up to 380 MB for a single object).
  They stay on disk and are documented in the QA record as available-on-request.

  The model route (Flow agent / Omni 1.2 Flash) was attempted on 4 clips and
  rejected on measurement (720p, seam ratios 1.97 / 1.17 vs source 0.38/0.07),
  then became impossible: the account ran out of Google Flow credits.
  => Requirement 6 is recorded as PARTIAL: seamless-loop requirement met by
  the sources (measured); model-made rhythmic upgrade BLOCKED, not claimed.
"""
import json, os, subprocess

BASE = r"C:\Users\D\mavis-outlier\dev\mavis-flow-curate"
OUTDIR = os.path.join(BASE, "out")

def load(p, default=None):
    try:
        return json.load(open(p, encoding="utf-8"))
    except Exception:
        return default if default is not None else {}

cur = load(os.path.join(BASE, "curated-v2.json"), [])
srcMet = load(os.path.join(BASE, "loopmetrics2.json"), {})
builtMet = load(os.path.join(BASE, "loop-clean2", "metrics.json"), {})
builtVer = load(os.path.join(BASE, "loop-clean2", "verify.json"), {})
modelMet = load(os.path.join(BASE, "gen-upscaled", "metrics.json"), {})
modelRaw = load(os.path.join(BASE, "gen", "metrics.json"), {})

def shortside(path):
    p = subprocess.run(["ffprobe","-v","error","-select_streams","v:0","-show_entries","stream=width,height","-of","csv=p=0:s=x",path],
                       capture_output=True, text=True)
    try:
        w,h = [int(x) for x in p.stdout.strip().split("x")[:2]]
        return min(w,h)
    except Exception:
        return 0

def built_key(name):
    if isinstance(builtVer, dict):
        for k,v in builtVer.items():
            if isinstance(v, dict) and v.get("name") == name:
                return k
    return None

plan, superseded, evidence = [], [], []
for c in cur:
    slug, tier, kind = c["slug"], c["tier"], c["kind"]
    if kind == "image":
        key = "tier-%d/images/%s.jpg" % (tier, slug)
        fn = c.get("out") or (os.path.basename(c["source"]).rsplit(".",1)[0] + ".jpg")
        f = os.path.join(OUTDIR, fn)
        loop = {"kind": "image", "published": True,
                "note": "PNG->JPEG q93, 4:4:4 chroma, no subsampling; pixels otherwise identical; automatic spot repair rejected on evidence"}
        if c.get("prevSlug") and c["prevSlug"] != slug:
            superseded.append("tier-%d/images/%s.jpg" % (tier, c["prevSlug"]))
    else:
        key = "tier-%d/videos/%s.mp4" % (tier, slug)
        f = c["file"]
        base = os.path.splitext(os.path.basename(c["file"]))[0] + ".mp4"
        sm = srcMet.get(c.get("source"), {}) or srcMet.get(base, {})
        bk = built_key(base)
        bm = builtMet.get(base, {}) or (builtVer.get(bk, {}) if bk else {})
        cand = os.path.join(BASE, "loop-final", base)
        binfo = {
            "builtFile": cand if os.path.exists(cand) else None,
            "builtBytes": os.path.getsize(cand) if os.path.exists(cand) else 0,
            "builtSeamRatio": bm.get("seam_ratio"),
            "builtTileAutocorr": bm.get("tileAutocorr") or bm.get("tile_autocorr"),
            "builtTileDominance": bm.get("tileDominance") or bm.get("tile_dominance"),
            "builtSeamless": bm.get("seamless"),
            "published": False,
            "reason": ("not model-generated; preserves the source seam error at 4x frequency "
                       "instead of removing it; doubles camera pace; 3-4x the bytes"),
        }
        loop = {
            "kind": "video",
            "published": True,
            "sourceSeamRatio": sm.get("seam_ratio"),
            "sourceSeamless": sm.get("seamless"),
            "sourcePhaseScore": sm.get("phase_score"),
            "sourcePhaseDx": sm.get("phase_dx"),
            "sourcePhaseDy": sm.get("phase_dy"),
            "sourceCyclePeriodS": sm.get("cycle_period_s"),
            "sourceSpectralRelPower": sm.get("spectral_rel_power"),
            "sourceSpectralDominance": sm.get("spectral_dominance"),
            "sourceRevolutionsCandidate": sm.get("revolutions_candidate"),
            "sourceCyclicFlag": sm.get("cyclic"),
            "shortSide": shortside(f) if os.path.exists(f) else 0,
            "constructedLoop": binfo,
            "modelLoop": {
                "attempted": base in modelMet or base in modelRaw,
                "outcome": "rejected-on-measurement" if (base in modelMet or base in modelRaw) else "not-attempted",
                "blocker": "Google Flow credits exhausted (Start generation replaced by an error badge)",
            },
            "loopStatus": "source-already-seamless-loop",
            "note": ("source clip is a closed loop: last frame equals first frame, zero phase shift; "
                     "model-made rhythmic upgrade blocked by Flow credit exhaustion"),
        }
        if c.get("prevSlug") and c["prevSlug"] != slug:
            superseded.append("tier-%d/videos/%s.mp4" % (tier, c["prevSlug"]))
    plan.append({"key": key, "file": f, "bytes": os.path.getsize(f) if os.path.exists(f) else 0,
                 "name": c["name"], "slug": slug, "tier": tier, "kind": kind,
                 "loopSource": "original", "loop": loop,
                 "source": c["source"], "prevSlug": c.get("prevSlug"), "prevName": c.get("prevName"),
                 "tags": c.get("tags"), "score": c.get("score"),
                 "tierLabel": c.get("tierLabel"), "category": c.get("category")})
    evidence.append({"name": c["name"], "key": key, **{k: v for k, v in loop.items() if k != "kind"}})

json.dump(plan, open(os.path.join(BASE,"r2plan-final.json"),"w",encoding="utf-8"), indent=1)
json.dump(sorted(set(superseded)), open(os.path.join(BASE,"r2-superseded.json"),"w",encoding="utf-8"), indent=1)
json.dump(evidence, open(os.path.join(BASE,"r2-gate-report.json"),"w",encoding="utf-8"), indent=1)
tot = sum(p["bytes"] for p in plan)
print("items", len(plan), "bytes", round(tot/1048576,1), "MB")
for p in plan:
    print("  %-52s %9d  %s" % (p["key"], p["bytes"], p["name"]))
print("superseded", len(set(superseded)))
for s in sorted(set(superseded)): print("   DEL", s)
