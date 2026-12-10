
"""Loop metrics for wallpaper clips.

For each clip we measure three things:
  1. seam discontinuity - how far the last frame sits from the first frame,
     compared with the clip's OWN visible change rate (a loop point that is
     quieter than one second of normal playback scores under 1.0).
  2. phase-correlation displacement between first and last frame.
  3. periodicity of the motion signal - autocorrelation peak gives the motion
     period, so revolutions = duration / period. A clip whose action completes
     several revolutions in its runtime scores a high periodicity strength.

Pure numpy + ffmpeg. No cv2, no scipy.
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
    if not fps: fps = float(v.get("r_frame_rate","0").split("/")[0]) or 0.0
    return {"w": int(v["width"]), "h": int(v["height"]), "fps": fps,
            "dur": float(fmt.get("duration") or 0), "bytes": int(fmt.get("size") or 0)}

def gray_frames(path, w=W, fps=FPS):
    info = probe(path)
    if not info or info["dur"] <= 0.05: return None, None
    ar = info["h"]/info["w"]
    h = max(2, int(round(w*ar/2.0))*2)
    cmd = ["ffmpeg","-nostdin","-v","error","-i",path,"-vf",f"fps={fps},scale={w}:{h},format=gray",
           "-threads","2","-f","rawvideo","-"]
    buf = subprocess.run(cmd, capture_output=True).stdout
    fs = h*w
    k = len(buf)//fs
    if k < 3: return None, info
    arr = np.frombuffer(buf[:k*fs], np.uint8).reshape(k,h,w).astype(np.float32)
    return arr, info

def mad(a,b): return float(np.mean(np.abs(a-b)))

def phase_shift(a, b, max_shift=12):
    """Best (dx,dy) integer shift of b onto a and the normalised score there."""
    best = (-2.0, 0, 0)
    H,Wd = a.shape
    a0 = a - a.mean(); b0 = b - b.mean()
    na = np.sqrt((a0*a0).sum()) or 1.0
    for dy in range(-max_shift, max_shift+1):
        for dx in range(-max_shift, max_shift+1):
            bs = b0[max(0,dy):H+min(0,dy), max(0,dx):Wd+min(0,dx)]
            as_ = a0[max(0,-dy):H+min(0,-dy), max(0,-dx):Wd+min(0,-dx)]
            if bs.size == 0 or bs.size != as_.size: continue
            nb = np.sqrt((bs*bs).sum()) or 1.0
            sc = float((as_*bs).sum())/(na*nb)
            if sc > best[0]: best = (sc, dx, dy)
    return best

def metrics(path):
    frames, info = gray_frames(path)
    if frames is None: return {"error":"no frames"}
    n = len(frames)
    d = np.array([mad(frames[i], frames[i+1]) for i in range(n-1)])
    dur = info["dur"] or (n-1)/FPS
    # reference: change over ~1 second
    gap = max(1, int(round(FPS)))
    ref = float(d.mean()) if len(d) else 0.0
    ref_per_sec = float(d.sum()/max(1,(n-1)/FPS))
    # seam
    first, last = frames[0], frames[-1]
    seam_mad = mad(first, last)
    sc, dx, dy = phase_shift(first, last)
    # periodicity of the motion signal
    x = d - d.mean()
    nfft = 1
    while nfft < len(x)*2: nfft *= 2
    F = np.fft.rfft(x, nfft)
    ac = np.fft.irfft(F*np.conj(F), nfft)[:len(x)]
    if ac[0] > 0: ac = ac/ac[0]
    min_lag = max(2, int(FPS*0.8))       # period >= 0.8s
    max_lag = int(min(len(ac)-1, FPS*max(2.0, dur/2.0)))
    period_lag, strength = None, 0.0
    if max_lag > min_lag:
        seg = ac[min_lag:max_lag+1]
        if len(seg):
            i = int(np.argmax(seg)); period_lag = min_lag+i; strength = float(seg[i])
    revs = None
    if period_lag and period_lag > 0:
        period_s = period_lag/FPS
        revs = round(dur/period_s, 2)
    ratio = None
    if ref_per_sec > 0.05:
        ratio = round(seam_mad/ref_per_sec, 2)
    return {
        "w": info["w"], "h": info["h"], "fps": round(info["fps"],3), "dur": round(dur,2),
        "mb": round(info["bytes"]/1048576,1),
        "seam_mad": round(seam_mad,3),
        "ref_mad_per_sec": round(ref_per_sec,3),
        "seam_ratio": ratio,
        "phase_score": round(sc,4), "phase_dx": dx, "phase_dy": dy,
        "motion_mean": round(float(d.mean()),3),
        "motion_period_s": None if not period_lag else round(period_lag/FPS,3),
        "periodicity_strength": round(strength,3),
        "revolutions": revs,
        "frames_sampled": n,
    }

if __name__ == "__main__":
    raw = sys.argv[1]; outp = sys.argv[2]
    files = sorted(os.path.join(raw,f) for f in os.listdir(raw) if f.lower().endswith(".mp4"))
    res = {}
    import concurrent.futures as cf
    def one(f):
        try: return os.path.basename(f), metrics(f)
        except Exception as e: return os.path.basename(f), {"error": f"{type(e).__name__}: {e}"}
    with cf.ThreadPoolExecutor(max_workers=1) as ex:
        for name, m in ex.map(one, files):
            res[name] = m
            print(name, json.dumps(m), flush=True)
    json.dump(res, open(outp,"w",encoding="utf-8"), indent=1)
    print("WROTE", outp)
