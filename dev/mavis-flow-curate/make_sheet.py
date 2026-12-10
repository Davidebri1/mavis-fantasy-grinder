"""One contact sheet of the 17 curated assets under their final Flow names."""
import json, os, subprocess
from PIL import Image, ImageDraw, ImageFont

BASE = r"C:\Users\D\mavis-outlier\dev\mavis-flow-curate"
DOCS = r"C:\Users\D\mavis-outlier\docs\shots\flow-batch1"
os.makedirs(DOCS, exist_ok=True)
cur = json.load(open(os.path.join(BASE, "curated-v2.json"), encoding="utf-8"))

CW, CH, LAB = 470, 264, 54
COLS, ROWS = 4, 5
BG, CARD, TXT, DIM = (16,17,19), (30,31,34), (236,236,238), (150,150,155)

def font(sz, bold=False):
    for p in [r"C:\Windows\Fonts\segoeuib.ttf" if bold else r"C:\Windows\Fonts\segoeui.ttf",
              r"C:\Windows\Fonts\arialbd.ttf" if bold else r"C:\Windows\Fonts\arial.ttf"]:
        if os.path.exists(p):
            try: return ImageFont.truetype(p, sz)
            except Exception: pass
    return ImageFont.load_default()

F_NAME, F_META = font(19, True), font(15)
fnt_n, fnt_m = F_NAME, F_META

def frame_for(path, kind):
    tmp = os.path.join(BASE, "_sheet_tmp.jpg")
    if kind == "image":
        src = path
    else:
        out = subprocess.run(["ffprobe","-v","error","-print_format","json","-show_streams","-show_format",path],
                             capture_output=True, text=True).stdout
        import json as _j
        d = _j.loads(out)
        dur = float(d.get("format",{}).get("duration") or 0)
        ts = dur * 0.5
        subprocess.run(["ffmpeg","-nostdin","-v","error","-threads","2","-ss",f"{ts:.3f}","-i",path,
                        "-frames:v","1","-vf",f"scale={CW}:{CH}:force_original_aspect_ratio=decrease",
                        "-y",tmp], capture_output=True)
        src = tmp if os.path.exists(tmp) else None
    if not src or not os.path.exists(src): return None
    im = Image.open(src).convert("RGB")
    sc = min(CW/im.width, CH/im.height)
    im = im.resize((max(1,int(im.width*sc)), max(1,int(im.height*sc))), Image.LANCZOS)
    cell = Image.new("RGB", (CW, CH), BG)
    cell.paste(im, ((CW-im.width)//2, (CH-im.height)//2))
    if os.path.exists(tmp): os.remove(tmp)
    return cell

sheet = Image.new("RGB", (COLS*CW + (COLS+1)*10, ROWS*(CH+LAB) + (ROWS+1)*10), BG)
d = ImageDraw.Draw(sheet)
for i, c in enumerate(cur):
    col, row = i % COLS, i // COLS
    x = 10 + col*(CW+10); y = 10 + row*(CH+LAB+10)
    cell = frame_for(c["file"], c["kind"])
    if cell: sheet.paste(cell, (x, y))
    else:
        d.rectangle([x, y, x+CW, y+CH], fill=CARD)
        d.text((x+14, y+CH//2-8), "frame unavailable", font=fnt_m, fill=DIM)
    d.rectangle([x, y+CH, x+CW, y+CH+LAB], fill=CARD)
    d.text((x+12, y+CH+5), c["name"], font=fnt_n, fill=TXT)
    meta = "Tier %s  |  score %s  |  %s" % (c["tier"], c["score"], c["kind"])
    d.text((x+12, y+CH+29), meta, font=fnt_m, fill=DIM)
    key = "tier-%d/%s/%s" % (c["tier"], "images" if c["kind"]=="image" else "videos", c["slug"])
    d.text((x+12, y+CH+29), meta, font=fnt_m, fill=DIM)

out = os.path.join(DOCS, "mavis-collider-themes-batch1-contact-sheet.jpg")
sheet.save(out, "JPEG", quality=90)
print(out, sheet.size)
