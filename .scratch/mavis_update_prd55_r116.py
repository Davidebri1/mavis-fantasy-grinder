import json, os, shutil, zipfile
import openpyxl
from copy import copy as _copy

PRD = r"C:\Users\D\Documents\Collider-PRD 5.5.xlsx"
BAK = r"C:\Users\D\mavis-outlier\.scratch\Collider-PRD 5.5.backup-before-R116.xlsx"
ROWS = json.load(open(r"C:\Users\D\mavis-outlier\.scratch\docbuild\rows.json", encoding="utf-8"))["rows"]
NEW = ROWS[-1]
assert NEW["id"] == "R116"

if not os.path.exists(BAK):
    shutil.copyfile(PRD, BAK)
print("backup:", os.path.getsize(BAK))

before = zipfile.ZipFile(PRD).namelist()
wb = openpyxl.load_workbook(PRD)
ws = wb["Requirements"]
assert ws.max_row == 116, ws.max_row
style_row = ws.max_row
row = ws.max_row + 1
for col in range(1, 9):
    dst = ws.cell(row=row, column=col)
    dst._style = _copy(ws.cell(row=style_row, column=col)._style)
ws.row_dimensions[row].height = ws.row_dimensions[style_row].height
ws.cell(row=row, column=1).value = NEW["id"]
ws.cell(row=row, column=2).value = NEW["domain"]
ws.cell(row=row, column=3).value = NEW["requirement"]
ws.cell(row=row, column=4).value = NEW["verify"]
ws.cell(row=row, column=5).value = NEW["source"]
ws.cell(row=row, column=6).value = NEW["status"]
ws.cell(row=row, column=7).value = NEW["class"]
ws.cell(row=row, column=8).value = NEW["flag"]
newlast = row
ws.auto_filter.ref = "A1:H%d" % newlast
ws.tables["RequirementsTable"].ref = "A1:H%d" % newlast
print("RequirementsTable ref:", ws.tables["RequirementsTable"].ref, "| autofilter:", ws.auto_filter.ref, "| last row:", newlast)

cl = wb["Changelog"]
for rr in range(1, cl.max_row+1):
    c = cl.cell(row=rr, column=5)
    if isinstance(c.value, str) and c.value.strip() == "R99-R115":
        c.value = "R99-R116"
        print("changelog anchor updated at row", rr)
cl.tables["ChangelogTable"].ref = "A1:E%d" % cl.max_row

ga = wb["Requirements Audit & Groupings"]
fixed = 0
for rr in range(1, ga.max_row+1):
    for cc in range(1, ga.max_column+1):
        cell = ga.cell(row=rr, column=cc)
        if isinstance(cell.value, str) and "R115" in cell.value:
            cell.value = cell.value.replace("R115", "R116")
            fixed += 1
print("audit pointer cells updated:", fixed)

wb.save(PRD)
after = zipfile.ZipFile(PRD).namelist()
print("zip entries before/after:", len(before), len(after), "| lost:", [n for n in before if n not in after])

wb2 = openpyxl.load_workbook(PRD)
w2 = wb2["Requirements"]
print("sheets:", len(wb2.sheetnames), "| Requirements rows:", w2.max_row)
print("ids 99-117:", [w2.cell(row=r, column=1).value for r in range(99, w2.max_row+1)])
print("R116 cell C == his exact wording:", w2.cell(row=w2.max_row, column=3).value == NEW["requirement"])
print("all requirement cells match rows.json:", all(w2.cell(row=100+i, column=3).value == r["requirement"] for i, r in enumerate(ROWS)))
print("RequirementsTable ref:", w2.tables["RequirementsTable"].ref, "| ChangelogTable ref:", wb2["Changelog"].tables["ChangelogTable"].ref)
print("changelog anchors:", [wb2["Changelog"].cell(row=r, column=5).value for r in range(2, wb2["Changelog"].max_row+1)][-3:])
print("audit pointers:", [wb2["Requirements Audit & Groupings"].cell(row=r, column=2).value for r in (2,5)])
print("tables intact:", sum(len(s.tables) for s in wb2.worksheets))