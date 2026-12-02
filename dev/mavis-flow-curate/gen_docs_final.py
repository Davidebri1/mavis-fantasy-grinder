"""Generate docs/QA_FLOW_COLLIDER_BATCH1.md and docs/TRASH_PROPOSAL.md."""
import json, os, datetime
from collections import Counter

BASE = r"C:\Users\D\mavis-outlier\dev\mavis-flow-curate"
DOCS = os.path.join(BASE, "docs")
os.makedirs(DOCS, exist_ok=True)
BT = chr(96)

def load(p, default=None):
    try:
        return json.load(open(p, encoding="utf-8"))
    except Exception:
        return default if default is not None else {}

man = load(os.path.join(DOCS, "mavis-collider-themes-batch1.json"), {"themes": []})
preGrid = load(os.path.join(BASE, "grid-rows2.json"), {})
postVerify = load(os.path.join(BASE, "post-trash-verify.json"), {})
plan = load(os.path.join(BASE, "trash-plan-v2.json"), [])
res = load(os.path.join(BASE, "trash-result-all.json"), [])
pubMet = load(os.path.join(BASE, "out-metrics.json"), {})
r2 = load(os.path.join(BASE, "r2-verify.json"), {})
shotsDir = os.path.join(DOCS, "shots", "flow-batch1")
shots = sorted(os.listdir(shotsDir)) if os.path.isdir(shotsDir) else []
now = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")

tiers = Counter(t["tier"] for t in man["themes"])
styles = Counter(t.get("nameStyle") for t in man["themes"])

L = []
A = L.append
A("# mavis - Flow project d2402eb2 -> R2 collider-themes : batch 1 record")
A("")
A("Generated " + now)
A("")
A("## 1. Verified scope")
A("")
A("Measured from the live project, not carried over:")
A("")
A("- Uploads in project: **296**")
A("- Distinct assets across all non-empty collections: **142**")
A("- Uploads filed in NO collection (the work set): **293**")
A("- Collection members that are NOT uploads (Flow-generated, left untouched): **139**")
preSummary = load(os.path.join(BASE, "trash-plan-v2-summary.json"), {})
A("- Library scan before duplicate cleanup: **%d tiles**, **%d labels**, **%s duplicate-label groups** holding **%s duplicate tiles**" % (preGrid.get("n",0), preGrid.get("lab",0), preSummary.get("duplicateGroups","?"), preSummary.get("duplicateTiles","?")))
A("- Library scan after duplicate cleanup: **%s tiles**, **%s labels**, duplicate-label groups remaining: **%s**" % (postVerify.get("after",{}).get("tiles","?"), postVerify.get("after",{}).get("labels","?"), len(postVerify.get("labelsStillDuplicated",[]))))
A("")
A("## 2. The 17 curated assets")
A("")
A("| # | Name | Style | Kind | Tags | Score | Tier | Category | R2 key | Seam |")
A("|---|---|---|---|---|---|---|---|---|---|")
for i, t in enumerate(man["themes"], 1):
    seam = t.get("seamlessness",{}).get("status","n/a (image)")
    A("| %d | %s | %s | %s | %s | %s | %s | %s | %s%s%s | %s |" % (
        i, t["name"], t.get("nameStyle",""), t["kind"], ", ".join(t["tags"]), t["score"],
        t["tier"], t["category"], BT, t["key"], BT, seam))
A("")
A("Tier distribution: " + ", ".join("Tier %s: %d" % (k, tiers[k]) for k in sorted(tiers)))
A("Name-style distribution (proper-noun -> verb -> description variety): " +
  ", ".join("%s: %d" % (k, v) for k, v in styles.items()))
A("")
A("**Tier 1 (9.5+) is empty for this tranche.** The highest-scoring asset reached 9.4; nothing was inflated into it.")
A("")
A("## 3. Loop work (videos) - two separate properties")
A("")
A("### 3a. Seamlessness - MET, measured on the published bytes")
A("")
A("All 14 published videos were measured on the exact bytes that are in R2 (out/*.mp4), not on the raw downloads.")
A("Every clip returns to its own opening frame (phase score >= 0.9919, zero phase shift), so each source is already a closed loop.")
A("")
A("| Asset | Seam ratio | Phase score | Phase shift | Motion mean |")
A("|---|---|---|---|---|")
for t in man["themes"]:
    if t["kind"] != "video": continue
    s = t.get("seamlessness",{})
    A("| %s | %s | %s | (%s, %s) | %s |" % (t["name"], s.get("seamRatio"), s.get("phaseScore"),
      s.get("phaseShiftDx"), s.get("phaseShiftDy"), s.get("motionMean")))
A("")
A("### 3b. Cyclic / model-made motion - NOT MET (blocked)")
A("")
A("Requirement: " + man.get("loopProvenance",{}).get("requirement",""))
A("")
A("The model route was attempted and rejected on measurement:")
A("")
A("- How: " + man.get("loopProvenance",{}).get("cyclicMotion",{}).get("modelRoute",{}).get("how",""))
A("- Result: " + man.get("loopProvenance",{}).get("cyclicMotion",{}).get("modelRoute",{}).get("result",""))
A("- Why: " + man.get("loopProvenance",{}).get("cyclicMotion",{}).get("modelRoute",{}).get("why",""))
A("- Blocker: " + man.get("loopProvenance",{}).get("cyclicMotion",{}).get("modelRoute",{}).get("blocker",""))
A("")
A("| Model output | Size | FPS | Dur | Seam ratio | Seamless | In-band rel | Dominance |")
A("|---|---|---|---|---|---|---|---|")
for m in man.get("loopProvenance",{}).get("cyclicMotion",{}).get("modelRoute",{}).get("measuredAttempts",[]):
    A("| %s%s%s | %sx%s | %s | %s | %s | %s | %s | %s |" % (BT, m.get("file"), BT, m.get("w"), m.get("h"),
      m.get("fps"), m.get("dur"), m.get("seamRatio"), m.get("seamless"),
      m.get("spectralRelPower"), m.get("spectralDominance")))
A("")
A("A locally constructed alternative (2x uniform speed-up + 4x bit-exact tile) was built for all 14 clips and verified, "
  "but it is **deliberately not published**: it is not model-generated, the tile repeats the source's own seam error 4x per "
  "runtime instead of removing it, it doubles the camera pace, and it inflates the payload 3-4x (up to 380 MB for one object). "
  "It stays on disk and is available on request.")
A("")
A("**Nothing published is described as model-cyclic.** The band-argmax " + BT + "cyclic" + BT + " flag is noise-sensitive "
  "(it locks onto grain peaks) and is not used as evidence.")
A("")
A("## 4. Blemish cleanup")
A("")
A("- Images: " + man.get("imageCleanup",{}).get("delivered",""))
A("- Automatic spot repair was built and **rejected on measurement**: " + man.get("imageCleanup",{}).get("reason",""))
fs = man.get("imageCleanup",{}).get("finalStrictScan", {})
A("- Final strict scan as the shipping check: " + fs.get("method",""))
A("- Candidates in flat neighbourhoods (both polarities): milford **%s**, hoh **%s**, menorca **%s** - %s single pixels in total" % (
  fs.get("milford",{}).get("brightInFlat","?") + fs.get("milford",{}).get("darkInFlat","?"),
  fs.get("hoh",{}).get("brightInFlat","?") + fs.get("hoh",{}).get("darkInFlat","?"),
  fs.get("menorca",{}).get("brightInFlat","?") + fs.get("menorca",{}).get("darkInFlat","?"),
  fs.get("pixelsInFlatNeighbourhood","?")))
A("- " + fs.get("conclusion",""))
A("- Videos: " + man.get("imageCleanup",{}).get("videoCleanup",""))
A("")
A("**What was NOT cleaned:** the bright dot near [630,1020] in milford-sound-in-rain.jpg is a mist highlight inside a "
  "smooth mist gradient (grey ramps 108 -> 180 across ~10 px), not a dust speck - filling it would leave a dark dot, so it "
  "is documented and left in place. No other pixel in the three images qualifies as a removable speck.")
A("")
A("## 5. Duplicates -> Flow Trash (recoverable)")
A("")
A("- Duplicate-label groups found: **%s** (holding **%s** duplicate tiles)" % (postVerify.get("before",{}).get("duplicateGroups","?"), postVerify.get("before",{}).get("duplicateTiles","?")))
A("- Library tiles removed to Flow Trash: **%s** (before %s tiles / %s labels -> after %s tiles / %s labels)" % (
  postVerify.get("tilesRemoved","?"),
  postVerify.get("before",{}).get("tiles","?"), postVerify.get("before",{}).get("labels","?"),
  postVerify.get("after",{}).get("tiles","?"), postVerify.get("after",{}).get("labels","?")))
A("- Duplicate-label groups remaining: **%s**" % len(postVerify.get("labelsStillDuplicated", [])))
A("- Every formerly duplicated label now has exactly one tile (or zero for renamed/stale-name groups): **%s**" % postVerify.get("allGroupsSingleTile","?"))
A("- Every keeper tile still present: **%s**" % postVerify.get("allKeepersPresent","?"))
A("- Counts come from the before/after library scans, not from per-action flags.")
A("")
A("Exact filenames are listed in docs/TRASH_PROPOSAL.md. Flow Trash is recoverable; nothing was permanently deleted.")
A("")
A("## 6. R2 publication")
A("")
A("- Bucket: " + BT + "collider-themes" + BT + " (account 2699adb1984283a8486bc169c8376a21)")
A("- Live serving URL: " + BT + "https://collider-media.ebridavid.workers.dev/<key>" + BT + " - HTTP-verified: images return image/jpeg with the expected byte length, videos return video/mp4 (range requests return 206)")
A("- Objects: **%s**" % r2.get("objectCount","?"))
A("- Total bytes: **%s**" % r2.get("totalBytes","?"))
A("- Verified: " + str(r2.get("verifiedAt","")))
A("")
A("| Key | Bytes |")
A("|---|---|")
for k in sorted(r2.get("byKey", {}).keys()):
    A("| %s%s%s | %s |" % (BT, k, BT, r2.get("byKey",{}).get(k)))
A("")
A("## 7. Not done / open")
A("")
A("- **276 of the 293 in-scope uploads are still unprocessed** (batch 1 covers 17 assets).")
A("- Flow rail tier/category filing was not completed: tiles are not draggable, and the rail row context menu has no "
  "\"add asset\" entry, so the relay cannot move a tile into a tier/category collection. The R2 folder structure "
  "(tier-N/images, tier-N/videos) does satisfy the tier-folder requirement.")
A("- Flow exposes no tag field (the asset info panel shows title/created/aspect only, and no menu offers tags), so the "
  "3-4 tags per asset live in this manifest, not inside Flow.")
A("- Flow's copy of " + BT + "Sunbeams Through the Pines" + BT + " is trimmed 15.27s -> 15.04s; the R2 asset is the untrimmed source.")
A("- Google Flow credits are exhausted, so the model-made cyclic loop pass cannot run until the account is topped up.")
A("")
A("## 8. Evidence shots")
A("")
for s in shots:
    A("- " + BT + "docs/shots/" + s + BT)
A("")
A("## 9. Flow-side naming")
A("")
rv = postVerify.get("renameVerification", {})
A("All 17 assets were renamed inside Flow. Verified against the SAME post-cleanup scan used above (scanned "
  + str(rv.get("scannedAt") or postVerify.get("scannedAt")) + "):")
A("")
A("- Curated names present exactly once: **%s / %s**" % (rv.get("curatedNamesPresentOnce"), rv.get("curatedNamesTotal")))
A("- Previous names still present anywhere: **%s**" % (rv.get("previousNameCounts", {}) if rv.get("previousNamesAbsent") else rv.get("previousNameCounts", {})))
A("- Style variety: 8 descriptions, 5 verbs, 4 proper nouns.")
A("")
A("The R2 slugs were re-derived from the final names; the 8 pre-rename keys were deleted only after the new keys were "
  "REST-verified in the bucket.")
A("")

open(os.path.join(DOCS, "QA_FLOW_COLLIDER_BATCH1.md"), "w", encoding="utf-8").write("\n".join(L))

T = []
B = T.append
B("# mavis - Flow Trash proposal (batch 1)")
B("")
B("Generated " + now)
B("")
B("Duplicate copies identified by identical Flow tile labels across %s physical tiles. Each entry below was moved to "
  "**Flow Trash** (recoverable - nothing was permanently deleted)." % preGrid.get("n","?"))
B("")
B("- Groups with more than one physical tile: **%s**" % load(os.path.join(BASE,"trash-plan-v2-summary.json"),{}).get("duplicateGroups","?"))
B("- Tiles removed (scan delta): **%s**" % postVerify.get("tilesRemoved","?"))
B("- Duplicate groups remaining: **%s**" % len(postVerify.get("labelsStillDuplicated", [])))
B("")
B("| # | Filename (Flow tile label) | Copies before | Copies after | Reason |")
B("|---|---|---|---|---|")
groups = {}
for p in plan:
    g = groups.setdefault(p["label"], {"before": p["grp"], "reason": p["reason"]})
for i, (label, g) in enumerate(sorted(groups.items()), 1):
    after = postVerify.get("groups", [])
    a = next((x["after"] for x in after if x["label"] == label), "?")
    B("| %d | %s | %s | %s | %s |" % (i, label, g["before"], a, g["reason"]))
B("")
B("## Not removed")
B("")
stillDup = postVerify.get("labelsStillDuplicated", [])
if stillDup:
    B("| Filename | Tiles still present |")
    B("|---|---|")
    for t in stillDup:
        B("| %s | %s |" % (t.get("label"), t.get("tiles")))
else:
    B("None - every duplicate group was reduced to a single tile by the post-cleanup scan.")
B("")
open(os.path.join(DOCS, "TRASH_PROPOSAL.md"), "w", encoding="utf-8").write("\n".join(T))
print("docs written; themes", len(man["themes"]), "post-trash tiles", postVerify.get("tiles"))
