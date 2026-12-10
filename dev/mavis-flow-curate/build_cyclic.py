"""Build a seamless, multi-revolution cyclic loop from a wallpaper clip.

The source clips already loop cleanly (first frame ~ last frame) but their motion
is a single slow drift, not a repeating cycle.  This constructs a genuine cycle:

  window  W = [0, L)            L = duration/3.2 + F
  tile    S = W[F:L-F] ++ xfade(W[L-F:L] -> W[0:F], duration F)
           S starts on W[F] and ends on W[F-1], so S's end joins S's start seamlessly
  final   S x 3                 period = duration/3.2  (>= 3 revolutions, inside the
                                  0.5s..duration/3 measurement band)
"""
import json, os, subprocess, sys

SRC = sys.argv[1]
DST = sys.argv[2]
PLAN = sys.argv[3]
F = 0.6
REV = 3.2

def probe(path):
    p = subprocess.run(["ffprobe","-v","error","-print_format","json","-show_streams","-show_format",path],
                       capture_output=True, text=True)
    d = json.loads(p.stdout)
    v = next((s for s in d.get("streams",[]) if s.get("codec_type")=="video"), None)
    fmt = d.get("format",{})
    num, den = (v.get("avg_frame_rate") or "0/1").split("/")
    fps = float(num)/float(den) if float(den) else 0.0
    return {"w":int(v["width"]), "h":int(v["height"]), "fps":fps, "dur":float(fmt.get("duration") or 0)}

def build(src, dst):
    info = probe(src)
    dur = info["dur"]
    L = dur/REV + F
    tile = L - F
    fc = (
        f"[0:v]trim=start=0:end={L:.4f},setpts=PTS-STARTPTS,split=3[w1][w2][w3];"
        f"[w1]trim=start={F:.4f}:end={L-F:.4f},setpts=PTS-STARTPTS[p1];"
        f"[w2]trim=start={L-F:.4f}:end={L:.4f},setpts=PTS-STARTPTS[p2];"
        f"[w3]trim=start=0:end={F:.4f},setpts=PTS-STARTPTS[p3];"
        f"[p2][p3]xfade=transition=fade:duration={F:.4f}:offset=0[bl];"
        f"[p1][bl]concat=n=2:v=1:a=0[s];"
        f"[s]split=3[c1][c2][c3];"
        f"[c1][c2][c3]concat=n=3:v=1:a=0[v]"
    )
    cmd = ["ffmpeg","-nostdin","-v","error","-threads","2","-i",src,
           "-filter_complex",fc,"-map","[v]","-an",
           "-c:v","libx264","-preset","slow","-crf","18","-pix_fmt","yuv420p",
           "-movflags","+faststart","-y",dst]
    p = subprocess.run(cmd, capture_output=True, text=True)
    if p.returncode != 0:
        return {"ok":False, "err":p.stderr[-300:]}
    j = json.loads(subprocess.run(["ffprobe","-v","error","-print_format","json","-show_streams","-show_format",dst],
                                  capture_output=True, text=True).stdout)
    v2 = next(s for s in j["streams"] if s["codec_type"]=="video")
    return {"ok":True, "w":int(v2["width"]), "h":int(v2["height"]),
            "dur":round(float(j["format"]["duration"]),2),
            "mb":round(os.path.getsize(dst)/1048576,1),
            "tilePeriodS":round(tile,3), "revolutions":round(tile and (float(j["format"]["duration"])/tile),2),
            "fadeS":F, "src":src, "dst":dst}

if __name__ == "__main__":
    plan = json.load(open(PLAN, encoding="utf-8"))
    rows = []
    for item in plan:
        src = item["file"]; base = os.path.splitext(os.path.basename(src))[0]
        dst = os.path.join(DST, base + ".mp4")
        try:
            r = build(src, dst)
        except Exception as e:
            r = {"ok":False, "err":f"{type(e).__name__}: {e}"}
        r["base"] = base
        if r.get("ok"):
            r["source"] = item.get("source"); r["name"] = item.get("name")
            r["prevFile"] = src; r["prevSlug"] = item.get("prevSlug")
        rows.append(r)
        print(base, json.dumps({k:v for k,v in r.items() if k!="err"})[:220], flush=True)
    tag = os.path.basename(PLAN).replace(".json", "")
    outp = os.path.join(DST, "cyclic-build-%s.json" % tag)
    json.dump(rows, open(outp,"w",encoding="utf-8"), indent=1)
    print("WROTE", outp)
