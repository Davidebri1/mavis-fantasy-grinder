
# -*- coding: utf-8 -*-
import json, os, shutil, hashlib
from docx import Document
from docx.shared import Pt, Inches, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH

SESSION_DIR = r"C:\Users\D\.minimax\v2\sessions\2026\12\06\19-24-13-859-session_bXZzXzQ5MDE1MzMxZGQyMzRlNzRhZGUwYmI0ZjJkYTg3ODMw"
MSGFILE = os.path.join(SESSION_DIR, "messages.jsonl")
PHOTO = r"C:\Users\D\.minimax\v2\assets\2026\12\10\05-25-43-648-asset_20261210-052543-648_69c8fbde157d_5d93b0a5-Screenshot 2026-12-09 034904.png"
OUTDIR = r"C:\Users\D\mavis-outlier\.scratch\docbuild"
os.makedirs(OUTDIR, exist_ok=True)

START = "all these Home and ticker viewers are moot"
END = "i think edge fade blur will work. but use your skills to figure out how to do this."

raw = None
with open(MSGFILE, "r", encoding="utf-8") as f:
    for line in f:
        if '"role":"user"' in line and "ticker viewers" in line:
            obj = json.loads(line)
            msg = obj.get("message", obj)
            content = msg.get("msg_content") or ""
            if START in content:
                raw = content
                break
if raw is None:
    raise SystemExit("message not found")

i = raw.index(START)
j = raw.index(END) + len(END)
seg = raw[i:j]
print("segment chars:", len(seg))
print("first 120:", repr(seg[:120]))
print("last 120:", repr(seg[-120:]))

# sanity: no stray markers inside
assert "\n" in seg
open(os.path.join(OUTDIR, "segment.txt"), "w", encoding="utf-8").write(seg)
print("OK segment written")
