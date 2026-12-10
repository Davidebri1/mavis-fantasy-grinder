
"""Contact sheets for visual grading + still previews.

Videos -> a 6-frame filmstrip (0,20,40,60,80,100% of runtime) in one JPG.
Images -> a single scaled JPG.
Both land in shots/ so they can be inspected directly.
"""
import os, subprocess, sys
from PIL import Image

RAW = sys.argv[1]; SHOTS = sys.argv[2]
os.makedirs(SHOTS, exist_ok=True)
TW = 460          # tile width for strips
TH = 264          # tile height (16:9-ish); images are portrait so use their own AR

def probe(p):
    out = subprocess.run(["ffprobe","-v","error","-print_format","json","-show_streams","-show_format",p],
                         capture_output=True, text=True).stdout
    import json
    d = json.loads(out)
    v = next((s for s in d.get("streams",[]) if s.get("codec_type")=="video"), None)
    f = d.get("format",{})
    return v, float(f.get("duration") or 0)

def strip(path, name):
    v, dur = probe(path)
    if v is None or dur <= 0: return None
    ar = int(v["height"]) / int(v["width"])
    th = int(round(TW * ar / 2.0) * 2)
    tiles = []
    for i in range(6):
        ts = dur * i / 6.0 + min(0.08, dur/60)
        tmp = os.path.join(SHOTS, f"_t{i}.png")
        subprocess.run(["ffmpeg","-nostdin","-v","error","-threads","2","-ss",f"{ts:.3f}","-i",path,
                        "-frames:v","1","-vf",f"scale={TW}:{th}","-y",tmp], capture_output=True)
        if os.path.exists(tmp):
            tiles.append(Image.open(tmp).convert("RGB")); os.remove(tmp)
    if not tiles: return None
    sheet = Image.new("RGB", (TW*len(tiles)+8*(len(tiles)-1), th), (18,18,20))
    x = 0
    for t in tiles:
        sheet.paste(t, (x,0)); x += TW+8
    out = os.path.join(SHOTS, name + ".jpg")
    sheet.save(out, "JPEG", quality=88)
    return out

def still(path, name):
    with Image.open(path) as im:
        im = im.convert("RGB")
        w = 760
        h = int(round(im.height * w / im.width))
        im = im.resize((w,h), Image.LANCZOS)
        out = os.path.join(SHOTS, name + ".jpg")
        im.save(out, "JPEG", quality=90)
        return out, (im.width, im.height)

for f in sorted(os.listdir(RAW)):
    p = os.path.join(RAW,f)
    base = os.path.splitext(f)[0]
    if f.lower().endswith(".mp4"):
        o = strip(p, "strip_" + base)
        if o: print("STRIP", o, flush=True)
    else:
        o, dim = still(p, "still_" + base)
        print("STILL", o, dim, flush=True)
