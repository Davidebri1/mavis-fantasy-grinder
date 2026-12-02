
"""Loop metrics v2 - spectral periodicity + seam.

Periodicity is measured from the power spectrum of the per-frame motion signal.
A clip shows CYCLIC motion when the spectrum has a dominant peak (not at DC,
not at the lowest representable frequency) and that frequency completes several
revolutions inside the runtime. A peak at the floor frequency means NO cycle -
the signal merely drifts.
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
    if v is None: return None
    fmt = d.get("format",{})
    num, den = (v.get("avg_frame_rate") or "0/1").split("/")
    try: fps = float(num)/float(den)
    except Exception: fps = 0.0
    if not fps: fps = float((v.get("r_frame_rate") or "0/1").split("/")[0])
    return {"w": int(v["width"]), "h": int(v["height"]), "fps": fps,
            "dur": float(fmt.get("duration") or 0), "bytes": int(fmt.get("size") or 0)}

def gray_frames(path, w=W, fps=FPS):
    info = probe(path)
    if not info or info["dur"] <= 0.05: return None, None
    ar = info["h"]/info["w"]
    h = max(2, int(round(w*ar/2.0))*2)
    cmd = ["ffmpeg","-nostdin","-v","error","-threads","2","-i",path,
           "-vf",f"fps={fps},scale={w}:{h},format=gray","-frames:v","600","-f","rawvideo","-"]
    buf = subprocess.run(cmd, capture_output=True).stdout
    fs = h*w; k = len(buf)//fs
    if k < 3: return None, info
    arr = np.frombuffer(buf[:k*fs], np.uint8).reshape(k,h,w).astype(np.float32)
    return arr, info

def mad(a,b): return float(np.mean(np.abs(a-b)))

def phase_shift(a, b, ms=12):
    best = (-2.0, 0, 0)
    H,Wd = a.shape
    a0 = a - a.mean(); b0 = b - b.mean()
    na = np.sqrt((a0*a0).sum()) or 1.0
    for dy in range(-ms, ms+1):
        for dx in range(-ms, ms+1):
            bs = b0[max(0,dy):H+min(0,dy), max(0,dx):Wd+min(0,dx)]
            as_ = a0[max(0,-dy):H+min(0,-dy), max(0,-dx):Wd+min(0,-dx)]
            if bs.size == 0 or bs.size != as_.size: continue
            nb = np.sqrt((bs*bs).sum()) or 1.0
            sc = float((as_*bs).sum())/(na*nb)
            if sc > best[0]: best = (sc, dx, dy)
    return best

def analyse(path):
    frames, info = gray_frames(path)
    if frames is None: return {"error":"no frames"}
    n = len(frames)
    d = np.array([mad(frames[i], frames[i+1]) for i in range(n-1)], dtype=np.float64)
    dur = info["dur"] or (n-1)/FPS
    x = d - d.mean()
    win = np.hanning(len(x))
    nfft = 1
    while nfft < len(x)*4: nfft *= 2
    P = np.abs(np.fft.rfft(x*win, nfft))**2
    freqs = np.fft.rfftfreq(nfft, 1.0/FPS)
    band = (freqs >= 1.0/max(dur/3.0,1e-6)) & (freqs <= 2.0)   # periods 0.5s .. dur/3 (>=3 revolutions)
    if band.sum() < 3:
        return {"error":"clip too short for periodicity"}
    Pband = P[band]; fband = freqs[band]
    i = int(np.argmax(Pband))
    f_peak = float(fband[i])
    revs = round(dur*f_peak, 2)
    tot = float(Pband.sum()) or 1.0
    rel = float(Pband[i]/tot)
    med = float(np.median(Pband)) or 1e-12
    dominance = float(Pband[i]/med)
    period_s = round(1.0/f_peak, 3) if f_peak > 0 else None
    # seam
    first, last = frames[0], frames[-1]
    seam_mad = mad(first, last)
    ref_per_sec = float(d.sum()/max(1,(n-1)/FPS))
    ratio = round(seam_mad/ref_per_sec, 2) if ref_per_sec > 0.05 else None
    sc, dx, dy = phase_shift(first, last)
    # verdict
    cyclic = bool(revs >= 3.0 and rel >= 0.10 and dominance >= 4.0)
    seamless = bool(ratio is not None and ratio < 1.0)
    return {
        "w": info["w"], "h": info["h"], "fps": round(info["fps"],3), "dur": round(dur,2),
        "mb": round(info["bytes"]/1048576,1),
        "seam_mad": round(seam_mad,3), "ref_mad_per_sec": round(ref_per_sec,3),
        "seam_ratio": ratio, "seamless": seamless,
        "phase_score": round(sc,4), "phase_dx": dx, "phase_dy": dy,
        "motion_mean": round(float(d.mean()),3),
        "cycle_period_s": period_s,
        "revolutions_credible": (revs if (rel >= 0.10 and dominance >= 4.0) else None),
        "revolutions_candidate": revs,
        "spectral_rel_power": round(rel,4), "spectral_dominance": round(dominance,2),
        "cycle_revolutions_min": 3, "cycle_band": "period 0.5s..dur/3",
        "cyclic": cyclic,
        "needs_model_loop": (not cyclic),
        "samples": n,
    }

if __name__ == "__main__":
    raw, outp = sys.argv[1], sys.argv[2]
    files = sorted(os.path.join(raw,f) for f in os.listdir(raw) if f.lower().endswith(".mp4"))
    res = {}
    for f in files:
        try: m = analyse(f)
        except Exception as e: m = {"error": f"{type(e).__name__}: {e}"}
        res[os.path.basename(f)] = m
        print(os.path.basename(f), json.dumps(m), flush=True)
    json.dump(res, open(outp,"w",encoding="utf-8"), indent=1)
    print("WROTE", outp)
