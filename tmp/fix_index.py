
import openpyxl, copy
D = r"C:\Users\D\Documents\Collider-PRD 6.xlsx"
wb = openpyxl.load_workbook(D)
ix = wb["Index"]
tmpl_name = ix.cell(row=13, column=2)
tmpl_desc = ix.cell(row=13, column=3)
tmpl_cnt  = ix.cell(row=13, column=4)

fix = [
 (26, "Global Actions", "Every global action item the owner has raised, with the source that proves it, its status in the shipping base, and the branch the work lives on.", "=COUNTA('Global Actions'!A:A)-1"),
 (27, "Rev 6 Changes", "What changed between rev 5.5 and rev 6, why, the source of the change, and where the work already is.", "=COUNTA('Rev 6 Changes'!A:A)-1"),
 (28, "Conflicts and Recommendations", "Where rev 5.5 conflicts with a shippable product, what it costs the user, and the recommendation.", "=COUNTA('Conflicts and Recommendations'!A:A)-1"),
]
for r, name, desc, cnt in fix:
    ix.cell(row=r, column=1).value = None
    for col, val, t in ((2, name, tmpl_name), (3, desc, tmpl_desc), (4, cnt, tmpl_cnt)):
        c = ix.cell(row=r, column=col, value=val)
        c.alignment = copy.copy(t.alignment)
        c.border = copy.copy(t.border)
        c.font = copy.copy(t.font)
        c.fill = copy.copy(t.fill)
        c.number_format = t.number_format
# the Requirements row count was a stale hard number in 5.5; make it the same live formula the
# metric block already uses, so the Index cannot drift from the sheet.
ix.cell(row=13, column=4).value = "=COUNTA(Requirements!A2:A1007)"
wb.save(D)
print("index fixed")
