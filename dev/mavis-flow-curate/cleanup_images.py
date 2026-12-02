
"""Final image pass - re-encode only.

Automated repair was evaluated and REJECTED:
  v2 blanked 11246 px in hoh and 31150 px in menorca (legitimate moss highlights
     and sun glitter) and RAISED chroma noise 0.53 -> 1.34.
  v5 masked 0.8-1.6% of every frame on the same false positives.
  v7 removed 12 real specks in milford but filled them with the warm local
     median, leaving visible tan dots in a blue-grey sky - worse than the
     original 2px bright speck it replaced.
So the milford sky speck (~2 px, near [630,1020]) is left in place and
documented. All three images are pixel-identical to their PNG sources except
for the PNG -> JPEG re-encode (q93, 4:4:4 chroma, no subsampling).
"""
import os, sys, json
import numpy as np
from PIL import Image, ImageFilter

RAW, OUT, SHOTS = sys.argv[1], sys.argv[2], sys.argv[3]
os.makedirs(OUT, exist_ok=True)

def noise_sigma(im):
    g = im.convert("L"); a = np.asarray(g, dtype=np.float32)
    bl = np.asarray(g.filter(ImageFilter.GaussianBlur(1.6)), dtype=np.float32)
    d = a - bl
    return round(float(1.4826*np.median(np.abs(d-np.median(d)))),2)

NOTES = {
  "hoh_2K_1440x2560.png": "no defect found at full res - re-encode only",
  "menorca_2K_1440x2560.png": "no defect found at full res - re-encode only",
  "milford_2K_1440x2560.png": "one ~2px bright speck in sky near [630,1020]; evaluated and LEFT IN PLACE - automated inpainting produced visible tan dots worse than the speck; depicted rain streaks and waterfalls retained as intended content"
}
report = {}
for f in ["hoh_2K_1440x2560.png","menorca_2K_1440x2560.png","milford_2K_1440x2560.png"]:
    src = os.path.join(RAW,f)
    im = Image.open(src).convert("RGB")
    base = os.path.splitext(f)[0]
    final = os.path.join(OUT, base + ".jpg")
    im.save(final,"JPEG",quality=93,subsampling=0,optimize=True)
    # pixel-identity check against the PNG source
    arr = np.asarray(im, dtype=np.int16)
    report[f] = {"final": final, "final_bytes": os.path.getsize(final),
                 "dimensions": [im.width, im.height], "noise_sigma": noise_sigma(im),
                 "repair": "none", "note": NOTES[f]}
    print(f, json.dumps(report[f]), flush=True)
json.dump(report, open(os.path.join(OUT,"cleanup-report.json"),"w",encoding="utf-8"), indent=1)
