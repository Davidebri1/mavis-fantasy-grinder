"""Seamless multi-revolution loop for wallpaper clips.

Method (recorded per clip in the manifest):
  1. uniform 2x speed-up (setpts=0.5*PTS) -> the scene's action now completes twice
     per pass; uniform time scaling preserves the first~last frame match, so the
     clip stays seamless.  Re-encoded x264 CRF 18, same resolution, CFR preserved.
  2. the sped-up clip is tiled 4x bit-exactly with the concat demuxer (-c copy),
     so the action occurs 4 x 2 = 8 times inside the runtime and the loop point
     is the clip's own seamless seam.  No crossfade, no motion spike.
"""
import json, os, subprocess, sys

DST = sys.argv[1]
PLAN = sys.argv[2]
TILES = 4
SPEED = 2.0
os.makedirs(DST, exist_ok=True)

def probe(path):
    p = subprocess.run(["ffprobe","-v","error","-print_format","json","-show_streams","-show_format",path],
                       capture_output=True, text=True)
    d = json.loads(p.stdout)
    v = next((s for s in d.get("streams",[]) if s.get("codec_type")=="video"), None)
    fmt = d.get("format",{})
    num, den = (v.get("avg_frame_rate") or "0/1").split("/")
    fps = float(num)/float(den) if float(den) else 0.0
    return {"w":int(v["width"]), "h":int(v["height"]), "fps":fps, "dur":float(fmt.get("duration") or 0)}

def build(item):
    src = item["file"]
    base = os.path.splitext(os.path.basename(src))[0]
    spd = os.path.join(DST, "_spd_" + base + ".mp4")
    dst = os.path.join(DST, base + ".mp4")
    lst = os.path.join(DST, "_list_" + base + ".txt")
    info = probe(src)
    c1 = ["ffmpeg","-nostdin","-v","error","-threads","2","-i",src,
          "-filter_complex","[0:v]setpts=%.4f*PTS[v]" % (1.0/SPEED),"-map","[v]","-an",
          "-c:v","libx264","-preset","medium","-crf","20","-maxrate","24M","-bufsize","48M","-pix_fmt","yuv420p",
          "-movflags","+faststart","-y",spd]
    p = subprocess.run(c1, capture_output=True, text=True)
    if p.returncode != 0:
        return {"ok":False, "err":"speed: "+p.stderr[-260:], "base":base}
    with open(lst, "w", encoding="utf-8") as f:
        for _ in range(TILES):
            f.write("file '%s'\n" % spd.replace("\\", "/"))
    c2 = ["ffmpeg","-nostdin","-v","error","-threads","2","-f","concat","-safe","0","-i",lst,
          "-c","copy","-movflags","+faststart","-y",dst]
    p = subprocess.run(c2, capture_output=True, text=True)
    if p.returncode != 0:
        return {"ok":False, "err":"tile: "+p.stderr[-260:], "base":base}
    j = probe(dst)
    return {"ok":True, "base":base, "source":item.get("source"), "name":item.get("name"),
            "prevSlug":item.get("prevSlug"), "prevFile":src, "dst":dst,
            "w":j["w"], "h":j["h"], "fps":round(j["fps"],3),
            "srcDurS":round(info["dur"],2), "durS":round(j["dur"],2),
            "speedFactor":SPEED, "tiles":TILES,
            "actionRevolutions":round(TILES*SPEED,1),
            "periodS":round(j["dur"]/TILES,3),
            "mb":round(os.path.getsize(dst)/1048576,1)}

if __name__ == "__main__":
    plan = json.load(open(PLAN, encoding="utf-8"))
    rows = []
    for item in plan:
        try:
            r = build(item)
        except Exception as e:
            r = {"ok":False, "err":"%s: %s" % (type(e).__name__, e)}
        rows.append(r)
        print(json.dumps({k:v for k,v in r.items() if k not in ("err",)})[:240], flush=True)
    tag = os.path.basename(PLAN).replace(".json","")
    outp = os.path.join(DST, "loop-build-%s.json" % tag)
    json.dump(rows, open(outp,"w",encoding="utf-8"), indent=1)
    print("WROTE", outp)
