# Premium theme market: the catalogue that was missing

mavis, 2026-12-10. Every file here is in the worktree
`.worktrees/mavis-theme-market-catalog` on branch `feature/mavis-theme-market-catalog`.

## The symptom

Dave opened the glm533 build and saw **"The wallpapers could not be loaded."** with a *Try again*
button and no wallpapers at all. The market was empty. Seven of the nine hosted builds had the same
empty market; two had a market whose pictures never arrived.

## What the client actually needs

`lib/core/media/theme_cloud.dart` (`_parse`) reads `GET /api/themes` and keeps an entry only when
`id` and `video` are strings. An entry without a video is skipped, so a list in the wrong shape
parses to an empty list, and an empty list is exactly what the app reports as a load failure. The
client also says where the picture comes from:

    // The bucket theme's still is its video's own frame; no picture file.
    assetPath: '',
    videoPath: j['video'] as String,

So the market shows a frame of the video itself. There is no separate picture to fetch.

## The nine builds, before

| Build | `/api/themes` before | Why it failed |
|---|---|---|
| collider-build-argon-6420 | 200 JSON, 118 entries | the catalogue pointed at `pub-6263d41408f145baa5b058378744d787.r2.dev` paths that now 404: titles drew, pictures never arrived |
| collider-build-highlight-4193 | 200 JSON, 28 entries | the bucket listing: one entry per FILE (`name/url/size/kind/tags`). No `id`, no `video`, so every entry was skipped |
| collider-build-claude-20261020 | 200 JSON, 28 entries | same worker, same listing |
| collider-build-glm533 | 200 **text/html** (1,570 B site index) | no catalogue route at all: the request fell through to the app's own index page |
| collider-build-mavis-cloud | 200 **text/html** (1,725 B) | same |
| collider-build-mavis-6420 | 200 **text/html** (1,570 B) | same |
| collider-build-crouton-alpha | 200 **text/html** (1,570 B) | same |
| collider-build-source-main | 200 **text/html** (1,775 B) | same |
| collider-build-unified-7423 | 200 **text/html** (1,564 B) | same |

## The fix

One catalogue, built from the bucket listing the media worker publishes, in the shape the client
reads: `id`, `name`, `video`, `poster`, `tags`, `price`, `productId`, `tracks`. 14 themes
(tier-2: 3, tier-3: 7, tier-4: 4). Every url in it is the file as it was published.

Each build was given the route its own shape needed:

- **Seven static builds** (glm533, mavis-cloud, mavis-6420, crouton-alpha, source-main,
  unified-7423) and **ARGON**: the catalogue is a static file at `build/web/api/themes`, with a
  `_headers` rule so it answers as `application/json`. This is the same shape ARGON already used.
- **HIGHLIGHT and CLAUDE**: their Pages worker already answered `/api/themes`; the handler now
  returns the catalogue instead of the bucket listing. Everything else in that worker is untouched.
- **glm533 Workers** (`glm533flash-collider.ebridavid.workers.dev`): the worker forwarded every
  `/api/*` call to the engine, which has no `/api/themes`. The worker now answers the catalogue
  itself, in front of the key gate, because the catalogue is public market content and the engine's
  surface stays locked.

## The nine builds, after

Every build now answers `200 application/json` with the same 14 themes, all usable
(`id` + non-empty `video`), and every media url checked live before the catalogue was written.

| Build | `/api/themes` after | Market at 405 px |
|---|---|---|
| collider-build-argon-6420 | 200 application/json, 14 entries | opens, wallpapers render |
| collider-build-highlight-4193 | 200 application/json, 14 entries | opens, wallpapers render |
| collider-build-claude-20261020 | 200 application/json, 14 entries | opens, wallpapers render |
| collider-build-glm533 | 200 application/json, 14 entries | opens, wallpapers render |
| collider-build-mavis-cloud | 200 application/json, 14 entries | opens, wallpapers render |
| collider-build-mavis-6420 | 200 application/json, 14 entries | opens, wallpapers render |
| collider-build-crouton-alpha | 200 application/json, 14 entries | opens, wallpapers render |
| collider-build-source-main | 200 application/json, 14 entries | opens, wallpapers render |
| collider-build-unified-7423 | 200 application/json, 14 entries | opens, wallpapers render |
| glm533flash-collider.ebridavid.workers.dev | 200 application/json, 14 entries (public) | behind the key gate; the rest of the worker still answers 403 without the key |

## Resolution: nothing was reduced

No filter, crop, resize or re-encode was added anywhere. The catalogue points at the published
files; the still in the market is the video's own frame, so what the customer sees is that file's
own pixels. The videos are served by the media worker with range support (`206`), at their own
size and frame rate:

| Theme | Video | Resolution |
|---|---|---|
| alpenglow-mirror | 16,838,447 B | 2560×1440 @ 59.94 |
| drifting-through-the-pine-valley | 76,476,504 B | 3840×2160 @ 60 |
| neon-megalopolis-dusk | 45,087,562 B | 3840×2160 @ 60 |
| gokus-ultra-instinct | 66,189,047 B | 3840×2160 @ 60 |
| nightfall-in-the-gorge | 78,795,426 B | 3840×2160 @ 60 |
| one-lit-window | 84,061,990 B | 3840×2160 @ 60 |
| sunbeams-through-the-pines | 78,117,860 B | 3840×2160 @ 60 |
| waiting-for-the-comet | 23,100,586 B | 2560×1440 @ 60 |
| walking-through-the-bamboo | 70,119,431 B | 3840×2160 @ 60 |
| windows-on-a-winter-night | 73,299,976 B | 3840×2160 @ 60 |
| cat-on-the-windowsill | 52,709,763 B | 3840×2160 @ 60 |
| flaring-in-blue-flame | 65,153,208 B | 3840×2160 @ 60 |
| moonrise-over-the-milky-way | 35,859,239 B | 3840×2160 @ 60 |
| striding-down-the-red-alley | 38,772,515 B | 2560×1440 @ 60 |

### The one downgrade that exists in the pipeline (not added by this change)

The bucket also holds a JPEG per theme. Those were published at **1280×720** while their videos are
2560×1440 and 3840×2160. Full-resolution restores already exist on disk
(`mavis-market-poster-restore/`, matched to each video's own frame at 39.6–46.7 dB PSNR) but were
never published, and the media worker caches every object for a year under its own key
(`public, max-age=31536000, immutable`), so replacing the file alone would not change what the
edge serves. I did not touch the bucket: it is outside this change, and it could not have taken
effect without a deliberate cache purge. The market is unaffected either way, because it renders
the video's own frame. Publishing the restores is a one-line change to
`mavis-market-poster-restore/mavis_publish_market_posters.ps1` plus a purge, and is worth doing
as its own piece of work.

## Evidence: 405 px, before and after

Captured with Chromium at 405×874, 2× device pixel ratio, the market opened with
`?drawer=premium`. The app draws on a canvas, so the picture is the proof; the network log beside
it shows the wallpaper files arriving (`206`, full length).

- glm533 before: ![before](shots/before-glm533.png) — the error and the *Try again* button.
- glm533 after: ![after](shots/after-glm533.png) — the market, real wallpapers, $4.99.
- ARGON before: ![before](shots/before-argon-6420.png) — titles, no pictures.
- ARGON after: ![after](shots/after-argon-6420.png) — the market, real wallpapers.
- HIGHLIGHT before: ![before](shots/before-highlight-4193.png) — the error.
- HIGHLIGHT after: ![after](shots/after-highlight-4193.png) — the market.
- CLAUDE before: ![before](shots/before-claude-20261020.png) — the error.
- CLAUDE after: ![after](shots/after-claude-20261020.png) — the market.
- mavis-6420 before: ![before](shots/before-mavis-6420.png) — the error.
- mavis-6420 after: ![after](shots/after-mavis-6420.png) — the market.
- mavis-cloud before: ![before](shots/before-mavis-cloud.png) — the error.
- mavis-cloud after: ![after](shots/after-mavis-cloud.png) — the market.
- crouton-alpha before: ![before](shots/before-crouton-alpha.png) — the error.
- crouton-alpha after: ![after](shots/after-crouton-alpha.png) — the market.
- source-main before: ![before](shots/before-source-main.png) — the error.
- source-main after: ![after](shots/after-source-main.png) — the market.
- unified-7423 before: ![before](shots/before-unified-7423.png) — the error.
- unified-7423 after: ![after](shots/after-unified-7423.png) — the market.

## How it was verified

1. `/api/themes` on all nine builds: status, content type, size; the body parsed and every entry
   checked for `id` + a non-empty `video`.
2. Every video and every still url in the catalogue: `HEAD` → 200 with its byte length
   (`mavis-theme-catalog.report.json`).
3. Each build opened at 405×874 in Chromium with the market open: the screenshot plus the network
   log, so the wallpapers are proven to have arrived rather than just the UI having drawn.
4. No other endpoint changed. ARGON's `/api/models` is still 1,324 B, HIGHLIGHT's and CLAUDE's
   still 1,388 B; the seven static builds still answer the site index where they did before.

## Branches

| Repository | Branch | Pushed to |
|---|---|---|
| mavis-outlier (this repo) | `feature/mavis-theme-market-catalog` | `origin` (mavis-fantasy-grinder.git) |
| collider_flutter_OCT25_HIGHLIGHT_41923 | `feature/mavis-theme-market-catalog` | `origin` (collider-flutter-claude.git) |
| collider_flutter_CLAUDE_20261020 | `feature/mavis-theme-market-catalog` | `origin` (collider-flutter-claude.git), pushed as `feature/mavis-theme-market-catalog-claude-20261020` — the first branch name was already taken in that repository by HIGHLIGHT |
| collider_flutter_ARGON_6420 | `feature/mavis-theme-market-catalog` | `origin` (collider_flutter_ARGON_6420.git) |
| collider_crouton_alpha | `feature/mavis-theme-market-catalog` | `neworigin` (collider-crouton-alpha.git) |
| glm533flash-collider | `feature/mavis-theme-market-catalog` | `origin` (glm533flash-collider.git) |
| collider_unified_7423 | `feature/mavis-theme-market-catalog` | **not pushed**: the repository has no remote |
| collider-source-main | — | **no branch**: the folder has no `.git` |
| mavis-collider-6420 | — | **no branch**: the folder has no `.git` |
| mavis-flutter-app-cloud-workspace-2026-12-07/mavis | — | **no branch**: the folder has no `.git` |

For the three with no git or no remote: the deployed build is fixed and the catalogue and the
publishing script are in this repository's branch, so the change can be applied to those trees with
one command (`dev/tools/mavis_publish_theme_catalog.ps1`). The closest working alternative for
mavis-6420 and mavis-cloud is the deployed build itself, which carries the catalogue and opens.

## The tooling in this branch

`mavis-collider-theme-market-fix/`

| File | What it does |
|---|---|
| `mavis_build_theme_catalog.mjs` | builds the catalogue from the live bucket listing and checks every media url |
| `mavis-theme-catalog.json` | the catalogue (14 themes) |
| `mavis-theme-catalog.report.json` | what was checked, and what came back |
| `mavis_mirror_pages_build.mjs` | copies a live Pages build file for file (six builds exist only on the CDN) |
| `mavis_patch_pages_worker.mjs` | puts the catalogue into a Pages advanced-mode worker |
| `mavis_patch_glm533_worker.mjs` | puts the catalogue into the key-gated Collider worker, in front of the gate |
| `mavis_prepare_deploy.mjs` | stages every build for redeploy |
| `mavis_verify_market.cjs` | opens a build at 405 px, takes the picture, logs the network |
| `mavis_serve_mirror.mjs` | serves a mirrored build so it can be checked before it goes live |
| `mavis_patch_compare_page.mjs` | corrects the comparison page's notes and adds a market link per build |

## What else changed

The comparison page (`collider-build-compare`) said of mavis-6420: *"Its market has no theme
catalog: /api/themes returns the site index, so the market reports the load failure."* That is no
longer true, so the notes were corrected and every card got a direct link to its market. The page
embeds the live builds, so its frames show the fixed market by themselves.
