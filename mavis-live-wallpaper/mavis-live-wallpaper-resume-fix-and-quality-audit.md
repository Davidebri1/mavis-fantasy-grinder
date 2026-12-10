# Live wallpapers stopping — cause, fix, evidence, and the quality audit

Made by mavis, 2026-12-10.

## 1. The cause, in one line

The web live-wallpaper player asked its `<video>` to play **once**, swallowed the refusal and had **no resume path**, so once the browser took playback away (hidden tab, a media element reset after a DOM move, a refused first autoplay) the wallpaper was frozen on its poster for the rest of the session.

**The commit that introduced it: `ecfe647` — "v920l: restore multi-provider keys, fix gallery/mist/video/wording" (2026-10-30)**, in `Davidebri1/collider-source`.

It replaced the old player, which kept the `<video>` **attached to `document.body`** and copied its frames into the Flutter canvas, with a Flutter **platform view** (`HtmlElementView`) whose element is created inside the view factory. The rewrite also dropped the `?cors=1` cache entry the old player and the market ambient still use.

Before the rewrite the element was a child of the document and the browser's own decoder kept it alive. After it, the element lives and dies with the Flutter widget tree, and nothing re-asserts playback.

## 2. What was fixed

| Tree | File | Change |
| --- | --- | --- |
| collider-source main | `lib/features/theme/live_cover_video_web.dart` | Resume path: ask for playback again on `emptied`/`abort`/`pause`/`stalled`/`waiting`, when the tab becomes visible again (`visibilitychange`), when the window regains focus (`focus`/`pageshow`), and on the first touch (where a refused autoplay is granted). The view type comes from a counter instead of `identityHashCode` (an identity hash can repeat, and a view type cannot be registered twice). The element gets its own `?cors=1` cache entry again. |
| merged base | `lib/core/media/native_video_surface_web.dart` | The same resume path for the Premium Market's focused card and the gallery clip. A clip held on purpose (`playing: false`) stays held. |
| merged base | `lib/core/media/live_frames_web.dart` | The same resume path for the living wallpaper itself. A frame callback only fires while a new frame is presented, so a paused element stopped the chain for good. |

**No resolution, bitrate or frame rate was changed anywhere.** The same file is loaded, decoded at its own resolution, and painted with the same `object-fit`.

## 3. Branches

| Repo | Branch | Commit | Link |
| --- | --- | --- | --- |
| `Davidebri1/collider-source` | `fix/live-wallpaper-resume` | `9d4a359` | https://github.com/Davidebri1/collider-source/tree/fix/live-wallpaper-resume |
| `Davidebri1/collider_flutter-claude` (ARGON base) | `feat/live-wallpaper-resume` | `87903c4` | https://github.com/Davidebri1/collider_flutter-claude/tree/feat/live-wallpaper-resume |

Worktrees: `C:\Users\D\Documents\collider-source-Mimo\.worktrees\live-wallpaper-resume` and `C:\Users\D\Documents\collider_flutter_ARGON_8474\.worktrees\feat-live-wallpaper-resume`.

## 4. The evidence

Both builds are the same app; the fixed one is the same tree with the fix committed. Phone width, 405 x 874 at 2x, Chrome, driven by Playwright with its own browser so nothing else could move the page.

The test is what the browser does to a media element on its own: it takes playback away. `v.pause()`.

### collider-source main, before (`969c975`) and after (`9d4a359`)

| | before | after |
| --- | --- | --- |
| wallpaper running | playing, ct 3.26 | playing, ct 3.33 |
| the browser takes playback away | paused, ct frozen at 11.64 | playing again within 300 ms |
| +4 s | paused, ct 11.64 | playing, ct 5.22 |
| +10 s | paused, ct 11.64 | playing, ct 11.24 |
| wallpaper pixels after that (5 captures, 2 s apart) | **1 distinct frame — frozen** | **5 distinct frames — moving** |

The single repeated frame hash before the fix is `7a52c7a1f1dcec48409ee06b952b5819` for all five captures; after the fix every capture is a different hash.

### The merged base (closeout/base-8474) — the same defect is there

The Premium Market's three clips (ember_fall, nebula_bloom, low_tide) all stayed `paused: true` with their position frozen after the browser took playback away, and the captured region produced **1 distinct frame** across four captures.

**One-line answer: the defect did reach the merged base** — its home wallpaper goes through `LiveFrames` and its market and gallery clips through `NativeVideoSurface`, and neither asked the element to play again; both are fixed on `feat/live-wallpaper-resume`.

A full web rebuild of the merged base was not run: the machine's disks were down to 0.33 GB free (the F: volume the build normally uses is gone) and the build needs about 1.2 GB. The two changed files analyze clean, and the runtime defect above was proved against the merged base's existing build.

## 5. Quality-reduction audit — the wallpaper and live-wallpaper pipeline

Nothing below was changed. This is a reading of what the code and the scripts already do to the picture.

### collider-source main (`969c975`)

| # | What it is | Where | What it costs in quality |
| --- | --- | --- | --- |
| 1 | The wallpaper clip is cropped to fill the screen | `lib/features/theme/live_cover_video_web.dart:44` (`objectFit = 'cover'`) | The 16:9 clip loses the top and bottom on a 9:16 phone. No pixels are scaled away; the frame is cut. |
| 2 | The Premium Market ambient is drawn at quarter resolution | `lib/features/theme/premium_market_ambient_web.dart:186` (`var SCALE = 4`) and the shaders at `:193-209` | The ambient wallpaper is rendered on a canvas one quarter the CSS size — one sixteenth the pixels, one hundred and forty-fourth at 3x DPR — and scaled up. The softest picture in the app. |
| 3 | The 20 px ambient blur is run over quarter-resolution pixels | same file `:187` (`SIGMA = 20 / SCALE`), `:196-197`, `:205-206` | The Gaussian runs on 5 px samples, so detail is smeared once more than the CSS filter would. |
| 4 | The ambient is dimmed and re-contrasted | same file `:243-244` (`targetOp` 0.3 -> 0.7, `targetBr` 0.5 -> 1), `:276`, `:298`, `:306`, `:522`, `:562` (`blur(20px) brightness(0.5) contrast(1.2)`) | The wallpaper under the market is deliberately darkened to half brightness, pushed for contrast, and dimmed to 70% opacity. |
| 5 | A low-power WebGL context with no antialiasing | same file `:254` (`powerPreference: 'low-power'`, `antialias: false`) | The GPU is asked for the low-power path and edges are not smoothed. |
| 6 | The ambient clip is letterboxed | same file `:231` (`objectFit = 'contain'`) | The clip is fitted whole inside the 200vw x 200vh box: bars of background instead of a crop. |
| 7 | The premium-builder ambient tints the wallpaper | `lib/features/theme/theme_living_media.dart:165-181` (ColorFilter matrix 0.42 / 0.46 / 0.40 with +26 offsets, `layerOpacity 0.85`) | The wallpaper is dimmed to about 42% and desaturated wherever that ambient is on. |
| 8 | A still wallpaper is zoomed 4.5% and drifts | same file `:377` (`scale: 1.0 + 0.045 * t`) | The still is upscaled 4.5% and moved, so it is slightly soft and never truly static. |
| 9 | The poster under the wallpaper is a re-encoded first frame | `lib/core/media/first_frame_capture_web.dart:20` (at most 1080 px wide), `:28` (`image/jpeg`, 0.85) | The poster under the clip is a JPEG re-encode of frame 0, capped at 1080 px and 85% quality: smaller and softer than the clip it stands for. |
| 10 | Two poster tiers | `lib/core/media/theme_catalog.dart:213-220` (`posters/` vs the sibling still), `lib/features/theme/theme_living_media.dart:149` (`wallpaperStill` else `posterUrl`) | Full-bleed uses the sharp still; cards and strips use the roughly 720 px poster. |
| 11 | The wallpaper is blurred while the user types | `lib/main.dart:2375` (KeyboardDof, sigma up to 14) | The whole wallpaper behind the composer is blurred while typing. |
| 12 | The gallery strip has a blurred edge | `lib/features/wallpaper/widgets/windowless_theme_scroller.dart:353-354` (sigma 18) | The strip's ends are blurred into the background. |

### The merged base (`closeout/base-8474`)

| # | What it is | Where | What it costs in quality |
| --- | --- | --- | --- |
| 13 | **Every published wallpaper is re-encoded to the device spec** | `tools/mavis_theme_pipeline.py:44-49` (1080x2340, CRF 23, <=3800 kbps, <=6 s, yuv420p, medium preset) and `:148-181` (the ffmpeg command) | **The largest quality reduction in the project.** A 4K source is scaled to 1080x2340, cut to 6 seconds, and re-encoded at CRF 23 with a 3800 kbps ceiling, one stream, no audio. |
| 14 | A wide clip is cropped or blurred to fill the frame | same file `:148`, `:151` (crop to 1080x2340), `:153-157` (blur-fill, `gblur=sigma=40`) | A source more than twice away from the phone's ratio keeps its own picture in the middle and the rest of the frame is a blurred copy of itself — half the picture is a blurred duplicate. |
| 15 | The poster is frame 0 of the new video, resized | same file `:186-188` (810x1755, `-q:v 4`) | The poster is smaller than the frame it was taken from. |
| 16 | The second picture stream and the soundtrack are dropped | same file `:165` (`-map 0:<index>`), `:167` (`-an`) | A size win rather than a picture loss: the app never played the audio, and the extra stream was not shown. |
| 17 | Every frame is cropped before it is drawn | `lib/core/media/live_frames_web.dart:148`, `:227`, `:260-291` (`_cleanCropRatio`, `srcH`/`srcW`/`srcX`) | The bottom rows of every frame are cut away to hide green macroblock corruption: the picture loses up to the probed bad row. |
| 18 | A paused clip is blurred and dimmed | `lib/core/media/native_video_surface_web.dart:125` (`blur(22px) brightness(0.76)`), `:126` (`scale(1.06)`) | A paused wallpaper is blurred by 22 px and dimmed to 76% brightness. |
| 19 | Market cards sample the poster with the medium filter | `lib/features/theme/premium_theme_market_view.dart:754`, `:772`, `:853-854` (`FilterQuality.medium`) | The market posters are box-sampled instead of high-quality sampled. |
| 20 | Market cards are blurred while paused | same file `:776`, `:853` (`MediaBlur.apply(sigma: 18)`) | The card behind a pause is blurred by 18 px. |
| 21 | Gallery pictures use the medium filter | `lib/features/wallpaper/widgets/windowless_theme_scroller.dart:166`, `:193-198`, `:286`, `:324` | The gallery's wallpaper pictures are box-sampled. |
| 22 | The wallpaper drawer's picture uses the medium filter | `lib/features/drawers/wallpaper_drawer.dart:232` | Same. |
| 23 | The wallpaper stage picture defaults to the medium sampler | `lib/features/theme/theme_living_media.dart:75` (medium) against `:96` (high) | The picture the wallpaper stage draws defaults to the cheaper sampler. |
| 24 | The home wallpaper sits under the global media blur | `lib/main.dart:2085` (`MediaBlur.apply`), `lib/core/media/theme_blur_layer.dart:51-52` | A live blur over the wallpaper, switchable in Settings. |
| 25 | The stage fit is recomputed to the frame | `lib/features/theme/theme_living_media.dart:21`, `:32` (`adaptiveStageFit`) | A landscape clip is letterboxed inside the frame instead of being cropped. |
| 26 | File previews are downscaled | `tools/collider_thumbs.py:23` (`SIZE = 640`), `:73` (LANCZOS) | Previews are 640 px on the longest side. Not wallpaper, but the same media area. |
| 27 | A one-theme debug encode uses the same spec | `dev/debug_ff.py:19` | The same 6 s / 3800 kbps / CRF 23 spec, applied to a single clip. |

### The Workers and the CDN — clean

| | |
| --- | --- |
| What was checked | `dev/cf_themes/src/index.js` (the catalogue worker), `tools/cloudflare_worker.js` (the media edge), and in collider-source `server/worker/src/index.js`, `tool/worker/src/index.js`, `cloudflare/collider-keys-worker/src/index.js` |
| Result | **Clean.** None of them transform an image. There is no `width=`, no `height=`, no `/cdn-cgi/image/`, no resize, no format or quality parameter anywhere in them, and no ImageMagick or ffmpeg call in any of them. The workers list the bucket and forward the bytes as they are; the R2 `immutable` cache header changes how long the bytes live, not what they look like. |

### One-line summary

The one place the wallpaper picture is genuinely thrown away is the merged base's publish pipeline: every wallpaper is re-encoded to 1080x2340, cut to 6 s and capped at 3800 kbps, and a wide clip is half blurred fill. Everything else is a paint-time effect (crop, blur, dim, quarter-resolution ambient) that changes how the picture is shown rather than what was decoded.
