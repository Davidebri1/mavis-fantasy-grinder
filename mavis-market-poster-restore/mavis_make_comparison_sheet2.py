import json, os
from PIL import Image, ImageDraw, ImageFont

ROOT = r"C:\Users\D\mavis-outlier\mavis-market-poster-restore"
rep = json.load(open(os.path.join(ROOT, "restore-report.json")))
themes = sorted([t for t in rep["themes"] if t.get("restored_path")], key=lambda t: t["slug"])

PAIRS = 4          # theme pairs per row
BOX_W, BOX_H = 430, 152
LABEL_H = 62
CELL_W = BOX_W * 2
CELL_H = BOX_H + LABEL_H
try:
    font = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 14)
    fontb = ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", 21)
    fonts = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 13)
except Exception:
    font = fontb = fonts = ImageFont.load_default()

rows = (len(themes) + PAIRS - 1) // PAIRS
W = PAIRS * CELL_W + 20
H = rows * CELL_H + 86
sheet = Image.new("RGB", (W, H), (12, 12, 14))
d = ImageDraw.Draw(sheet)
d.text((16, 14), "Collider theme market  -  published poster  vs  restored poster", font=fontb, fill=(240, 240, 245))
d.text((16, 42), "left: the live R2 object, 1280x720   |   right: the same frame of the same video at the video's own resolution", font=fonts, fill=(150, 152, 162))

for i, t in enumerate(themes):
    cx = (i % PAIRS) * CELL_W + 12
    cy = (i // PAIRS) * CELL_H + 78
    try:
        pub = Image.open(os.path.join(ROOT, "_tmp", "pub_" + t["slug"] + ".jpg")).convert("RGB")
    except Exception:
        pub = None
    try:
        new = Image.open(t["restored_path"]).convert("RGB")
    except Exception:
        new = None
    for k, (im, lab, col) in enumerate(((pub, "published 1280x720", (120, 200, 255)),
                                        (new, "restored", (140, 230, 160)))):
        bx = cx + k * BOX_W
        if im is not None:
            im2 = im.copy(); im2.thumbnail((BOX_W - 14, BOX_H - 8), Image.LANCZOS)
            sheet.paste(im2, (bx + 7, cy + 6))
        d.text((bx + 7, cy + BOX_H + 4), lab, font=fonts, fill=col)
    d.text((cx + 7, cy + BOX_H + 24), t["slug"], font=font, fill=(235, 235, 240))
    d.text((cx + 7, cy + BOX_H + 43), ("%dx%d  ->  %dx%d   %.1f dB" % (t["published_px"][0], t["published_px"][1],
             t["restored_px"][0], t["restored_px"][1], t["match_psnr_db"])), font=fonts, fill=(158, 160, 170))

out = os.path.join(ROOT, "mavis-market-posters-before-after.png")
sheet.save(out)
print("saved", out, sheet.size)
