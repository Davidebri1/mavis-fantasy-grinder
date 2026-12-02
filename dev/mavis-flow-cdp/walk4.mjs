// Enumerate every Flow library view: click a rail item by coordinates, then list its media tiles.
import { connectRelay } from "./relayclient.mjs";
import fs from "node:fs";

const tabId = Number(process.argv[2]);
const relay = connectRelay();
await relay.ready;
const txt = async (tool, args) => {
  const r = await relay.call(tool, args);
  return r.text ?? "";
};

// back to the project media view
await txt("goto", { tabId, url: "https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c" });
await new Promise((r) => setTimeout(r, 5000));

const nav = JSON.parse(await txt("evaluate", { tabId, maxChars: 10000, expression: fs.readFileSync(new URL("./expr-nav.js", import.meta.url), "utf8") }));
console.log("URL:", nav.url);
console.log("NAV:");
for (const i of nav.items) console.log("  " + i.label + "  @(" + i.x + "," + i.y + ")");

const TILE_EXPR = `(() => {
  const tiles = Array.from(document.querySelectorAll("flow-video-tile, flow-image-tile"));
  const out = [];
  for (const t of tiles) {
    const isVideo = t.tagName.toLowerCase() === "flow-video-tile";
    const btn = t.querySelector(".footer-left");
    const name = btn ? (btn.getAttribute("aria-label") || "").trim() : "";
    const thumb = t.querySelector("img.thumbnail");
    const vid = t.querySelector("video");
    const src = thumb ? (thumb.currentSrc || thumb.src || "") : (vid ? (vid.currentSrc || vid.src || "") : "");
    out.push({ k: isVideo ? "v" : "i", n: name, s: src });
  }
  return { count: out.length, tiles: out };
})()`;

const results = {};
for (const it of nav.items) {
  if (/character|avatar|scene/i.test(it.label)) continue;
  try {
    await txt("click", { tabId, x: it.x, y: it.y, force: true });
    await new Promise((r) => setTimeout(r, 1600));
    const raw = await txt("evaluate", { tabId, maxChars: 20000, expression: TILE_EXPR });
    const parsed = JSON.parse(raw);
    results[it.label] = parsed;
    console.log("\n### " + it.label + " -> " + parsed.count);
    for (const t of parsed.tiles) console.log("   " + t.k + "  " + t.n);
  } catch (e) {
    console.log("\n### " + I(it.label) + " ERR " + e.message);
    results[it.label] = { count: -1, tiles: [], err: e.message };
  }
}
function I(s) { return s; }
fs.writeFileSync(new URL("./views.json", import.meta.url), JSON.stringify(results, null, 1));
console.log("\nSAVED views.json");
relay.close();
