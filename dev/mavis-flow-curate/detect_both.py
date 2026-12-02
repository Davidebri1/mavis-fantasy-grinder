import numpy as np, os
from PIL import Image
exec(open(r"C:\Users\D\mavis-outlier\dev\mavis-flow-curate\detect_specks.py", encoding="utf-8").read().split('for name in')[0])
def local_min_mask(gray):
    p = np.pad(gray, 1, mode="edge")
    mn = np.full(gray.shape, 1e9)
    for dy in (-1,0,1):
        for dx in (-1,0,1):
            w = p[1+dy:1+dy+gray.shape[0], 1+dx:1+dx+gray.shape[1]]
            mn = np.minimum(mn, w)
    return gray <= mn
BASE = r"C:\Users\D\mavis-outlier\dev\mavis-flow-curate\raw"
for name in ["milford_2K_1440x2560.png","hoh_2K_1440x2560.png","menorca_2K_1440x2560.png"]:
    rgb = np.asarray(Image.open(os.path.join(BASE,name)).convert("RGB")).astype(np.float64)
    gray = rgb.mean(axis=2)
    med = neighbours_median(gray)
    delta = gray - med
    for sign, mask in (("bright", (delta >= MIN_DELTA) & local_max_mask(gray)), ("dark", (delta <= -MIN_DELTA) & local_min_mask(gray))):
        comps = [c for c in components(mask) if len(c) <= MAX_PX]
        smooth = 0; px = 0; details=[]
        for c in comps:
            ys=[p[0] for p in c]; xs=[p[1] for p in c]
            y0,y1 = max(0,min(ys)-3), min(gray.shape[0], max(ys)+4)
            x0,x1 = max(0,min(xs)-3), min(gray.shape[1], max(xs)+4)
            ring = gray[y0:y1, x0:x1].copy()
            for (yy,xx) in c: ring[yy-y0, xx-x0] = np.nan
            rv = ring[~np.isnan(ring)]
            mad = float(np.median(np.abs(rv - np.median(rv))))
            if mad <= 6.0:
                smooth += 1; px += len(c)
                cx, cy = int(np.mean(xs)), int(np.mean(ys))
                details.append((cx, cy, len(c), [int(v) for v in rgb[cy,cx]], [int(v) for v in np.median(rv.reshape(-1,3),axis=0)]))
        print("%-28s %-6s speckCandidates=%-5d inFlatNeighbourhood=%-4d px=%-4d" % (name, sign, len(comps), smooth, px))
        for d in details[:6]: print("      ", d)
