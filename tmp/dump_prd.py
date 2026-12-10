import openpyxl, json, os
src=r'C:\Users\D\Documents\Collider-PRD 5.5.xlsx'
out=r'C:\Users\D\mavis-outlier\tmp\prd55_dump.txt'
os.makedirs(os.path.dirname(out),exist_ok=True)
wb=openpyxl.load_workbook(src,data_only=True)
f=open(out,'w',encoding='utf-8')
for ws in wb.worksheets:
    f.write('\n===== SHEET: %s (%dx%d) =====\n'%(ws.title,ws.max_row,ws.max_column))
    for row in ws.iter_rows():
        vals=[('' if c.value is None else str(c.value).replace('\n',' | ')) for c in row]
        if any(v.strip() for v in vals):
            f.write('R%d :: %s\n'%(row[0].row,' ~ '.join(vals).rstrip(' ~')))
f.close()
print('wrote',out,os.path.getsize(out))
