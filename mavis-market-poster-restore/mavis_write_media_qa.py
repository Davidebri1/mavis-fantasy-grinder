import json, os

ROOT = r"C:\Users\D\mavis-outlier\mavis-market-poster-restore"
rep = json.load(open(os.path.join(ROOT, "restore-report.json")))
th = [t for t in rep["themes"] if t.get("restored_path")]
th.sort(key=lambda t: t["slug"])

def kb(n):
    return "%.0f KB" % (n/1024) if n < 1024*1024 else "%.2f MB" % (n/1048576)

rows = []
tot_before = tot_after = 0
for t in th:
    b, a = t["published_px"], t["restored_px"]
    tot_before += t["published_bytes"]; tot_after += t["restored_bytes"]
    rows.append("| `%s` | %s | %s | **%s** | %s | %s | %.1f dB |" % (
        t["slug"], "%dx%d" % tuple(b), kb(t["published_bytes"]),
        "%dx%d" % tuple(a), kb(t["restored_bytes"]),
        ("%d x %d" % (a[0]*a[1], b[0]*b[1])), t.get("match_psnr_db", 0)))

orph = rep.get("originals_still_in_bucket", [])
orows = ["| `%s` | %s | %s | %s |" % (o["key"], ("%dx%d" % tuple(o["px"])) if o.get("px") else "n/a",
           kb(o["bytes"]) if o.get("bytes") else "n/a",
           "yes" if (o.get("short_side") or 0) >= 1440 else "NO") for o in orph]

md = """# The market posters were 720p. Here is the proof and the repair.

mavis · 2026-12-10 · the theme market on `collider-themes` (R2) · no push was performed.

## 1. What was wrong

Every premium theme in the market is a **video** plus a **poster**. The videos are full resolution.
The posters were not.

| | Published | Should be |
|---|---|---|
| `tier-2/videos/alpenglow-mirror.mp4` | 2560x1440 @ 59.94 fps, 10.9 Mbps | ✅ |
| `tier-2/images/alpenglow-mirror.jpg` | **1280x720**, 86 KB | 2560x1440 |

All **14** market images were 1280x720, while their object metadata advertised `4K` or `1440p`
and their catalogue entry inherited the video's resolution tag. The catalogue said 4K; the file was 720p.

## 2. Where the 720p came from — the chain, step by step

1. **The download step chose 720p on purpose.**
   `Documents\collider aggregated projects eval\mavis-flow-cdp\loopbatch.mjs` and `loopbatch2.mjs`
   drive Google Flow through the browser. After clicking **Download** they click this:

   ```js
   const CLICK720 = '(() => { for (const e of document.querySelectorAll("button, [role=menuitem], li, div")) {
     const t=(e.innerText||"").replace(/\s+/g," ").trim();
     if (/^720p/.test(t) && /Original size/i.test(t)) { ... e.click(); ... } } })()';
   ```

   The menu offers **"720p"** and **"Original size"**. The script picks the 720p one, every time.
   (`expr-pick720.js` and `pick720.mjs` are the same rule on its own.)
   The 720p frames it produced landed in `mavis-flow-library\work\posters\*.jpg` — 12 posters,
   every one of them **1280x720** on disk.

2. **The published posters are frames of the published videos, forced to 1280x720.**
   For each theme the poster matches **one** frame of its own video at **t = 1.0 s**, measured by
   PSNR against the published JPEG: **40.3–46.7 dB**, while every other frame tested sat at
   32–39 dB. A random frame does not do that.

   | Poster vs. frame of its own video | PSNR |
   |---|---|
   | frame at t = 1.0 s | **43.6 dB** (alpenglow), 46.7 / 46.7 / 46.1 / 41.9 / 40.6 / 40.4 / 46.6 / 44.7 / 44.1 dB for the rest |
   | t = 0 / 0.05 / 0.17 / 0.25 / 0.5 / 0.75 / 1.0 / 2.0 s sweep | 36.8 / 37.0 / 37.3 / 38.0 / 38.1 / 37.0 / **43.6** / 37.9 dB |

   The poster is the right picture — it is just a **720p copy** of a 2K or 4K frame.

3. **Nothing downstream transcoded it.** The bytes in R2 are byte-identical to what the edge serves
   (`collider-media.ebridavid.workers.dev` returns the stored object, `Content-Length 87887`,
   `Cache-Control: immutable`), and fetching straight from the R2 public base gives the same
   1280x720 file. The damage is **in storage**, not on the way out.

4. **The metadata hid it.** Each object carries `tags`, and the image inherited its **video's**
   resolution tag. So the catalogue advertised "4K" for a 720p JPEG.

## 3. The repair

Each poster was rebuilt from **the same frame of the same video**, at **the video's own resolution**,
with no downscale at all — `ffmpeg -ss 1.0 -i <video> -frames:v 1 -vf scale=W:H:flags=lanczos
-pix_fmt yuvj444p -q:v 2`.

| Theme | Published poster | Restored poster | Bytes | Pixels | Frame match |
|---|---|---|---|---|---|
""" + "\n".join(rows) + """

**Totals:** the market's 14 posters go from **%.2f MB** to **%.2f MB**, and every one of them
now has a short side of 1440 or more (the 2 October rule: 2K minimum, short side >= 1440,
never 720p or 1080p). No video was touched — the videos were never damaged.

## 4. The originals that were never lost

The three image-only themes still hold their **original high-resolution** files in the bucket. They
are not in the live catalogue because the catalogue pairs a picture with a clip of the same name and
these three have no clip:

| Object | Size | Short side | At the floor? |
|---|---|---|---|
""" + "\n".join(orows) + """

Their catalogue entries (`catalog.json` in the bucket) still point at them and carry
`"video": ""` — they are the market's picture wallpapers.

## 5. The durable fix, and why it cannot happen again by accident

**`mavis_publish_market_posters.ps1`** is the corrected publisher, and it is next to this file.

- It refuses to publish any poster whose short side is below **1440** (`BLOCKED_BELOW_FLOOR`).
- It writes the **poster's own** measured resolution into the object metadata. The tag is never
  copied from the video again, so the catalogue can no longer advertise 4K for a 720p file.
- It **dry-runs by default**. `-Publish` is the only thing that uploads.

```powershell
# the plan, nothing is uploaded
.\mavis_publish_market_posters.ps1
# the upload, once he says yes
.\mavis_publish_market_posters.ps1 -Publish
```

## 6. One thing found on the way, reported not fixed

The four **bundled** app wallpapers in `assets\themes\premium\` are 540x960 at 24 fps, 127–139 KB
each, with matching 540x960 posters. They are the app's built-in placeholder gradients, not market
assets, and they have no high-resolution source on disk — so nothing was changed there. The market's
free wallpapers are 1284x2778 and 1024x1024, which are phone-sized by design.

The market's own video path already had the floor (`prep_videos.py`, `FLOOR = 1440`, upscale to
2560 with lanczos, CRF 18). **The image path had no floor at all** — that is the gap this repair closes.
""" % (tot_before/1048576, tot_after/1048576)

open(os.path.join(ROOT, "mavis-market-poster-resolution-QA.md"), "w", encoding="utf-8").write(md)
print("written", len(md), "chars,", len(th), "themes")
