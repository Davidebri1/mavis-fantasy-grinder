
import os, re
raw = r"C:\Users\D\mavis-outlier\docs\disk-audit\raw"
doc = r"C:\Users\D\mavis-outlier\docs\disk-audit\mavis-disk-audit-2026-12-10.md"
def rd(p):
    with open(p, encoding="utf-8-sig") as fh:
        return fh.read()
sec1_all = rd(os.path.join(raw, "sec1-antigravity.md"))
sec1 = sec1_all[:sec1_all.find("## 2. Your question 3")]
parts = [sec1]
for name in ["sec2-opencode.md", "sec3-push.md", "sec4-upload.md", "sec45-delete.md", "sec5-head.md"]:
    parts.append(rd(os.path.join(raw, name)))
bd = rd(os.path.join(raw, "mavis-biggroup-breakdown-2026-12-10.md"))
rows, cur, mode = [], None, None
for line in bd.splitlines():
    m = re.match(r"^## (.+?)\s+\|\s+(.+?)\s+\|\s+(\S+)\s+\|\s+([\d\.]+) MB\s+\|\s+([\d,]+) files", line)
    if m:
        cur = {"label": m.group(1), "path": m.group(2), "tot": m.group(4), "files": m.group(5), "folder": "", "file": ""}
        rows.append(cur); mode = None; continue
    if cur is None: continue
    if line.startswith("**Largest immediate subfolders**"): mode = "f"; continue
    if line.startswith("**Largest files**"): mode = "l"; continue
    m2 = re.match(r"^- ([\d\.]+) MB\s+(.+)$", line)
    if m2 and mode == "f" and not cur["folder"]: cur["folder"] = m2.group(2)
    elif m2 and mode == "l" and not cur["file"]: cur["file"] = m2.group(2)
tbl = ["| Group | Total MB | Files | Largest subfolder | Largest file |", "|---|---:|---:|---|---|"]
for r in rows:
    tbl.append("| {label} | {tot} | {files} | {folder} | {file} |".format(**r))
parts.append("\n".join(tbl))
parts.append("### 4.2 The detail, group by group\n")
parts.append(bd)
parts.append(rd(os.path.join(raw, "sec6-verification.md")))
out = "\n".join(parts)
with open(doc, "w", encoding="utf-8", newline="\n") as fh:
    fh.write(out)
print("bytes:", os.path.getsize(doc))
for h in ["## 1. Your question 1", "## 2. Your question 3", "### 2.5 The local copy", "## 3. Why nothing was pushed", "## 4. Your question 2", "## 5. Verification"]:
    print(h, "->", out.count(h))
