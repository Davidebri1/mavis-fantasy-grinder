# QA - the comparison page: every build fills its phone frame

Made by mavis, 2026-12-10. Page: <https://collider-build-compare.pages.dev/>
Worktree: `C:\Users\D\mavis-outlier\.worktrees\feature\mavis-collider-pages-deploy`
Branch: `feature/mavis-collider-pages-deploy` (commit 75526ee)

## The report

> in the side by side, 6420 isnt filing te screen. simply fix this. each project should be fully shown on a phone screen.

## What was wrong, one line per defect

| # | Symptom | Cause | Change | Before | After |
| --- | --- | --- | --- | --- | --- |
| 1 | The page scrolled sideways on a phone and every frame lost its right-hand edge | The card was a fixed `max-width: 405px` inside a body with 14px padding and the grid column was `minmax(405px, 1fr)`, so the card was 405px wide inside a 377px column - the document scrolled to 436px and the frame ran off the right of the screen | The grid column is `minmax(min(405px, 100%), 1fr)`, the card is `max-width: 460px`, the body has no side padding below 520px and the frame is fluid | all-nine sheet | all-nine sheet |
| 2 | Each build was cropped by about 39px on the right inside its own frame | `.phone` was 405px wide with an 8px border (`box-sizing: border-box`, so a 389px content box) and the iframe inside it was a hard 405px, so 16px of the app was clipped by the frame and a further 23px by the viewport | The frame is fluid with `aspect-ratio: 405 / 874` and the iframe is `position:absolute; inset:0` - the iframe is exactly the frame's inner box | all-nine sheet | all-nine sheet |
| 3 | The app was laid out for a 405x780 box, which is not a phone shape | The frame was a hard `height: 780px` | The frame is 405x874, the iPhone 16 Pro logical box | all-nine sheet | all-nine sheet |
| 4 | **6420 rendered small, in the upper part of the frame, with empty space around it** | Both 6420 builds draw their own device body: `device_preview` 3.0.0 with `DevicePresets.iPhone16Pro` - a 402x874 screen inside a 436x908 body with a 17px bezel. The package scales that body to fit whatever host box it is given and never upscales past 1.0, so in a 405x780 host the body came out at 0.85 and the app sat in a letterboxed mock, with the app's screen only 82% of the frame's width | Those two frames give the app a 470x940 host box, which is large enough for the package to draw the body at exactly 1.0, and the frame crops the body away - the phone screen itself fills the frame at native resolution. Nothing is scaled down, stretched or blurred | mavis-6420-frame-before.png | mavis-6420-frame-after.png |

All nine before: ![all nine before](shots/compare-2026-12-10/mavis-compare-frames-before.png)

All nine after, captured from the deployed page: ![all nine after](shots/compare-2026-12-10/mavis-compare-frames-after.png)

6420 before: ![6420 before](shots/compare-2026-12-10/mavis-6420-frame-before.png)

6420 after: ![6420 after](shots/compare-2026-12-10/mavis-6420-frame-after.png)

ARGON 6420 before: ![argon before](shots/compare-2026-12-10/argon-6420-frame-before.png)

ARGON 6420 after: ![argon after](shots/compare-2026-12-10/argon-6420-frame-after.png)

## The wallpaper failure, in one line

The 6420 build has no baked theme catalog, so `GET {origin}/api/themes` returns the site's own `index.html` instead of JSON, the market's parser gets HTML, drops every entry and reports **"The wallpapers could not be loaded."** - a catalog/backend fault in that build, separate from the framing, and left alone here.

(Checked on the deployed site: `https://collider-build-mavis-6420.pages.dev/api/themes` returns 1568 bytes of the Flutter `index.html`. The builds that do carry a catalog - ARGON 6420 (120,707 bytes), 4193 HIGHLIGHT and CLAUDE 20261020 (6,840 bytes each) - return real JSON.)

## How it was verified

- Chrome, a real phone profile: 405x874 CSS, device scale factor 2, touch, iPhone user agent.
- The deployed page, not a local copy: `https://collider-build-compare.pages.dev/`.
- Measured on the deployed page: `document.documentElement.clientWidth` = 405 and `scrollWidth` = 405 - the sideways scroll is gone; the phone frame measures 405x874 at x=0..405; the iframe measures 405x874 - the same box as the frame, so nothing is cropped.
- Alignment of the two device-preview frames measured from pixels: the home indicator's centre sits at 202.8 CSS px in a frame whose centre is 202.5, so the phone screen is centred to within 0.3px; the app is drawn at the package's own 1.0, not a downscale.
- The nine hosted URLs are unchanged and the page contains no localhost link (0 matches for "localhost" in the deployed HTML).
- Full-page capture of the deployed page: ![deployed page](shots/compare-2026-12-10/mavis-compare-page-after-full.png)

## Files

- `mavis-collider-builds-comparison/index.html` - the page.
- Deployment: Cloudflare Pages project `collider-build-compare`, production branch `main`, deployment `6a237595`.
