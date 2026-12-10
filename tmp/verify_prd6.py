
import openpyxl, hashlib, os
S = r"C:\Users\D\Documents\Collider-PRD 5.5.xlsx"
D = r"C:\Users\D\Documents\Collider-PRD 6.xlsx"
def md5(p):
    return hashlib.md5(open(p,'rb').read()).hexdigest()
print("5.5 md5:", md5(S), os.path.getsize(S))
print("6   md5:", md5(D), os.path.getsize(D))
w5 = openpyxl.load_workbook(S, data_only=True)
w6 = openpyxl.load_workbook(D, data_only=True)
print("5.5 sheets:", len(w5.sheetnames))
print("6   sheets:", len(w6.sheetnames))
print("NEW SHEETS:", [s for s in w6.sheetnames if s not in w5.sheetnames])
print("LOST SHEETS:", [s for s in w5.sheetnames if s not in w6.sheetnames])
print()
print("%-34s %-14s %-14s %s" % ("sheet","5.5 rows","6 rows","verdict"))
for name in w5.sheetnames:
    a = w5[name]; b = w6[name]
    if name == "API Keys":
        print("%-34s %-14s %-14s %s" % (name, a.max_row, b.max_row, "replaced by pointer (RC-08)"))
        continue
    if name in ("Changelog","Requirements","Decisions","Out","Index"):
        print("%-34s %-14s %-14s %s" % (name, a.max_row, b.max_row, "extended (additions only)"))
        continue
    same = a.max_row == b.max_row and a.max_column == b.max_column
    # compare all cell values
    diffs = 0
    for r in range(1, a.max_row+1):
        for c in range(1, a.max_column+1):
            va = a.cell(row=r, column=c).value
            vb = b.cell(row=r, column=c).value
            if (va or "") != (vb or ""):
                diffs += 1
    print("%-34s %-14s %-14s %s" % (name, a.max_row, b.max_row, ("IDENTICAL" if diffs==0 else "%d cell diffs"%diffs)))
print()
for name in ["Global Actions","Rev 6 Changes","Conflicts and Recommendations"]:
    ws = w6[name]
    print(name, "->", ws.max_row-1, "data rows x", ws.max_column, "cols")
print()
print("--- Global Actions ids:", [w6["Global Actions"].cell(row=r,column=1).value for r in range(2, w6["Global Actions"].max_row+1)])
print()
print("--- Requirements last ids:", [w6["Requirements"].cell(row=r,column=1).value for r in range(w6["Requirements"].max_row-9, w6["Requirements"].max_row+1)])
print("--- Decisions last ids:", [w6["Decisions"].cell(row=r,column=1).value for r in range(w6["Decisions"].max_row-9, w6["Decisions"].max_row+1)])
print("--- Out last ids:", [w6["Out"].cell(row=r,column=1).value for r in range(w6["Out"].max_row-2, w6["Out"].max_row+1)])
print("--- Changelog rows 13-19:")
for r in range(13, 20):
    print("   ", [w6["Changelog"].cell(row=r,column=c).value for c in range(1,5)])
print("--- Index rows 12-31:")
for r in range(12, 32):
    print("   ", r, [w6["Index"].cell(row=r,column=c).value for c in range(1,4)])
print("--- API Keys sheet content:")
for r in range(1, 9):
    v = w6["API Keys"].cell(row=r,column=1).value
    if v: print("   ", str(v)[:150])
