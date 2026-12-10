import openpyxl
p = r"C:\Users\D\Documents\Collider-PRD 5.5.xlsx"
wb = openpyxl.load_workbook(p, data_only=False)
print("SHEETS:", wb.sheetnames)
for ws in wb.worksheets:
    print("---", ws.title, "dims", ws.dimensions, "max_row", ws.max_row, "max_col", ws.max_column)
