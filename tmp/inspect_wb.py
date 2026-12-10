import openpyxl, zipfile
p=r'C:\Users\D\Documents\Collider-PRD 5.5.xlsx'
z=zipfile.ZipFile(p)
names=z.namelist()
print('MEDIA/CHARTS:')
print([n for n in names if 'media' in n or 'chart' in n or 'drawing' in n or 'vml' in n])
wb=openpyxl.load_workbook(p)
for ws in wb.worksheets:
    print(ws.title,'| merged:',len(ws.merged_cells.ranges),'| cf:',len(ws.conditional_formatting._cf_rules) if hasattr(ws.conditional_formatting,'_cf_rules') else 0,'| dims:',ws.max_row,ws.max_column,'| freeze:',ws.freeze_panes)
