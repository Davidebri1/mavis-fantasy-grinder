import json, os, shutil, copy, zipfile
import openpyxl
from copy import copy as _copy

PRD = r"C:\Users\D\Documents\Collider-PRD 5.5.xlsx"
BAK = r"C:\Users\D\mavis-outlier\.scratch\Collider-PRD 5.5.backup-before-R99-R115.xlsx"
ROWS = json.load(open(r"C:\Users\D\mavis-outlier\.scratch\docbuild\rows.json", encoding="utf-8"))["rows"]

if not os.path.exists(BAK):
    shutil.copyfile(PRD, BAK)
print("backup:", os.path.getsize(BAK))

before = zipfile.ZipFile(PRD).namelist()

wb = openpyxl.load_workbook(PRD)
ws = wb["Requirements"]
assert ws.max_row == 99, ws.max_row
last = ws.max_row
style_row = 99

for i, r in enumerate(ROWS):
    row = last + 1 + i
    for col in range(1, 9):
        src = ws.cell(row=style_row, column=col)
        dst = ws.cell(row=row, column=col)
        dst._style = _copy(src._style)
    ws.row_dimensions[row].height = ws.row_dimensions[style_row].height
    ws.cell(row=row, column=1).value = r["id"]
    ws.cell(row=row, column=2).value = r["domain"]
    ws.cell(row=row, column=3).value = r["requirement"]
    ws.cell(row=row, column=4).value = r["verify"]
    ws.cell(row=row, column=5).value = r["source"]
    ws.cell(row=row, column=6).value = r["status"]
    ws.cell(row=row, column=7).value = r["class"]
    ws.cell(row=row, column=8).value = r["flag"]

newlast = last + len(ROWS)
ws.auto_filter.ref = "A1:H%d" % newlast
tbl = ws.tables["RequirementsTable"]
tbl.ref = "A1:H%d" % newlast
print("table ref:", tbl.ref, "autofilter:", ws.auto_filter.ref, "new last row:", newlast)

cl = wb["Changelog"]
clrow = cl.max_row + 1
src = cl.cell(row=cl.max_row, column=1)
for col in range(1, 6):
    s = cl.cell(row=cl.max_row, column=col)
    d = cl.cell(row=clrow, column=col)
    d._style = _copy(s._style)
cl.cell(row=clrow, column=1).value = "Rev 5.5"
cl.cell(row=clrow, column=2).value = "2026-12-10"
cl.cell(row=clrow, column=3).value = "Home, Consensus, Settings"
cl.cell(row=clrow, column=4).value = "Owner message of 2026-12-10 captured verbatim as requirements: the Home and ticker viewers are behind rev, the two voting layout documents (part 1 and 2) define the Home and Consensus views, and the settings popup is a small demure tabbed pane (General, Home, Consensus, Files, Smart Gen) with a frosted-container Models overlay (single select on Home, multi select on Consensus), per-view tab focus, a JARVIS-style hologram projection with edge fade blur, and an untouched background. Requirements text is the owner's own wording, not a paraphrase."
cl.cell(row=clrow, column=5).value = "R99-R115"
cl.tables["ChangelogTable"].ref = "A1:E%d" % clrow
print("changelog row:", clrow)

ga = wb["Requirements Audit & Groupings"]
fixed = 0
for rr in range(1, ga.max_row+1):
    for cc in range(1, ga.max_column+1):
        cell = ga.cell(row=rr, column=cc)
        if isinstance(cell.value, str) and "R01" in cell.value and "R98" in cell.value:
            cell.value = cell.value.replace("R01-R98", "R01-R115").replace("R01\u2013R98", "R01\u2013R115")
            fixed += 1
print("audit pointer cells updated:", fixed)

wb.save(PRD)
print("saved")

after = zipfile.ZipFile(PRD).namelist()
print("zip entries before/after:", len(before), len(after))
print("lost entries:", [n for n in before if n not in after])
print("added entries:", [n for n in after if n not in before][:20])

wb2 = openpyxl.load_workbook(PRD)
print("sheets:", len(wb2.sheetnames))
w2 = wb2["Requirements"]
print("rows:", w2.max_row)
for r_ in range(99, w2.max_row+1):
    print(r_, w2.cell(row=r_, column=1).value, "|", w2.cell(row=r_, column=2).value, "|", str(w2.cell(row=r_, column=3).value)[:60])
print("table refs:", [(n, t.ref) for n, t in w2.tables.items()])
print("changelog last:", [wb2["Changelog"].cell(row=wb2["Changelog"].max_row, column=c).value for c in range(1,6)][:3], wb2["Changelog"].max_row)