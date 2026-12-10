import json, os, zipfile, openpyxl, hashlib
from docx import Document

NAME = "mavis-collider-home-consensus-settings-requirements-2026-12-10"
DOCS = r"C:\Users\D\Documents"
seg = open(r"C:\Users\D\mavis-outlier\.scratch\seg_utf8.txt", "rb").read().decode("utf-16").replace("\r\n","\n")

# --- markdown verbatim check ---
md = open(os.path.join(DOCS, NAME + ".md"), encoding="utf-8").read()
F = chr(96)*3
block = md.split(F + "text" + chr(10), 1)[1].split(F, 1)[0]
print("MD verbatim block identical to source message segment:", block.strip() == seg.strip(), "| chars", len(block.strip()), "vs", len(seg.strip()))
print("MD contains all key phrases:", all(k in md for k in ["all these Home and ticker viewers are moot","i think edge fade blur will work","edge fade blur","smart genie","R99-R115"]))

# --- docx check ---
d = Document(os.path.join(DOCS, NAME + ".docx"))
txt = chr(10).join(p.text for p in d.paragraphs)
blocks = [b.strip() for b in seg.split(chr(10)+chr(10)) if b.strip()]
ok = all(b.replace(chr(10), " ")[:80] in txt.replace(chr(10)," ") for b in blocks)
print("DOCX contains every verbatim block:", ok)
print("DOCX paragraphs:", len(d.paragraphs), "| tables:", len(d.tables), "| table rows:", len(d.tables[0].rows))
print("DOCX has R99..R115 rows in mapping table:", [d.tables[0].rows[i+1].cells[0].text for i in range(len(d.tables[0].rows)-1)])

# --- PRD 5.5 integrity ---
p = r"C:\Users\D\Documents\Collider-PRD 5.5.xlsx"
z = zipfile.ZipFile(p)
bad = z.testzip()
names = z.namelist()
print("PRD5.5 zip integrity (None=ok):", bad, "| entries:", len(names), "| comments parts:", len([n for n in names if "comments" in n]), "| table parts:", len([n for n in names if n.startswith("xl/tables/")]))
wb = openpyxl.load_workbook(p)
ws = wb["Requirements"]
print("sheets:", len(wb.sheetnames), "| Requirements max_row:", ws.max_row)
print("RequirementsTable ref:", ws.tables["RequirementsTable"].ref, "| autofilter:", ws.auto_filter.ref)
print("all tables still present:", sum(len(s.tables) for s in wb.worksheets))
ids = [ws.cell(row=r, column=1).value for r in range(100, 117)]
print("new IDs:", ids)
rows = json.load(open(r"C:\Users\D\mavis-outlier\.scratch\docbuild\rows.json", encoding="utf-8"))["rows"]
allok = True
for i, r in enumerate(rows):
    row = 100 + i
    if ws.cell(row=row, column=3).value != r["requirement"]:
        allok = False; print("MISMATCH row", row)
print("every PRD requirement cell equals his wording:", allok)
cl = wb["Changelog"]
print("changelog last row:", cl.max_row, "|", cl.cell(row=cl.max_row, column=1).value, "|", cl.cell(row=cl.max_row, column=3).value, "|", cl.cell(row=cl.max_row, column=5).value)
print("ChangelogTable ref:", cl.tables["ChangelogTable"].ref)
ga = wb["Requirements Audit & Groupings"]
print("audit pointers:", [ga.cell(row=r, column=2).value for r in (2,5)])