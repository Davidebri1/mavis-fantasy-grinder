import numpy as np, os
from PIL import Image
exec(open(r"C:\Users\D\mavis-outlier\dev\mavis-flow-curate\detect_specks.py", encoding="utf-8").read().split('for name in')[0])
BASE = r"C:\Users\D\mavis-outlier\dev\mavis-flow-curate\raw"
for name in ["milford_2K_1440x2560.png", "hoh_2K_1440x2560.png", "menorca_2K_1440x2560.png"]:
    rgb = np.asarray(Image.open(os.path.join(BASE, name)).convert("RGB")).astype(np.float64)
    gray = rgb.mean(axis=2)
    med = neighbours_median(gray)
    delta = gray - med
    cand = (delta >= MIN_DELTA) & local_max_mask(gray)
    comps = [c for c in components(cand) if len(c) <= MAX_PX]
    mads = []
    px = 0
    for c in comps:
        ys = [p[0] for p in c]; xs = [p[1] for p in c]
        y0, y1 = max(0, min(ys)-3), min(gray.shape[0], max(ys)+4)
        x0, x1 = max(0, min(xs)-3), min(gray.shape[1], max(xs)+4)
        ring = gray[y0:y1, x0:x1].copy()
        for (yy, xx) in c:
            ring[yy-y0, xx-x0] = np.nan
        rv = ring[~np.isnan(ring)]
        mads.append(float(np.median(np.abs(rv - np.median(rv)))))
        px += len(c)
    mads_arr = np.array(mads) if mads else np.array([0.0])
    print("%-28s candidates=%-5d pixels=%-6d minRingMAD=%.1f medianRingMAD=%.1f passingSmoothGuard(<=6)=%d"
          % (name, len(comps), px, mads_arr.min(), float(np.median(mads_arr)), int((mads_arr <= 6.0).sum())))
