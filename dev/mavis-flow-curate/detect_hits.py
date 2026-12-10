import numpy as np, os
from PIL import Image
exec(open(r"C:\Users\D\mavis-outlier\dev\mavis-flow-curate\detect_specks.py", encoding="utf-8").read().split('for name in')[0])
BASE = r"C:\Users\D\mavis-outlier\dev\mavis-flow-curate\raw"
for name in ["hoh_2K_1440x2560.png", "menorca_2K_1440x2560.png"]:
    im = Image.open(os.path.join(BASE, name)).convert("RGB")
    rgb = np.asarray(im).astype(np.float64)
    gray = rgb.mean(axis=2)
    med = neighbours_median(gray)
    delta = gray - med
    cand = (delta >= MIN_DELTA) & local_max_mask(gray)
    comps = [c for c in components(cand) if len(c) <= MAX_PX]
    hits = []
    for c in comps:
        ys = [p[0] for p in c]; xs = [p[1] for p in c]
        y0, y1 = max(0, min(ys)-3), min(gray.shape[0], max(ys)+4)
        x0, x1 = max(0, min(xs)-3), min(gray.shape[1], max(xs)+4)
        ring = gray[y0:y1, x0:x1].copy()
        for (yy, xx) in c:
            ring[yy-y0, xx-x0] = np.nan
        rv = ring[~np.isnan(ring)]
        mad = float(np.median(np.abs(rv - np.median(rv))))
        if mad <= 6.0:
            cx, cy = int(np.mean(xs)), int(np.mean(ys))
            hits.append((cx, cy, len(c), round(float(delta[cy, cx]), 1), round(mad, 2),
                         [int(v) for v in rgb[cy, cx]], [int(v) for v in np.median(rv.reshape(-1,3), axis=0)]))
    print("==", name, len(hits))
    for h in hits:
        print("   ", h)
    # contact sheet of the hits, 9x9 crops upscaled
    if hits:
        tiles = []
        for (cx, cy, n, d, mad, px, ringmed) in hits:
            cr = im.crop((cx-9, cy-9, cx+10, cy+10)).resize((152,152), Image.NEAREST)
            tiles.append(cr)
        W = 152*len(tiles)
        sheet = Image.new("RGB", (W, 152), (20,20,22))
        for i, t in enumerate(tiles):
            sheet.paste(t, (i*152, 0))
        outp = r"C:\Users\D\mavis-outlier\dev\mavis-flow-curate\shots\mavis-" + name.split("_")[0] + "-specks.png"
        sheet.save(outp)
        print("   sheet:", outp)
