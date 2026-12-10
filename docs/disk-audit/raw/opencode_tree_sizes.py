
import csv, collections, json, os
p = r"C:\Users\D\mavis-outlier\docs\disk-audit\raw\opencode-files.csv"
root = r"C:\Users\D\.local\share\opencode"
agg = collections.defaultdict(lambda: [0,0]); snap = collections.defaultdict(lambda: [0,0])
with open(p, encoding="utf-8-sig", newline="") as fh:
    rd = csv.DictReader(fh); cols = rd.fieldnames
    sizecol = "Bytes" if "Bytes" in cols else cols[1]
    for row in rd:
        raw = row.get(sizecol) or ""
        try: n = int(float(raw))
        except: n = 0
        full = row["FullName"]; rel = os.path.relpath(full, root); parts = rel.split(os.sep)
        if parts[0] == "worktree":
            key = os.sep.join(parts[:3]) if len(parts) > 2 else rel
            a = agg[key]; a[0] += n; a[1] += 1
        elif parts[0] == "snapshot":
            key = parts[1] if len(parts) > 1 else rel
            a = snap[key]; a[0] += n; a[1] += 1
out = {"columns": cols, "worktree": [], "snapshot": []}
for k, v in sorted(agg.items(), key=lambda kv: -kv[1][0]):
    out["worktree"].append({"path": root + os.sep + k, "mb": round(v[0]/1048576,1), "files": v[1]})
for k, v in sorted(snap.items(), key=lambda kv: -kv[1][0]):
    out["snapshot"].append({"path": root + os.sep + "snapshot" + os.sep + k, "mb": round(v[0]/1048576,1), "files": v[1]})
with open(r"C:\Users\D\mavis-outlier\docs\disk-audit\raw\opencode-tree-sizes.json","w",encoding="utf-8") as fh:
    json.dump(out, fh, indent=1)
for r_ in out["worktree"]: print(round(r_["mb"],1), "MB ", r_["files"], "files ", r_["path"])
print("---snapshot---")
for r_ in out["snapshot"]: print(round(r_["mb"],1), "MB ", r_["files"], "files ", r_["path"])
