
import openpyxl
D = r"C:\Users\D\Documents\Collider-PRD 6.xlsx"
wb = openpyxl.load_workbook(D, data_only=True)
ga = wb["Global Actions"]
for r in [2, 5, 28, 32, 39]:
    print("GA row", r, "->", ga.cell(row=r,column=1).value, "|", str(ga.cell(row=r,column=4).value)[:120])
rq = wb["Requirements"]
for r in [100, 106, 108]:
    print("REQ row", r, "->", rq.cell(row=r,column=1).value, "|", str(rq.cell(row=r,column=2).value), "|", str(rq.cell(row=r,column=3).value)[:100])
dc = wb["Decisions"]
for r in [18, 19, 26]:
    print("DEC row", r, "->", dc.cell(row=r,column=1).value, "|", str(dc.cell(row=r,column=2).value), "|", str(dc.cell(row=r,column=3).value)[:110])
cf = wb["Conflicts and Recommendations"]
print("CF rows:", cf.max_row-1, "| first:", cf.cell(row=2,column=1).value, str(cf.cell(row=2,column=4).value)[:120])
print("sheets:", wb.sheetnames)
