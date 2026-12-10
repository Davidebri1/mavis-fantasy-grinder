// Correct the market notes on the build comparison page, and give every card a direct
// link to its premium market. mavis (2026-12-10).
//   node mavis_patch_compare_page.mjs <index.html>
import fs from "node:fs/promises";

const p = process.argv[2];
let html = await fs.readFile(p, "utf8");
const before = html;

const swaps = [
  [
    "Rebuilt from the intact 12-05 source after the F: drive went offline. Baked model list, memex and gallery work.",
    "Rebuilt from the intact 12-05 source after the F: drive went offline. Baked model list, memex and gallery work. Its market opens with the shared theme catalogue.",
  ],
  [
    "Branch hydrogen-6426, snapshot 12-03. This build draws its own iPhone body, so the frame shows that phone screen at native size. Its market has no theme catalog: <code>/api/themes</code> returns the site index, so the market reports the load failure.",
    "Branch hydrogen-6426, snapshot 12-03. This build draws its own iPhone body, so the frame shows that phone screen at native size. Its market opens: <code>/api/themes</code> carries the 14 published themes, each pointing at the file as it was published.",
  ],
  [
    "Newest of the two 6420 trees (12-07 03:34 vs 12-03 15:29), 14 changed files. Premium theme market verified working.",
    "Newest of the two 6420 trees (12-07 03:34 vs 12-03 15:29), 14 changed files. Its market opens with the shared theme catalogue, and the wallpaper files are served at their own resolution.",
  ],
  [
    "Web build 12-03 12:34.",
    "Web build 12-03 12:34. Its market opens with the shared theme catalogue.",
  ],
  [
    "Web build 11-22 13:01. Ships a baked /api/themes catalog.",
    "Web build 11-22 13:01. Its Pages worker answers <code>/api/themes</code> with the theme catalogue.",
  ],
  [
    "Newest of the four Claude trees. Ships a baked /api/themes catalog.",
    "Newest of the four Claude trees. Its Pages worker answers <code>/api/themes</code> with the theme catalogue.",
  ],
  [
    "Served from the 12-03 web build of collider-source.git main.",
    "Served from the 12-03 web build of collider-source.git main. Its market opens with the shared theme catalogue.",
  ],
  [
    "Only unified candidate with a web build; collider-unified-build is React/Expo, collider consolidated has no web output.",
    "Only unified candidate with a web build; collider-unified-build is React/Expo, collider consolidated has no web output. Its market opens with the shared theme catalogue.",
  ],
  [
    "Every build is live on Cloudflare Pages and every frame below is the real app filling a 405&nbsp;&times;&nbsp;874 phone screen at 1:1 - nothing is scaled, cropped or blurred. Open a build directly at its hosted URL if you want it full screen.",
    "Every build is live on Cloudflare Pages and every frame below is the real app filling a 405&nbsp;&times;&nbsp;874 phone screen at 1:1 - nothing is scaled, cropped or blurred. Open a build directly at its hosted URL if you want it full screen. Every build's premium market now opens with the same catalogue: the 14 published themes, each pointing at the file as it was published, so nothing is re-encoded or downscaled.",
  ],
];
for (const [from, to] of swaps) {
  if (!html.includes(from)) console.log("NOT FOUND: " + from.slice(0, 60));
  html = html.split(from).join(to);
}

// A direct link to each build's premium market.
const NAMES = ["collider-build-argon-6420","collider-build-highlight-4193","collider-build-claude-20261020","collider-build-glm533","collider-build-mavis-cloud","collider-build-mavis-6420","collider-build-crouton-alpha","collider-build-source-main","collider-build-unified-7423"];
for (const name of NAMES) {
  const href = '<a class="live" href="https://' + name + '.pages.dev/" target="_blank" rel="noopener">';
  const market = '<a class="live" href="https://' + name + '.pages.dev/?drawer=premium" target="_blank" rel="noopener">Open market</a> &middot; ';
  if (html.includes(href)) html = html.replace(href, market + href);
  else console.log("NO LINK FOR " + name);
}

await fs.writeFile(p, html, "utf8");
console.log("patched, " + before.length + " -> " + html.length + " bytes");
