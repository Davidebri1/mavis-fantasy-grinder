
# -*- coding: utf-8 -*-
import json, os
from docx import Document
from docx.shared import Pt, Inches
from docx.enum.text import WD_ALIGN_PARAGRAPH

BASE = r"C:\Users\D\mavis-outlier\.scratch\docbuild"
NAME = "mavis-collider-home-consensus-settings-requirements-2026-12-10"
FENCE = chr(96)*3
NL = chr(10)

data = json.load(open(os.path.join(BASE, "rows.json"), encoding="utf-8"))
seg = data["segment"]
rows = [r for r in data["rows"] if r["id"] != "R116"]

QUOTE = " like mysterio's presentation of earth 626 and the elementals to spiderman in no way home.  the attached photo only shows the size. the content will be adjusted according to my description, and the visual design will also."
a = seg.find("like mysterio's presentation of earth 626")
b = seg.find("the visual design will also.", a)
cand = seg[a-1:b+len("the visual design will also.")]
print("quote present verbatim in source:", QUOTE in seg)
print("source slice:", repr(cand))
req = QUOTE if (QUOTE in seg) else cand
idx = seg.find(req)
if seg[idx+len(req):idx+len(req)+1] == " ":
    req = req + " "
assert req in seg, "requirement text not found in the source message"
print("R116 requirement length:", len(req))

SRC = rows[0]["source"]
FLAG = rows[0]["flag"]
CLASS = rows[0]["class"]
rows.append({"id": "R116", "domain": "Settings", "requirement": req,
             "verify": "The settings pane is presented in the look of Mysterio's presentation of Earth 626 in No Way Home, and the attached photo fixes only the pane's size - the content and the visual design follow the description in this requirement.",
             "source": SRC, "status": "Required", "class": CLASS, "flag": FLAG})
json.dump({"segment": seg, "rows": rows}, open(os.path.join(BASE, "rows.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("rows now:", len(rows), "last:", rows[-1]["id"])

def flat(s):
    return s.replace(NL, " ").strip()

md = []
md.append("# Collider - Home and Consensus views, and the settings popup" + NL)
md.append("**Requirements, in the owner's own words.** Captured verbatim from the owner's message of 2026-12-10 to the Collider closeout session (mvs_49015331dd234e74ade0bb4f2da87830). Nothing below has been rewritten, reordered or reinterpreted - spelling, punctuation and spacing are the owner's." + NL)
md.append("- **Source:** owner's message of 2026-12-10 (Collider closeout session), the section on the Home and Consensus views and the settings popup.")
md.append('- **Excerpt boundary:** from "all these Home and ticker viewers are moot" through the end of the settings description, "i think edge fade blur will work. but use your skills to figure out how to do this."')
md.append("- **Out of scope of this document:** the paragraphs that follow in the same message (memex integration, model training and hiring, the 69 trees, rewards, and the premium theme market title) are different items and are not part of this document.")
md.append("- **Photo:** the owner's attached photo 1 (Screenshot 2026-12-09 034904.png) is the settings photo he refers to in the text (\"the attached photo only shows the size\"). The image file travels with his message and is delivered alongside this document; it is not embedded here. His photos 2 and 3 belong to the premium theme market item, not to this one.")
md.append("- **Tracked in:** Collider PRD 5.5, sheet Requirements, rows R99-R116. PRD rev 6 is untouched." + NL)
md.append("## His requirements, verbatim" + NL)
md.append(FENCE + "text")
md.append(seg)
md.append(FENCE + NL)
md.append("### The attached photo" + NL)
md.append("*(The owner's attached photo 1 is Screenshot 2026-12-09 034904.png - the settings pane. It is attached to the message and delivered alongside this document.)*")
md.append("")
md.append('*The owner\'s own words for this photo: "the attached photo only shows the size. the content will be adjusted according to my description, and the visual design will also."*' + NL)
md.append("## Where each requirement landed in PRD 5.5" + NL)
md.append("| PRD row | Domain area | Requirement (his words, verbatim) |")
md.append("|---|---|---|")
for r in rows:
    cell = flat(r["requirement"]).replace("|", chr(92)+"|")
    md.append("| %s | %s | %s |" % (r["id"], r["domain"], cell))
md.append("")
md.append("Verification and source columns for these rows are in the PRD sheet itself. PRD rev 6 was not touched.")
open(os.path.join(BASE, NAME + ".md"), "w", encoding="utf-8", newline=NL).write(NL.join(md))

doc = Document()
st = doc.styles["Normal"]
st.font.name = "Calibri"; st.font.size = Pt(10.5)
doc.add_heading("Collider - Home and Consensus views, and the settings popup", level=0)
p = doc.add_paragraph(); p.add_run("Requirements, in the owner's own words.").bold = True
doc.add_paragraph("Captured verbatim from the owner's message of 2026-12-10 to the Collider closeout session (session mvs_49015331dd234e74ade0bb4f2da87830). Nothing below has been rewritten, reordered or reinterpreted - spelling, punctuation and spacing are the owner's.")
bullets = [
  "Source: owner's message of 2026-12-10 (Collider closeout session), the section on the Home and Consensus views and the settings popup.",
  'Excerpt boundary: from "all these Home and ticker viewers are moot" through the end of the settings description, "i think edge fade blur will work. but use your skills to figure out how to do this."',
  "Out of scope of this document: the paragraphs that follow in the same message (memex integration, model training and hiring, the 69 trees, rewards, and the premium theme market title) are different items and are not part of this document.",
  'Photo: the owner\'s attached photo 1 (Screenshot 2026-12-09 034904.png) is the settings photo he refers to in the text ("the attached photo only shows the size"). The image file travels with his message and is delivered alongside this document; it is not embedded here. His photos 2 and 3 belong to the premium theme market item, not to this one.',
  "Tracked in: Collider PRD 5.5, sheet Requirements, rows R99-R116. PRD rev 6 is untouched.",
]
for b in bullets:
    doc.add_paragraph(b, style="List Bullet")

doc.add_heading("His requirements, verbatim", level=1)
for block in [x for x in seg.split(NL+NL) if x.strip()]:
    para = doc.add_paragraph()
    for j, line in enumerate(block.split(NL)):
        if j: para.add_run().add_break()
        para.add_run(line)
    if "the attached photo only shows the size" in block:
        cap = doc.add_paragraph(); cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
        cr = cap.add_run("The owner's attached photo 1 (Screenshot 2026-12-09 034904.png). His words for it: \"the attached photo only shows the size. the content will be adjusted according to my description, and the visual design will also.\"")
        cr.italic = True; cr.font.size = Pt(9)

doc.add_heading("Where each requirement landed in PRD 5.5", level=1)
t = doc.add_table(rows=1, cols=3); t.style = "Table Grid"
for i, htxt in enumerate(["PRD row", "Domain area", "Requirement (his words, verbatim)"]):
    cell = t.rows[0].cells[i]; cell.text = ""
    run = cell.paragraphs[0].add_run(htxt); run.bold = True
for row in rows:
    c = t.add_row().cells
    c[0].text = row["id"]; c[1].text = row["domain"]; c[2].text = flat(row["requirement"])
doc.add_paragraph("Verification and source columns for these rows are in the PRD sheet itself. PRD rev 6 was not touched.")
doc.save(os.path.join(BASE, NAME + ".docx"))
print("MD bytes:", os.path.getsize(os.path.join(BASE, NAME + ".md")))
print("DOCX bytes:", os.path.getsize(os.path.join(BASE, NAME + ".docx")))
print("new requirement:", repr(rows[-1]["requirement"]))
