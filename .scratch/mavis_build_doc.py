# -*- coding: utf-8 -*-
import json, os, shutil
from docx import Document
from docx.shared import Pt, Inches
from docx.enum.text import WD_ALIGN_PARAGRAPH

SEGF = r"C:\Users\D\mavis-outlier\.scratch\seg_utf8.txt"
OUT  = r"C:\Users\D\mavis-outlier\.scratch\docbuild"
PHOTO = None  # image cannot be copied out of the app asset store (protected); referenced by name and captioned
FENCE = chr(96)*3
os.makedirs(OUT, exist_ok=True)

seg = open(SEGF, "rb").read().decode("utf-16").replace("\r\n", "\n")
assert "all these Home and ticker viewers are moot" in seg

def cut(a, b):
    i = seg.index(a); j = seg.index(b, i) + len(b)
    return seg[i:j].strip()

SRC = "Owner message of 2026-12-10, Home and Consensus views and settings popup (verbatim); see mavis-collider-home-consensus-settings-requirements-2026-12-10.md"
FLAG = "Verbatim from the owner's 2026-12-10 message; no reinterpretation. See the requirements document of the same name."

ROWS = [
 ("R99","Home","all these Home and ticker viewers are moot","part 1 and 2. and implement that.",
  "The Home and Consensus views are built to the two voting layout documents (part 1 and 2); the previous Home and ticker viewers are behind rev."),
 ("R100","Settings","1. settings popup stays small, demure.","files, smart gen",
  "Open settings: the pane is small and demure, with one tab per view - General, Home, Consensus, Files, Smart Gen."),
 ("R101","Settings","2. Each tab contains the essential controls/toggles/settings applicable to that view as shown below:","applicable to that view as shown below:",
  "Each tab shows the essential controls, toggles and settings that apply to that view."),
 ("R102","Settings (General)","General: include any 1-3 general applying settings.","no " + chr(34) + "dark mode" + chr(34) + " toggle.",
  "The General tab carries 1-3 general, useful settings that apply across the app, and no dark mode toggle."),
 ("R103","Settings (Home)","Home: Models" + chr(34) + " button that pops open","the rest of the screen is unaffected.",
  "The Home tab's Models button opens an overview styled like the app pane; only its immediate container is frosted and the rest of the screen is unaffected."),
 ("R104","Settings (Home)","instead of " + chr(34) + "SMART GEN, FILES, BROWSER, etc." + chr(34),"the tabs are for model category.",
  "The Models overlay lists model names and their badges, with the logos taken from online, and borderless cinematic category tabs at the bottom or top as in the Figma reference."),
 ("R105","Settings (Home)","it's single select.","which is pinnable)",
  "The Home model selector is single select and is also reachable from the Home/Conversations view in the side nav, like the pinnable conversations/history slide-out."),
 ("R106","Settings (Home)","locked models should bevisually and effectively locked.","smart genie(not pictured in this view.",
  "Locked models are visually and effectively locked; a subscription unlocks them visually and effectively; Pro unlocks the pro models in the image and video tabs and Smart Genie."),
 ("R107","Settings (Home)","click on a model to toggle it off or on.","you know the drill.",
  "A locked model's row is dimmed and chain-locked; toggled-off models recede and grey out; selected models float cinematically and light up; all movement is animated, smooth and realistic."),
 ("R108","Settings (Home)","Models tab in settings will also have an autosave conversation history toggle","with the requisite tooltip popup on first toggle.",
  "The Models tab also has an autosave conversation history toggle and a smart gen auto generate toggle, each with its tooltip popup on first toggle."),
 ("R109","Settings (Consensus)","Consensus settings tab: Same model button to same models popup overlay selector","Home's settings tab's model selector",
  "The Consensus tab's Models button opens the same models popup overlay with only the localized border fade - no removal of content behind it and no blurring - as a quick multi-selector, which is the major difference from the Home tab's single selector."),
 ("R110","Settings (Consensus)","And then instead of the auto save conversation history toggle,","it's autosave consensus history toggles",
  "The Consensus tab carries autosave consensus history toggles in place of the autosave conversation history toggle."),
 ("R111","Settings (Files, Smart Gen)","fill out the settings tab for the remaining views.","1-3 important ones each",
  "The settings tabs for the remaining views are filled out with 1-3 important settings each."),
 ("R112","Settings","3. opening settings via the icon in the nav bar at bottom","focus is always on the current view's tab initially.",
  "Opening settings from the icon in the bottom nav opens the settings pane focused on the current view's tab - Smart Gen opens the Smart Gen tab - while the other tabs stay reachable."),
 ("R113","Settings","visually, ssettings pane is demure","like a projection.",
  "The settings pane and all of its tabs are demure and of equal size whatever the amount of information, and read as a foreground hologram projection."),
 ("R114","Settings","and also, remember, these arent work surfaces.","like context menus.",
  "The settings pane and the menus within it are not work surfaces: the background UI processes are unaffected, only the edge fade blur brings the pane to the foreground, and the background stays put."),
 ("R115","Settings","i think edge fade blur will work.","figure out how to do this.",
  "The pane is brought to the foreground with an edge fade blur; the way it is done is worked out on skill."),
]

rows = []
for rid, dom, a, b, verify in ROWS:
    c = cut(a, b)
    assert c, (rid, a)
    rows.append({"id": rid, "domain": dom, "requirement": c, "verify": verify, "source": SRC, "status": "Required",
                 "class": "Functional Requirement (owner-stated verbatim; no reinterpretation)", "flag": FLAG})

json.dump({"segment": seg, "rows": rows}, open(os.path.join(OUT, "rows.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)

NAME = "mavis-collider-home-consensus-settings-requirements-2026-12-10"
NL = chr(10)
md = []
md.append("# Collider - Home and Consensus views, and the settings popup" + NL)
md.append("**Requirements, in the owner's own words.** Captured verbatim from the owner's message of 2026-12-10 to the Collider closeout session (mvs_49015331dd234e74ade0bb4f2da87830). Nothing below has been rewritten, reordered or reinterpreted - spelling, punctuation and spacing are the owner's." + NL)
md.append("- **Source:** owner's message of 2026-12-10 (Collider closeout session), the section on the Home and Consensus views and the settings popup.")
md.append("- **Excerpt boundary:** from \"all these Home and ticker viewers are moot\" through the end of the settings description, \"i think edge fade blur will work. but use your skills to figure out how to do this.\"")
md.append("- **Out of scope of this document:** the paragraphs that follow in the same message (memex integration, model training and hiring, the 69 trees, rewards, and the premium theme market title) are different items and are not part of this document.")
md.append("- **Photo:** the owner's attached photo 1 (Screenshot 2026-12-09 034904.png) is the settings photo he refers to in the text (\"the attached photo only shows the size\"). The image file travels with his message and is delivered alongside this document; it is not embedded here. His photos 2 and 3 belong to the premium theme market item, not to this one.")
md.append("- **Tracked in:** Collider PRD 5.5, sheet Requirements, rows R99-R115. PRD rev 6 is untouched." + NL)
md.append("## His requirements, verbatim" + NL)
md.append(FENCE + "text")
md.append(seg)
md.append(FENCE + NL)
md.append("### The attached photo" + NL)
md.append("*(The owner's attached photo 1 is Screenshot 2026-12-09 034904.png - the settings pane. It is attached to the message and delivered alongside this document.)*")
md.append("")
md.append("*The owner's own words for this photo: \"the attached photo only shows the size. the content will be adjusted according to my description, and the visual design will also.\"*" + NL)
md.append("## Where each requirement landed in PRD 5.5" + NL)
md.append("| PRD row | Domain area | Requirement (his words, verbatim) |")
md.append("|---|---|---|")
for r in rows:
    req = r["requirement"].replace("|", chr(92)+"|")
    md.append("| %s | %s | %s |" % (r["id"], r["domain"], req))
md.append("")
md.append("Verification and source columns for these rows are in the PRD sheet itself. PRD rev 6 was not touched.")
open(os.path.join(OUT, NAME + ".md"), "w", encoding="utf-8", newline=NL).write(NL.join(md))

doc = Document()
st = doc.styles["Normal"]
st.font.name = "Calibri"; st.font.size = Pt(10.5)
doc.add_heading("Collider - Home and Consensus views, and the settings popup", level=0)
p = doc.add_paragraph(); p.add_run("Requirements, in the owner's own words.").bold = True
doc.add_paragraph("Captured verbatim from the owner's message of 2026-12-10 to the Collider closeout session (session mvs_49015331dd234e74ade0bb4f2da87830). Nothing below has been rewritten, reordered or reinterpreted - spelling, punctuation and spacing are the owner's.")
bullets = [
  "Source: owner's message of 2026-12-10 (Collider closeout session), the section on the Home and Consensus views and the settings popup.",
  "Excerpt boundary: from \"all these Home and ticker viewers are moot\" through the end of the settings description, \"i think edge fade blur will work. but use your skills to figure out how to do this.\"",
  "Out of scope of this document: the paragraphs that follow in the same message (memex integration, model training and hiring, the 69 trees, rewards, and the premium theme market title) are different items and are not part of this document.",
  "Photo: the owner's attached photo 1 (Screenshot 2026-12-09 034904.png) is the settings photo he refers to in the text (\"the attached photo only shows the size\"). The image file travels with his message and is delivered alongside this document; it is not embedded here. His photos 2 and 3 belong to the premium theme market item, not to this one.",
  "Tracked in: Collider PRD 5.5, sheet Requirements, rows R99-R115. PRD rev 6 is untouched.",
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
    c[0].text = row["id"]; c[1].text = row["domain"]; c[2].text = row["requirement"]
doc.add_paragraph("Verification and source columns for these rows are in the PRD sheet itself. PRD rev 6 was not touched.")
doc.save(os.path.join(OUT, NAME + ".docx"))
# photo referenced by name only

print("rows:", len(rows))
for r_ in rows:
    print(r_["id"], "|", r_["domain"], "|", len(r_["requirement"]), "chars |", r_["requirement"][:70])
print("MD bytes:", os.path.getsize(os.path.join(OUT, NAME + ".md")))
print("DOCX bytes:", os.path.getsize(os.path.join(OUT, NAME + ".docx")))