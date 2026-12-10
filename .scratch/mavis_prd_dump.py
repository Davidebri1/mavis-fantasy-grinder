import openpyxl
p = r"C:\Users\D\Documents\Collider-PRD 5.5.xlsx"
wb = openpyxl.load_workbook(p)
ws = wb["Requirements"]
print("freeze", ws.freeze_panes, "autofilter", ws.auto_filter.ref)
print("merged:", ws.merged_cells.ranges)
print("col widths:", {k: (v.width) for k,v in ws.column_dimensions.items()})
for r in list(range(1,6)) + list(range(90,100)):
    vals = []
    for c in range(1, ws.max_column+1):
        cell = ws.cell(row=r, column=c)
        v = cell.value
        if v is not None:
            vals.append("%s=%r" % (cell.coordinate, (str(v)[:120])))
    print(r, " | ".join(vals))
print("=== styles of row 99 ===")
for c in range(1, ws.max_column+1):
    cell = ws.cell(row=99, column=c)
    f = cell.font
    print(cell.coordinate, "font:", f.name, f.sz, "b=",f.b, "color=", (f.color.rgb if f.color else None),
          "fill=", cell.fill.fgColor.rgb if cell.fill and cell.fill.fgColor else None,
          "align=", cell.alignment.horizontal, cell.alignment.vertical, cell.alignment.wrap_text,
          "numfmt=", cell.number_format)
