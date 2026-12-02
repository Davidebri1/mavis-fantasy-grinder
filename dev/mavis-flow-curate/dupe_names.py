
import json, os, re, sys
scan = json.load(open(r"C:\Users\D\mavis-outlier\dev\mavis-flow-cdp\scan-up.json", encoding="utf-8"))
up = [i["n"] for i in scan["uploads"]["items"]]

def norm(name):
    base, ext = os.path.splitext(name)
    b = base
    # strip repeated " - Copy" and " - Copy (N)" tails
    b = re.sub(r"(\s-\sCopy)(\s\(\d+\))?$", "", b)
    b = re.sub(r"(\s-\sCopy\s\(\d+\))(\s-\sCopy)+$", "", b)
    b = re.sub(r"(\s-\sCopy)+$", "", b)
    b = re.sub(r"\s\(\d+\)$", "", b)
    b = re.sub(r"\s+-\sCopy\s*\(\d+\)$", "", b)
    b = re.sub(r"\s{2,}", " ", b).strip()
    return b.lower()

groups = {}
for n in up:
    groups.setdefault(norm(n), []).append(n)

dups = {k: v for k, v in groups.items() if len(v) > 1}
# also: exact same base name different ext handled above; near-identical by first token for "- Copy" families
out = {
  "total_uploads": len(up),
  "duplicate_groups": len(dups),
  "files_in_dup_groups": sum(len(v) for v in dups.values()),
  "groups": sorted([sorted(v) for v in dups.values()], key=lambda g: (-len(g), g[0].lower())),
}
json.dump(out, open(os.path.join(r"C:\Users\D\mavis-outlier\dev\mavis-flow-curate","dupe-names.json"),"w",encoding="utf-8"), indent=1)
print("uploads:", out["total_uploads"], "| dup groups:", out["duplicate_groups"], "| files involved:", out["files_in_dup_groups"])
for g in out["groups"][:40]:
    print("  ", " | ".join(g))
print("...")
print("groups of size>=3:", sum(1 for g in out["groups"] if len(g)>=3))
