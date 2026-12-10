import openpyxl
from openpyxl.utils import get_column_letter
p = r"C:\Users\D\Documents\Collider-PRD 5.5.xlsx"
wb = openpyxl.load_workbook(p)
for ws in wb.worksheets:
    t = getattr(ws, "tables", None)
    if t:
        for name, ref in t.items():
            tb = t[name]
            print("SHEET", repr(ws.title), "TABLE", name, "ref", tb.ref, "cols", [c.name for c in tb.tableColumns])
print("=== A col fills rows 80-99 ===")
ws = wb["Requirements"]
for r in range(80, 100):
    c = ws.cell(row=r, column=1)
    fill = c.fill.fgColor.rgb if c.fill and c.fill.fgColor else None
    ft = c.fill.patternType if c.fill else None
    print(r, c.value, "fill=", fill, ft, "bold=", c.font.b)
print("=== row dims 95-99 ===")
for r in range(95,100):
    print(r, ws.row_dimensions[r].height)
