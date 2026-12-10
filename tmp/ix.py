
import openpyxl
D = r"C:\Users\D\Documents\Collider-PRD 6.xlsx"
wb = openpyxl.load_workbook(D)
ix = wb["Index"]
print("merged:", [str(m) for m in ix.merged_cells.ranges])
for r in [12,13,14,24,25,26,27,28,29,30,31,32]:
    print(r, [ix.cell(row=r,column=c).value for c in range(1,7)])
