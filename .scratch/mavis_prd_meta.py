import openpyxl, zipfile
p = r"C:\Users\D\Documents\Collider-PRD 5.5.xlsx"
z = zipfile.ZipFile(p)
names = z.namelist()
print("ZIP entries:", len(names))
for n in names:
    if any(k in n for k in ("chart","drawing","media","pivot","table","comment","vml")):
        print("  SPECIAL:", n)
wb = openpyxl.load_workbook(p)
ws = wb["Changelog"]
print("=== Changelog ===")
for r in range(1, ws.max_row+1):
    vals = [ws.cell(row=r, column=c).value for c in range(1, ws.max_column+1)]
    if any(v is not None for v in vals):
        print(r, vals)
ws2 = wb["Requirements Audit & Groupings"]
print("=== Audit head ===")
for r in range(1, 6):
    print(r, [ws2.cell(row=r, column=c).value for c in range(1, ws2.max_column+1)])
