"""Detect ISOLATED speck-sized outliers in the three image sources (dry run).

A candidate must be: brighter than the median of its 8 neighbours by >= MIN_DELTA
grey levels, a local max in its 3x3, part of a connected component of <= MAX_PX
pixels, and sitting in a smooth neighbourhood (small ring MAD) so that filling
it with the ring median cannot flatten real structure.
"""
import numpy as np
from PIL import Image
import os

BASE = r"C:\Users\D\mavis-outlier\dev\mavis-flow-curate\raw"
MIN_DELTA = 22
MAX_PX = 8
RING_MAD_MAX = 6.0

def neighbours_median(gray):
    p = np.pad(gray, 1, mode="edge")
    stack = []
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            if dy == 0 and dx == 0:
                continue
            stack.append(p[1+dy:1+dy+gray.shape[0], 1+dx:1+dx+gray.shape[1]])
    return np.median(np.stack(stack, axis=0), axis=0)

def local_max_mask(gray):
    p = np.pad(gray, 1, mode="edge")
    mx = np.full(gray.shape, -1e9)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            w = p[1+dy:1+dy+gray.shape[0], 1+dx:1+dx+gray.shape[1]]
            mx = np.maximum(mx, w)
    return gray >= mx

def components(mask):
    H, W = mask.shape
    seen = np.zeros_like(mask, dtype=bool)
    out = []
    for y in range(H):
        for x in range(W):
            if not mask[y, x] or seen[y, x]:
                continue
            stack = [(y, x)]
            seen[y, x] = True
            comp = []
            while stack:
                cy, cx = stack.pop()
                comp.append((cy, cx))
                for dy in (-1, 0, 1):
                    for dx in (-1, 0, 1):
                        ny, nx = cy+dy, cx+dx
                        if 0 <= ny < H and 0 <= nx < W and mask[ny, nx] and not seen[ny, nx]:
                            seen[ny, nx] = True
                            stack.append((ny, nx))
            out.append(comp)
    return out

for name in ["milford_2K_1440x2560.png", "hoh_2K_1440x2560.png", "menorca_2K_1440x2560.png"]:
    path = os.path.join(BASE, name)
    rgb = np.asarray(Image.open(path).convert("RGB")).astype(np.float64)
    gray = rgb.mean(axis=2)
    med = neighbours_median(gray)
    delta = gray - med
    cand = (delta >= MIN_DELTA) & local_max_mask(gray)
    comps = [c for c in components(cand) if len(c) <= MAX_PX]
    print("==", name, "candidates(speck-sized):", len(comps))
    scored = []
    for c in comps:
        ys = [p[0] for p in c]; xs = [p[1] for p in c]
        y0, y1 = max(0, min(ys)-3), min(gray.shape[0], max(ys)+4)
        x0, x1 = max(0, min(xs)-3), min(gray.shape[1], max(xs)+4)
        ring = gray[y0:y1, x0:x1].copy()
        for (yy, xx) in c:
            ring[yy-y0, xx-x0] = np.nan
        ring_vals = ring[~np.isnan(ring)]
        mad = float(np.median(np.abs(ring_vals - np.median(ring_vals))))
        d = float(np.mean(delta[ys, xs]))
        scored.append((len(c), round(d, 1), round(mad, 2), (int(np.mean(xs)), int(np.mean(ys)))))
    scored.sort(key=lambda t: (-t[1], t[0]))
    for s in scored[:12]:
        print("   px=%-3s delta=%-6s ringMAD=%-6s at%s" % s)
    print("   total pixels in candidates:", sum(s[0] for s in scored))
