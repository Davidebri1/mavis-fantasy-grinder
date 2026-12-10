"""Merge every trash-run result file into one record (dedup by label+hash)."""
import json, os, glob
BASE = r"C:\Users\D\mavis-outlier\dev\mavis-flow-curate"
rows = []
seen = set()
for f in sorted(glob.glob(os.path.join(BASE, "trash-result-*.json"))):
    if f.endswith("trash-result-all.json"): continue
    try: data = json.load(open(f, encoding="utf-8"))
    except Exception: continue
    if not isinstance(data, list): continue
    for r in data:
        key = (r.get("label"), r.get("hash"))
        if key in seen: continue
        seen.add(key)
        r["sourceFile"] = os.path.basename(f)
        rows.append(r)
rows.sort(key=lambda r: (r.get("label") or "", r.get("occ") or 0))
json.dump(rows, open(os.path.join(BASE, "trash-result-all.json"), "w", encoding="utf-8"), indent=1, ensure_ascii=False)
ok = sum(1 for r in rows if r.get("ok"))
print("merged", len(rows), "ok", ok, "failed", len(rows) - ok)
for r in rows:
    if not r.get("ok"):
        print("  FAIL", r.get("label"), "|", str(r.get("err"))[:90])
