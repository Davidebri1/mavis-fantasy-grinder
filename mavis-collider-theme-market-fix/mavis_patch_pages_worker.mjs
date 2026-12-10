// Put the market's catalogue into a Pages advanced-mode worker, the way the app reads it.
// mavis (2026-12-10). The worker used to answer /api/themes with the bucket listing: one entry
// per FILE. The app reads one entry per THEME, with an id and a video, and shows "the wallpapers
// could not be loaded" when it cannot find them. This replaces that one handler and nothing else.
//
//   node mavis_patch_pages_worker.mjs <source _worker.js> <catalogue json> <out _worker.js>

import fs from "node:fs/promises";

const [srcPath, catalogPath, outPath] = process.argv.slice(2);
if (!srcPath || !catalogPath || !outPath) {
  console.error("usage: node mavis_patch_pages_worker.mjs <src> <catalog.json> <out>");
  process.exit(2);
}
const src = await fs.readFile(srcPath, "utf8");
const catalog = JSON.parse(await fs.readFile(catalogPath, "utf8"));
if (!Array.isArray(catalog) || !catalog.length) throw new Error("empty catalogue");

const BLOCK = /let CACHED_THEMES = null;[\s\S]*?\n  return \[\];\n}\n/;
const matches = src.match(new RegExp(BLOCK.source, "g")) || [];
if (matches.length !== 1) throw new Error("expected exactly one loadThemes block, found " + matches.length);

const replacement = `// The market's catalogue: one entry per theme, each with the original file behind it.
// mavis (2026-12-10). These urls are the files as they were published: nothing here is a
// re-encode, a downscale or a copy. The bucket listing (one entry per file) is what this
// handler used to return; the app needs one entry per theme, with an id and a video.
const THEMES = ${JSON.stringify(catalog, null, 2)};

let CACHED_THEMES = null;
async function loadThemes(env, requestUrl) {
  if (!CACHED_THEMES) CACHED_THEMES = THEMES;
  return CACHED_THEMES;
}
`;
const out = src.replace(BLOCK, replacement);
await fs.writeFile(outPath, out, "utf8");
console.log("patched " + outPath + " (" + catalog.length + " themes, " + out.length + " bytes)");
