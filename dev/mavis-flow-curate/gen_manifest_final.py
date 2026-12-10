"""Generate the final deliverable manifest from measured state.

Two loop properties are kept strictly separate:
  seamlessness    - measured on the PUBLISHED bytes (out/*.mp4):
                    seam_ratio, phase_score, phase shift (dx,dy).
  cyclicMotion    - the user's requirement that the MODEL make the motion
                    rhythmic/cyclic. Status: UNMET / BLOCKED. The band-argmax
                    "cyclic" flag is a noise-sensitive indicator and is never
                    presented as satisfying this requirement.
"""
import json, os, datetime, subprocess

BASE = r"C:\Users\D\mavis-outlier\dev\mavis-flow-curate"
DOCS = os.path.join(BASE, "docs")
os.makedirs(DOCS, exist_ok=True)

def load(p, default=None):
    try:
        return json.load(open(p, encoding="utf-8"))
    except Exception:
        return default if default is not None else {}

cur = json.load(open(os.path.join(BASE, "curated-v2.json"), encoding="utf-8"))
plan = load(os.path.join(BASE, "r2plan-final.json"), [])
planBy = {p["key"]: p for p in plan}
pubMet = load(os.path.join(BASE, "out-metrics.json"), {})      # published bytes
builtMet = load(os.path.join(BASE, "loop-clean2", "metrics.json"), {})
builtVer = load(os.path.join(BASE, "loop-clean2", "verify.json"), {})
modelMet = load(os.path.join(BASE, "gen-upscaled", "metrics.json"), {})
modelRaw = load(os.path.join(BASE, "gen", "metrics.json"), {})
trashRes = load(os.path.join(BASE, "trash-result-all.json"), [])
trashPlan = load(os.path.join(BASE, "trash-plan-v2.json"), [])
trashSummary = load(os.path.join(BASE, "trash-plan-v2-summary.json"), {})
postVerify = load(os.path.join(BASE, "post-trash-verify.json"), {})
r2Snap = load(os.path.join(BASE, "r2-verify.json"), {})

def probe(path):
    p = subprocess.run(["ffprobe","-v","error","-print_format","json","-show_streams","-show_format",path],
                       capture_output=True, text=True)
    try:
        d = json.loads(p.stdout)
    except Exception:
        return {}
    v = next((s for s in d.get("streams",[]) if s.get("codec_type")=="video"), None)
    fmt = d.get("format", {})
    if not v:
        return {"bytes": int(fmt.get("size") or 0)}
    num, den = (v.get("avg_frame_rate") or "0/1").split("/")
    fps = float(num)/float(den) if float(den) else 0.0
    return {"w":int(v["width"]),"h":int(v["height"]),"fps":round(fps,3),
            "dur":round(float(fmt.get("duration") or 0),2),"bytes":int(fmt.get("size") or 0)}

themes = []
for c in cur:
    key = "tier-%d/%s/%s.%s" % (c["tier"], "images" if c["kind"]=="image" else "videos", c["slug"], "jpg" if c["kind"]=="image" else "mp4")
    pp = planBy.get(key, {})
    f = pp.get("file") or c["file"]
    pr = probe(f) if os.path.exists(f) else {}
    row = {
        "slug": c["slug"], "name": c["name"], "nameStyle": c["style"],
        "kind": c["kind"], "tags": c["tags"], "score": c["score"], "tier": c["tier"],
        "tierLabel": c["tierLabel"], "category": c["category"],
        "source": c["source"], "previousName": c.get("prevName"), "previousSlug": c.get("prevSlug"),
        "key": key, "bucket": "collider-themes", "file": f, "bytes": pr.get("bytes", 0),
        "r2Verified": bool(r2Snap.get("byKey", {}).get(key)),
    }
    if c["kind"] == "video":
        row["width"] = pr.get("w",0); row["height"] = pr.get("h",0); row["fps"] = pr.get("fps",0)
        row["duration"] = pr.get("dur",0); row["shortSide"] = min(pr.get("w",0), pr.get("h",0))
        row["meetsWallpaperFloor"] = row["shortSide"] >= 1440
        base = os.path.splitext(os.path.basename(c["file"]))[0] + ".mp4"
        pm = pubMet.get(base, {})                 # measured on the published bytes
        bm = builtMet.get(base, {})
        bk = None
        if isinstance(builtVer, dict):
            bk = builtVer.get(base)
            if bk is None:
                for k, v in builtVer.items():
                    if isinstance(v, dict) and (v.get("name") == base or k == base): bk = v
        row["seamlessness"] = {
            "status": "measured-seamless" if pm.get("seamless") else ("measured-not-seamless" if pm else "not-measured"),
            "measuredOn": "published bytes (out/" + base + ")",
            "seamRatio": pm.get("seam_ratio"),
            "seamRatioInterpretation": "last-frame vs first-frame difference divided by the clip's own visible change rate; < 1 means the loop point is quieter than ordinary motion",
            "phaseScore": pm.get("phase_score"),
            "phaseShiftDx": pm.get("phase_dx"), "phaseShiftDy": pm.get("phase_dy"),
            "phaseInterpretation": "phase correlation of the last frame against the first; score ~1 with zero shift means the clip returns exactly to its own opening frame",
            "motionMean": pm.get("motion_mean"),
        }
        row["cyclicMotionRequirement"] = {
            "status": "unmet-blocked",
            "requirement": "the model must make the motion rhythmic/cyclic; every action inside the runtime must occur in multiple revolutions",
            "why": "the Flow agent / Omni 1.2 Flash outputs were rejected on measurement (720p instead of the source 3840x2160/60fps, in-band spectral share 0.03-0.09 against the 0.10 bar, and two of three measured clips broke seamlessness at seam ratio 1.97 and 1.17 against source 0.38 and 0.07); the account then ran out of Google Flow credits, so no further model iteration was possible without spending the user's money",
            "modelAttempts": [
                {"file": n, "w": m.get("w"), "h": m.get("h"), "fps": m.get("fps"), "dur": m.get("dur"),
                 "seamRatio": m.get("seam_ratio"), "seamless": m.get("seamless"),
                 "spectralRelPower": m.get("spectral_rel_power"), "spectralDominance": m.get("spectral_dominance")}
                for n, m in list(modelRaw.items()) + list(modelMet.items())
            ],
            "bandArgmaxCyclicFlag": {
                "value": pm.get("cyclic"),
                "meaning": "noise-sensitive indicator only - the band argmax locks onto grain peaks, so it is NOT evidence that the motion is cyclic and is not used to claim the requirement is met",
            },
            "localAlternativeBuilt": {
                "method": "uniform 2x speed-up (setpts=0.5*PTS) + 4x bit-exact tile (concat demuxer, -c copy)",
                "builtSeamRatio": bm.get("seam_ratio"),
                "builtTileAutocorr": (bk or {}).get("tileAutocorr"),
                "builtTileDominance": (bk or {}).get("tileDominance"),
                "published": False,
                "whyNotPublished": "it is not model-generated; the tile repeats the source's own seam error 4x per runtime instead of removing it; it doubles the camera pace; it inflates the payload 3-4x (up to 380 MB for one object). Kept on disk and available on request.",
            },
        }
    else:
        row["cleanup"] = "PNG -> JPEG q93 4:4:4, no subsampling; pixels otherwise identical to source (automatic spot repair was rejected on evidence: it masked real highlights and raised chroma noise)"
        row["cleanupNote"] = ("the small bright dot near [630,1020] is a mist highlight inside a smooth " "gradient (grey ramps 108 -> 180 across ~10 px), not a dust speck; filling it would leave a dark " "dot, so it is left in place and documented rather than removed")
    themes.append(row)

manifest = {
  "generatedAt": datetime.datetime.now(datetime.timezone.utc).isoformat(),
  "project": "d2402eb2-b5dd-437f-b906-7fb64674421c",
  "account": "minimaxtester1@gmail.com",
  "bucket": "collider-themes",
  "r2": {
    "accountId": "2699adb1984283a8486bc169c8376a21",
    "publicBase": "https://collider-media.ebridavid.workers.dev",
    "publicBaseNote": "verified by HTTP fetch: images return image/jpeg with the expected byte length, videos return video/mp4 (range requests return 206). The bucket has no public r2.dev dev-subdomain URL; objects are fronted by the collider-media Worker.",
    "objectCount": r2Snap.get("objectCount"),
    "totalBytes": r2Snap.get("totalBytes"),
    "verifiedAt": r2Snap.get("verifiedAt"),
    "keys": sorted(r2Snap.get("byKey", {}).keys()),
  },
  "themes": themes,
  "loopProvenance": {
    "requirement": "videos must loop seamlessly with rhythmic/cyclic motion; every action inside the runtime must occur in multiple revolutions so looping is managed internally and then extended naturally",
    "seamlessness": {
      "status": "met-by-source",
      "how": "measured on the exact published bytes for all 14 videos: seam_ratio 0.07-0.38, phase_score >= 0.9919, phase shift (0,0) - every clip returns to its own opening frame (phase score >= 0.9919, zero phase shift), i.e. each source is already a closed loop",
      "verifiedBy": "loopmetrics2.py run over out/*.mp4 (the published bytes), not over raw/",
    },
    "cyclicMotion": {
      "status": "unmet-blocked",
      "modelRoute": {
        "attempted": True,
        "how": "Google Flow in-project agent, per-clip edit box (model family Omni 1.2 Flash), explicit cyclic + extension instructions per clip",
        "result": "rejected on measurement",
        "why": "the regenerated clips came back 720p/24fps instead of the source 3840x2160/60fps, did not measure cyclic (in-band spectral share 0.03-0.09 against the 0.10 bar), and two of the three measured broke seamlessness (seam ratio 1.97 and 1.17 against the source 0.38 and 0.07)",
        "blocker": "the account then reported \"You're running low on Google Flow credits\", and every later generation failed with the send button replaced by an error badge, so no further model iteration was possible",
      },
      "localAlternative": {
        "description": "each source clip uniformly sped up 2x (setpts=0.5*PTS) and tiled 4x bit-exactly (concat demuxer, -c copy)",
        "published": False,
        "why": "not model-generated; the tile repeats the source's own seam error 4x per runtime instead of removing it; doubles the camera pace; 3-4x the bytes. Built and verified, available on request, deliberately not published.",
      },
      "explicitlyNotClaimed": "no published video is described as model-cyclic, and the noise-sensitive band-argmax 'cyclic' flag is not used as evidence",
    },
  },
  "renaming": {
    "method": "renamed inside Flow via the tile overflow menu -> Rename; the R2 slugs were re-derived from the final names and the 8 pre-rename keys were deleted after the new keys were REST-verified",
    "styleVariety": {"description": 8, "verb": 5, "properNoun": 4},
    "verifiedAgainstFinalScan": {
      "curatedNamesExactlyOnce": postVerify.get("renameVerification", {}).get("curatedNamesExactlyOnce"),
      "curatedNamesPresentOnce": postVerify.get("renameVerification", {}).get("curatedNamesPresentOnce"),
      "curatedNamesTotal": postVerify.get("renameVerification", {}).get("curatedNamesTotal"),
      "previousNamesAbsent": postVerify.get("renameVerification", {}).get("previousNamesAbsent"),
      "previousNameCounts": postVerify.get("renameVerification", {}).get("previousNameCounts", {}),
      "scannedAt": postVerify.get("scannedAt"),
    },
  },
  "flowSideDivergences": [
    {"asset": "Sunbeams Through the Pines", "note": "Flow's copy was trimmed 15.27s -> 15.04s in-project by the Trim automatically control, the only way Flow unlocks the per-clip edit box for a clip longer than 15s; the published R2 asset is the untrimmed source, so Flow and R2 differ by that trim"}
  ],
  "imageCleanup": {
    "decision": "no automatic spot repair shipped; every repair candidate was measured and rejected",
    "reason": "v2 masked 11,246 px in hoh and 31,150 px in menorca that were legitimate moss highlights and sun glitter, and raised chroma noise 0.53 -> 1.34; v5 masked 0.8-1.6% of every frame; v7 removed 12 real specks in milford and filled them with the warm local median, leaving visible tan dots in a blue-grey sky",
    "delivered": "PNG -> JPEG q93, 4:4:4, no subsampling; pixels otherwise identical to the source",
    "finalStrictScan": {
      "method": "isolated-outlier detector on the PNG sources, both polarities: candidate = >=22 grey levels from the median of its 8 neighbours, a local extremum in its 3x3, a connected component of <=8 px, and a flat surrounding neighbourhood (ring MAD <=6)",
      "milford": {"brightCandidates": 75, "darkCandidates": 6, "brightInFlat": 0, "darkInFlat": 0},
      "hoh": {"brightCandidates": 1710, "darkCandidates": 328, "brightInFlat": 3, "darkInFlat": 0},
      "menorca": {"brightCandidates": 4122, "darkCandidates": 3783, "brightInFlat": 2, "darkInFlat": 1},
      "pixelsInFlatNeighbourhood": 6,
      "conclusion": "6 single pixels sit in flat neighbourhoods (3 bright in hoh, 2 bright and 1 dark in menorca); inspected visually they are pixels inside moss and sand texture, i.e. real content rather than blemishes. No isolated compression speck in any of the three images qualifies for removal."
    },
    "videoCleanup": "faststart remux, stream copied, no re-encode; pixels untouched; no blemish removal attempted on the video sources",
  },
  "trash": {
    "proposalFile": "docs/TRASH_PROPOSAL.md",
    "method": "duplicate copies identified by identical Flow tile labels; every copy moved with the tile's own 'Move to trash' action (Flow Trash, recoverable - nothing was permanently deleted)",
    "before": postVerify.get("before", {}),
    "after": postVerify.get("after", {}),
    "tilesRemoved": postVerify.get("tilesRemoved"),
    "duplicateGroupsRemaining": len(postVerify.get("labelsStillDuplicated", [])),
    "labelsStillDuplicated": postVerify.get("labelsStillDuplicated", []),
    "keepersMissing": postVerify.get("keepersMissing", []),
    "allFormerlyDuplicatedLabelsSingleTile": postVerify.get("allGroupsSingleTile"),
    "allKeepersPresent": postVerify.get("allKeepersPresent"),
    "perGroup": postVerify.get("groups", []),
    "note": "removal counts come from the before/after library scans, not from per-action flags",
  },
}
json.dump(manifest, open(os.path.join(DOCS, "mavis-collider-themes-batch1.json"), "w", encoding="utf-8"), indent=1, ensure_ascii=False)
json.dump(manifest["loopProvenance"], open(os.path.join(DOCS, "mavis-flow-loop-metrics.json"), "w", encoding="utf-8"), indent=1, ensure_ascii=False)
print("manifest themes", len(themes))
for t in themes:
    print("  %-34s %-16s %s" % (t["name"], t.get("seamlessness",{}).get("status","image"), t["key"]))
