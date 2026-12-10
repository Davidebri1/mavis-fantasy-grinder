import json, os, hashlib, zipfile, openpyxl
from docx import Document
NAME = "mavis-collider-home-consensus-settings-requirements-2026-12-10"
DOCS = r"C:\Users\D\Documents"
data = json.load(open(r"C:\Users\D\mavis-outlier\.scratch\docbuild\rows.json", encoding="utf-8"))
seg = data["segment"]; rows = data["rows"]

md = open(os.path.join(DOCS, NAME + ".md"), encoding="utf-8").read()
F = chr(96)*3
block = md.split(F + "text" + chr(10), 1)[1].split(F, 1)[0]
print("MD verbatim block identical to source:", block.strip() == seg.strip())
tbl = md.split("| PRD row | Domain area | Requirement (his words, verbatim) |",1)[1]
tlines = [l for l in tbl.split(chr(10)) if l.startswith("| R")]
print("MD mapping rows:", len(tlines), "| expected:", len(rows))
bad = [l[:40] for l in tlines if l.count("|") != 4]
print("MD rows with wrong pipe count (split rows):", bad)
r99 = [l for l in tlines if l.startswith("| R99 ")][0]
print("R99 row is one physical line:", chr(10) not in r99, "| chars:", len(r99))
print("R99 row contains full R99 wording:", rows[0]["requirement"].replace(chr(10)," ").strip()[:60] in r99)
r116 = [l for l in tlines if l.startswith("| R116 ")][0]
print("R116 row present:", bool(r116), "| starts:", r116[:70])
print("MD says R99-R116:", "R99-R116" in md)

d = Document(os.path.join(DOCS, NAME + ".docx"))
print("DOCX table rows:", len(d.tables[0].rows), "| ids:", [d.tables[0].rows[i+1].cells[0].text for i in range(len(d.tables[0].rows)-1)][-3:])
print("DOCX R116 cell == his wording:", d.tables[0].rows[-1].cells[2].text.strip() == rows[-1]["requirement"].strip())

wb = openpyxl.load_workbook(r"C:\Users\D\Documents\Collider-PRD 5.5.xlsx")
ws = wb["Requirements"]
print("PRD5.5 rows:", ws.max_row, "| R116 == his wording:", ws.cell(row=117, column=3).value == rows[-1]["requirement"])
print("PRD5.5 table ref:", ws.tables["RequirementsTable"].ref)
z = zipfile.ZipFile(r"C:\Users\D\Documents\Collider-PRD 5.5.xlsx")
print("PRD5.5 zip ok:", z.testzip() is None, "| entries:", len(z.namelist()))