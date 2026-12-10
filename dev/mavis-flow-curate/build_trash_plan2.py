"""Rebuild the Flow trash plan from the hashed-id grid scan.

Schema: {label, h, o, keeper, grp, idx}
  idx = the target's position in the scan order (== grid order), so the runner can
  scroll monotonically instead of hunting.
"""
import json, os, sys
from collections import OrderedDict

BASE = r"C:\Users\D\mavis-outlier\dev\mavis-flow-curate"
SCAN = sys.argv[1] if len(sys.argv) > 1 else "grid-rows2.json"
OUTP = sys.argv[2] if len(sys.argv) > 2 else "trash-plan-v2.json"
grid = json.load(open(os.path.join(BASE, SCAN), encoding="utf-8"))
rows = grid["rows"]
cur = json.load(open(os.path.join(BASE, "curated-v2.json"), encoding="utf-8"))

stale = {}
for c in cur:
    p = c.get("prevName")
    if p and p != c["name"]:
        stale[p] = c["name"]

groups = OrderedDict()
pos = {}
for i, r in enumerate(rows):
    groups.setdefault(r["l"], []).append(r)
    pos[(r["l"], r["h"], r["o"])] = i

plan = []
dup_groups = 0
dup_tiles = 0
for label, tiles in groups.items():
    if len(tiles) < 2:
        continue
    dup_groups += 1
    dup_tiles += len(tiles)
    if label in stale:
        targets = tiles
        keeper = None
        reason = "stale-name copy of curated asset %r" % stale[label]
    else:
        targets = tiles[1:]
        keeper = tiles[0]["h"]
        reason = "duplicate copy of a same-named tile (occurrence 1 kept)"
    for t in targets:
        plan.append({"label": label, "h": t["h"], "o": t["o"], "keeper": keeper,
                     "grp": len(tiles), "idx": pos[(label, t["h"], t["o"])], "reason": reason})

plan.sort(key=lambda p: p["idx"])
summary = {"scannedTiles": grid["n"], "scannedLabels": grid["lab"],
           "duplicateGroups": dup_groups, "duplicateTiles": dup_tiles, "toTrash": len(plan)}
json.dump(plan, open(os.path.join(BASE, OUTP), "w", encoding="utf-8"), indent=1)
json.dump(summary, open(os.path.join(BASE, OUTP.replace(".json", "-summary.json")), "w", encoding="utf-8"), indent=1)
print(json.dumps(summary))
for p in plan[:4]:
    print("  ", p["idx"], p["label"], p["h"], "occ", p["o"], "keeper", p["keeper"])
