
import os, subprocess, sys, json
RAW, OUT = sys.argv[1], sys.argv[2]
FLOOR = 1440
os.makedirs(OUT, exist_ok=True)
plan = json.load(open(sys.argv[3], encoding="utf-8"))
rows = []
for r in plan:
    if r["kind"] != "video": continue
    src = r["file"]; base = os.path.splitext(os.path.basename(src))[0]
    dst = os.path.join(OUT, base + ".mp4")
    j = json.loads(subprocess.run(["ffprobe","-v","error","-print_format","json","-show_streams","-show_format",src],
                   capture_output=True, text=True).stdout)
    v = next(s for s in j["streams"] if s["codec_type"]=="video")
    w, h = int(v["width"]), int(v["height"])
    short = min(w,h)
    if short >= FLOOR:
        cmd = ["ffmpeg","-nostdin","-v","error","-threads","2","-i",src,"-c","copy","-movflags","+faststart","-y",dst]
        note = "faststart remux, stream copied, no re-encode"
        up = False
    else:
        tw = 2560 if w >= h else FLOOR
        th = int(round(tw * h / w / 2.0) * 2)
        cmd = ["ffmpeg","-nostdin","-v","error","-threads","2","-i",src,
               "-vf",f"scale={tw}:{th}:flags=lanczos","-c:v","libx264","-preset","slow","-crf","18",
               "-pix_fmt","yuv420p","-movflags","+faststart","-y",dst]
        note = f"UPSCALED {w}x{h} -> {tw}x{th} (source short side {short} < {FLOOR})"
        up = True
    p = subprocess.run(cmd, capture_output=True, text=True)
    if p.returncode != 0:
        rows.append({"base": base, "ok": False, "err": p.stderr[-200:]}); print(base, "FAIL", p.stderr[-160:], flush=True); continue
    j2 = json.loads(subprocess.run(["ffprobe","-v","error","-print_format","json","-show_streams","-show_format",dst],
                    capture_output=True, text=True).stdout)
    v2 = next(s for s in j2["streams"] if s["codec_type"]=="video")
    rows.append({"base": base, "ok": True, "note": note, "upscaled": up,
                 "w": int(v2["width"]), "h": int(v2["height"]),
                 "mb": round(os.path.getsize(dst)/1048576,1), "dst": dst})
    print(base, json.dumps(rows[-1]), flush=True)
json.dump(rows, open(os.path.join(OUT,"video-prep.json"),"w",encoding="utf-8"), indent=1)
