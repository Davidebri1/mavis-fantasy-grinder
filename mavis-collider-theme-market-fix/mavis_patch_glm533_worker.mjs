// Give the key-gated Collider worker its own answer for the theme market.
// mavis (2026-12-10). The worker forwards every /api/* call to the engine, which has no
// /api/themes, so the market came back empty and the app said the wallpapers could not be
// loaded. The catalogue is public market content, so it is answered here, in front of the key
// gate: the market opens for everyone, and the engine's own surface stays locked.
//
//   node mavis_patch_glm533_worker.mjs <cf/worker.js> <catalogue json> <out worker.js>

import fs from "node:fs/promises";

const [srcPath, catalogPath, outPath] = process.argv.slice(2);
const src = await fs.readFile(srcPath, "utf8");
const catalog = JSON.parse(await fs.readFile(catalogPath, "utf8"));
if (!Array.isArray(catalog) || !catalog.length) throw new Error("empty catalogue");

const ANCHOR = "const KEY_COOKIE = 'collider_key';";
if (!src.includes(ANCHOR)) throw new Error("anchor not found: " + ANCHOR);

const ROUTE_ANCHOR = "    // /api/*: the engine's surface, with the key attached by the Worker itself.";
if (!src.includes(ROUTE_ANCHOR)) throw new Error("route anchor not found");

const block = `const KEY_COOKIE = 'collider_key';

// The premium theme market's catalogue, answered here so the market opens without the engine.
// mavis (2026-12-10). One entry per theme, each pointing at the file as it was published:
// nothing here is a re-encode, a downscale or a copy.
const THEMES = ${JSON.stringify(catalog, null, 2)};`;

const route = `    // The theme market's catalogue: public market content, not engine data. Answered
    // before the key gate, so the market opens for everyone and the engine stays locked.
    if (url.pathname === '/api/themes') return json(THEMES);

${ROUTE_ANCHOR}`;

let out = src.replace(ANCHOR, block);
out = out.replace(ROUTE_ANCHOR, route);
await fs.writeFile(outPath, out, "utf8");
console.log("patched " + outPath + " (" + catalog.length + " themes, " + out.length + " bytes)");
