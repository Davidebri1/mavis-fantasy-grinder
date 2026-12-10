"""Prove the duplicate cleanup and the renaming from the SAME final scan.

Before: 444 tiles / 395 labels / 48 duplicate-label groups (97 duplicate tiles)
After : every formerly duplicated label has exactly one tile (zero for stale-name
        groups whose content was renamed), every keeper hash still present, and
        every curated name present exactly once with every previous name absent.
"""
import json, os
from collections import OrderedDict

BASE = r"C:\Users\D\mavis-outlier\dev\mavis-flow-curate"
post = json.load(open(os.path.join(BASE, "grid-post-trash-verify.json"), encoding="utf-8"))
pre = json.load(open(os.path.join(BASE, "grid-rows2.json"), encoding="utf-8"))
plan = json.load(open(os.path.join(BASE, "trash-plan-v2.json"), encoding="utf-8"))
cur = json.load(open(os.path.join(BASE, "curated-v2.json"), encoding="utf-8"))

def groups_of(grid):
    g = OrderedDict()
    for r in grid["rows"]:
        g.setdefault(r["l"], []).append(r["h"])
    return g

postG = groups_of(post)
preG = groups_of(pre)
postCount = {l: len(h) for l, h in postG.items()}

dupLabels = [{"label": l, "tiles": len(h)} for l, h in postG.items() if len(h) > 1]
planGroups = {}
for p in plan:
    g = planGroups.setdefault(p["label"], {"keeper": p.get("keeper"), "targets": []})
    g["targets"].append(p["h"])

keepersMissing = []
groupsChecked = []
for label, g in planGroups.items():
    now = postG.get(label, [])
    present = set(now)
    if g["keeper"] is None:
        keeperOk = len(now) == 0
        expected = 0
    else:
        keeperOk = g["keeper"] in present
        expected = 1
    if not keeperOk:
        keepersMissing.append({"label": label, "keeper": g["keeper"], "present": len(now)})
    groupsChecked.append({"label": label, "before": len(preG.get(label, [])), "after": len(now),
                           "expectedAfter": expected, "keeperKept": keeperOk, "keeper": g["keeper"]})

preDup = [{"label": l, "tiles": len(h)} for l, h in preG.items() if len(h) > 1]

curatedNames = [c2["name"] for c2 in cur]
prevNames = [c2.get("prevName") for c2 in cur if c2.get("prevName") and c2.get("prevName") != c2["name"]]
nameCounts = {n: postCount.get(n, 0) for n in curatedNames}
prevCounts = {n: postCount.get(n, 0) for n in prevNames}

out = {
  "scannedAt": post.get("scannedAt"),
  "before": {"tiles": pre["n"], "labels": pre["lab"], "duplicateGroups": len(preDup),
             "duplicateTiles": sum(d["tiles"] for d in preDup),
             "note": "baseline scan taken after one earlier validation removal (the original library scan showed 446 tiles)"},
  "after": {"tiles": post["n"], "labels": post["lab"], "duplicateGroups": len(dupLabels),
            "duplicateTiles": sum(d["tiles"] for d in dupLabels)},
  "tilesRemoved": pre["n"] - post["n"],
  "labelsStillDuplicated": dupLabels,
  "keepersMissing": keepersMissing,
  "groupsChecked": len(groupsChecked),
  "allGroupsSingleTile": all(g["after"] == g["expectedAfter"] for g in groupsChecked) and not dupLabels,
  "allKeepersPresent": not keepersMissing,
  "renameVerification": {
    "curatedNamesExactlyOnce": all(v == 1 for v in nameCounts.values()),
    "curatedNameCounts": nameCounts,
    "previousNamesAbsent": all(v == 0 for v in prevCounts.values()),
    "previousNameCounts": prevCounts,
    "curatedNamesPresentOnce": sum(1 for v in nameCounts.values() if v == 1),
    "curatedNamesTotal": len(curatedNames),
  },
  "groups": groupsChecked,
}
out["allCuratedNamesExactlyOnce"] = out["renameVerification"]["curatedNamesExactlyOnce"]
out["allPreviousNamesAbsent"] = out["renameVerification"]["previousNamesAbsent"]
json.dump(out, open(os.path.join(BASE, "post-trash-verify.json"), "w", encoding="utf-8"), indent=1, ensure_ascii=False)
print(json.dumps({k: v for k, v in out.items() if k != "groups"}, indent=1))
