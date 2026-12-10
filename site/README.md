# dreamtop — teaser site

A single-page, self-contained static teaser for the **dreamtop** brand. No
framework, no runtime dependency, no server-side anything: `dist/` is plain
HTML + CSS + JS + fonts + icons, ready for Cloudflare Pages.

## Layout

```
site/
  build.mjs            # the build (zero npm dependencies, plain Node)
  src/                 # source
    index.html         # template; tokens {{CSS}} {{JS}} {{STARS}} {{EMAIL}} {{CANONICAL}} {{DOMAIN}}
    styles.css         # all styling
    app.js             # reveal + parallax
    favicon.svg        # vector mark
    assets/
      fonts.css        # @font-face rules
      fonts/*.woff2    # Instrument Serif + Space Grotesk, committed
  dist/                # built output — this is what gets deployed
  tools/
    serve.mjs          # tiny static server for local preview
    cdp-shot.mjs       # headless-Chrome screenshot + contrast harness
    pixels.mjs         # PNG decoder, pixel hash, WCAG contrast estimate
    fetch-fonts.ps1    # only needed to re-download the font files
  shots/               # verification screenshots (mobile 405, desktop 1440)
```

## Rebuild

```powershell
node site\build.mjs
```

That reads `src/`, inlines the CSS/JS, generates the star field, writes
`dist/index.html`, `dist/404.html`, `dist/robots.txt`, `dist/favicon.svg`,
`dist/favicon.ico` and copies the fonts. Requires Node 18+ (tested on 24).
Nothing is fetched from the network at build time.

## The domain and the contact address — one edit

Both live in a single object at the top of `site/build.mjs`:

```js
const CONFIG = {
  DOMAIN: 'dreamtop.dpdns.org',
  EMAIL_LOCAL: 'davidebri',
};
CONFIG.EMAIL = CONFIG.EMAIL_LOCAL + '@' + CONFIG.DOMAIN;
CONFIG.CANONICAL = 'https://' + CONFIG.DOMAIN + '/';
```

Change `DOMAIN` there (and `EMAIL_LOCAL` if the mailbox changes), rebuild, and
the mailto link, the visible address, the canonical URL and the og:url all
follow. `dist/` contains the expanded strings — it is generated output, not
the place to edit.

## Local preview

```powershell
node site\tools\serve.mjs site\dist 8787
# http://127.0.0.1:8787
```

## Deploy to Cloudflare Pages

```powershell
npx wrangler pages deploy site\dist --project-name dreamtop --branch main --commit-dirty=true
```

(Equivalently, from inside `site/`: `npx wrangler pages deploy dist --project-name
dreamtop --branch main --commit-dirty=true`.) The first run asks you to log in
to Cloudflare; the project is then created on that account. `--commit-dirty`
lets the deploy succeed from a working tree with uncommitted changes.

Then attach the domain: **Cloudflare Pages → dreamtop → Custom domains → Custom
domain → `dreamtop.dpdns.org`**. If the zone is on Cloudflare DNS, Pages
creates the CNAME to `dreamtop.pages.dev` for you; if the domain is pointed
elsewhere, add the CNAME yourself:

```
dreamtop.dpdns.org.  CNAME  dreamtop.pages.dev.
```

TLS is issued by Cloudflare automatically — the built site is plain HTTP with
no certificate, no redirect rules and no HTTPS configuration of its own.

## Verification performed

* Headless Chrome via CDP, using `Emulation.setDeviceMetricsOverride` for a
  true 405 px mobile viewport (dsf 2) and a true 1440 px desktop viewport
  (dsf 1); `window.innerWidth` confirmed 405 / 1440 in both.
* Screenshots: `site/shots/*.png`, plus `site/shots/analysis/*.ascii.txt`
  (luminance maps) and `site/shots/verification.json` (pixel hashes,
  geometry, contrast measurements).
* Pixel hash comparison between iterations to prove each change altered the
  rendered output.
* Console: zero errors/warnings on load.
* `dist/` grep: no occurrence of the forbidden project names; the contact
  address present.
