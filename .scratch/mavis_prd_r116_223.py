import json, zipfile, openpyxl
from copy import copy as _copy
PRD = r"C:\Users\D\Documents\Collider-PRD 5.5.xlsx"
ROWS = json.load(open(r"C:\Users\D\mavis-outlier\.scratch\docbuild\rows.json", encoding="utf-8"))["rows"]
NEW = [r for r in ROWS if r["id"] == "R116"][0]
print("R116 length:", len(NEW["requirement"]))
wb = openpyxl.load_workbook(PRD)
ws = wb["Requirements"]
row = None
for r in range(100, ws.max_row+1):
    if ws.cell(row=r, column=1).value == "R116":
        row = r
assert row, "R116 row not found"
print("R116 is at row", row, "| before len:", len(str(ws.cell(row=row, column=3).value)))
ws.cell(row=row, column=3).value = NEW["requirement"]
wb.save(PRD)
wb2 = openpyxl.load_workbook(PRD)
w2 = wb2["Requirements"]
print("after len:", len(str(w2.cell(row=row, column=3).value)), "| exact match to rows.json:", w2.cell(row=row, column=3).value == NEW["requirement"])
print("rows:", w2.max_row, "| table ref:", w2.tables["RequirementsTable"].ref, "| changelog anchor:", wb2["Changelog"].cell(row=14, column=5).value)
z = zipfile.ZipFile(PRD); print("zip ok:", z.testzip() is None, "| entries:", len(z.namelist()))