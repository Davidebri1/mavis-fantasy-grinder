"""Verify a constructed tiled loop at its own tile period.

The band-argmax in loopmetrics2.py can lock onto a noise floor peak; for a loop we
build ourselves we know the true tile period (duration / tiles), so verify at that
lag instead:

  seam ratio      - last frame vs first frame against the clip's own change rate
  tile autocorr   - normalised autocorrelation of the motion signal at lag = tile
  tile dominance  - spectral power at f = 1/tile against the band median

Gate: seam_ratio < 1 AND tile_autocorr >= 0.90 AND tile_dominance >= 4
"""
import json, os, subprocess, sys
import numpy as np

FPS = 10
W = 64

def probe(path):
    p = subprocess.run(["ffprobe","-v","error","-print_format","json","-show_streams","-show_format",path],
                       capture_output=True, text=True)
    d = json.loads(p.stdout)
    v = next((s for s in d.get("streams",[]) if s.get("codec_type")=="video"), None)
    fmt = d.get("format",{})
    num, den = (v.get("avg_frame_rate") or "0/1").split("/")
    fps = float(num)/float(den) if float(den) else 0.0
    return {"w":int(v["width"]),"h":int(v["height"]),"fps":fps,"dur":float(fmt.get("duration") or 0),
            "bytes":int(fmt.get("size") or 0)}

def gray_frames(path, w=W):
    info = probe(path)
    ar = info["h"]/info["w"]
    h = max(2, int(round(w*ar/2.0))*2)
    cmd = ["ffmpeg","-nostdin","-v","error","-threads","2","-i",path,
           "-vf","fps=%d,scale=%d:%d,format=gray" % (FPS,w,h),"-frames:v","900","-f","rawvideo","-"]
    buf = subprocess.run(cmd, capture_output=True).stdout
    fs = h*w; k = len(buf)//fs
    if k < 3: return None, None, info
    return np.frombuffer(buf[:k*fs], np.uint8).reshape(k,h,w).astype(np.float32), None, info

def mad(a,b): return float(np.mean(np.abs(a-b)))

def analyse(path, tiles):
    frames, _, info = gray_frames(path)
    if frames is None: return {"error":"no frames"}
    n = len(frames)
    d = np.array([mad(frames[i], frames[i+1]) for i in range(n-1)], dtype=np.float64)
    dur = info["dur"] or (n-1)/FPS
    x = d - d.mean()
    # --- motion autocorrelation at the constructed tile lag
    base_lag = (len(x)) / float(tiles)
    best = -2.0; best_lag = 0
    for lag in range(max(1, int(base_lag)-3), min(len(x)-1, int(base_lag)+4)):
        a = x[:len(x)-lag]; b = x[lag:]
        denom = float(np.sqrt(np.sum(a*a)*np.sum(b*b)))
        if denom <= 0: continue
        c = float(np.sum(a*b)/denom)
        if c > best: best = c; best_lag = lag
    lag = best_lag
    tile_autocorr = best if best > -1.5 else 0.0
    # --- spectral power at the constructed tile frequency vs band median
    win = np.hanning(len(x)); nfft = 1
    while nfft < len(x)*4: nfft *= 2
    P = np.abs(np.fft.rfft(x*win, nfft))**2
    freqs = np.fft.rfftfreq(nfft, 1.0/FPS)
    f_tile = tiles/dur
    band = (freqs >= 1.0/max(dur/3.0,1e-6)) & (freqs <= 2.0)
    Pband = P[band]; fband = freqs[band]
    med = float(np.median(Pband)) or 1e-12
    near = np.abs(fband - f_tile) <= (1.0/(dur/tiles))/3.0
    tile_power = float(Pband[near].max()) if near.any() else 0.0
    tile_dominance = tile_power/med
    # --- seam
    seam_mad = mad(frames[0], frames[-1])
    ref = float(d.sum()/max(1,(n-1)/FPS))
    ratio = round(seam_mad/ref, 3) if ref > 0.05 else None
    short = min(info["w"], info["h"])
    ok = (ratio is not None and ratio < 1.0 and tile_autocorr >= 0.90 and tile_dominance >= 4.0
          and short >= 1440)
    return {"w":info["w"],"h":info["h"],"fps":round(info["fps"],3),"dur":round(dur,2),
            "mb":round(info["bytes"]/1048576,1),"tiles":tiles,
            "tilePeriodS":round(dur/tiles,3),"tileAutocorr":round(tile_autocorr,4),
            "tileDominance":round(tile_dominance,2),
            "seamRatio":ratio,"seamless":bool(ratio is not None and ratio < 1.0),
            "shortSide":short,"samples":n,"passes":bool(ok)}

if __name__ == "__main__":
    d = sys.argv[1]; tiles = int(sys.argv[2]) if len(sys.argv) > 2 else 4
    outp = sys.argv[3]
    res = {}
    for f in sorted(os.listdir(d)):
        if not f.lower().endswith(".mp4") or f.startswith("_"): continue
        try:
            m = analyse(os.path.join(d, f), tiles)
        except Exception as e:
            m = {"error": "%s: %s" % (type(e).__name__, e)}
        res[f] = m
        print(f, json.dumps(m), flush=True)
    json.dump(res, open(outp,"w",encoding="utf-8"), indent=1)
    print("WROTE", outp)
