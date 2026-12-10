"""Regenerate rename-verified.json from the POST-TRASH scan.

Only assets whose name actually changed are checked for a surviving old name.
For the rest the original label IS the current label.
"""
import json, os
from collections import Counter
BASE = r"C:\Users\D\mavis-outlier\dev\mavis-flow-curate"
grid = json.load(open(os.path.join(BASE, "grid-post-trash-verify.json"), encoding="utf-8"))
cur = json.load(open(os.path.join(BASE, "curated-v2.json"), encoding="utf-8"))
rows = grid["rows"]
counts = Counter(r["l"] for r in rows)
out = {
  "scannedAt": grid.get("scannedAt"),
  "gridLabelCount": len(counts),
  "physicalTileCount": grid["n"],
  "note": "Regenerated from the post-duplicate-cleanup library scan. Labels are Flow tile names; video tiles drop the file extension, image tiles keep it. originalNameStillPresent is only meaningful for assets whose name actually changed.",
  "renames": [],
}
renamedRows = []
for c in cur:
    prev = c.get("prevName")
    name = c["name"]
    wasRenamed = bool(prev) and prev != name
    row = {
      "source": c["source"],
      "name": name,
      "persistedInLibrary": counts.get(name, 0) == 1,
      "physicalCopiesInLibrary": counts.get(name, 0),
      "wasRenamed": wasRenamed,
    }
    if wasRenamed:
        row["originalTileLabel"] = prev
        row["originalNameStillPresent"] = counts.get(prev, 0) > 0
        row["originalNameCopies"] = counts.get(prev, 0)
        renamedRows.append(row)
    else:
        row["originalTileLabel"] = "n/a - name unchanged"
        row["originalNameStillPresent"] = "n/a - name unchanged"
        row["originalNameCopies"] = "n/a - name unchanged"
    out["renames"].append(row)
out["allPersisted"] = all(r["persistedInLibrary"] for r in out["renames"])
out["renamedAssets"] = len(renamedRows)
out["noOriginalNamesLeft"] = all(not r["originalNameStillPresent"] for r in renamedRows)
out["labelsUniqueInLibrary"] = len(counts) == grid["n"]
out["duplicateLabelGroups"] = sum(1 for _, n in counts.items() if n > 1)
json.dump(out, open(os.path.join(BASE, "rename-verified.json"), "w", encoding="utf-8"), indent=1, ensure_ascii=False)
print(json.dumps({k: v for k, v in out.items() if k != "renames"}, indent=1))
issues = [r for r in out["renames"] if not r["persistedInLibrary"] or (r["wasRenamed"] and r["originalNameStillPresent"])]
print("ISSUE rows:", len(issues))
for r in issues:
    print("  ", r)
