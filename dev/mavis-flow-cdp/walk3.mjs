// Walk Flow library views using clean labels (from page text, which renders correctly),
// locate each rail item, click it, and enumerate the media tiles in that view.
import { connectRelay } from "./relayclient.mjs";
import fs from "node:fs";

const tabId = Number(process.argv[2]);
const relay = connectRelay();
await relay.ready;
const txt = async (tool, args) => {
  const r = await relay.call(tool, args);
  return r.text ?? "";
};

const VIEWS = [
  "All media", "Images", "Videos", "Uploads", "Library",
  "Completed Processed Assets", "Tier 4 - Average (7.0 - 8.4)", "Batch 2 - Unsorted & Evaluated",
  "Tier 3 - Good (8.5 - 8.9)", "Tier 2 - Great (9.0 - 9.4)", "Tier 1 - Masterpieces (9.5+)",
  "Category - Architecture & City", "Category - Nature & Landscapes", "Category - Space & Night Sky",
  "Grade B - Good Wallpapers", "Grade A - High Quality Wallpapers", "Trash"
];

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
    const dur = t.querySelector("[class*='duration'], .duration");
    out.push({ k: isVideo ? "v" : "i", n: name, s: src, d: dur ? (dur.innerText||"").trim().slice(0,16) : "" });
  }
  return { count: out.length, tiles: out };
})()`;

const results = {};
for (const label of VIEWS) {
  try {
    const loc = await txt("locate", { tabId, query: label, limit: 4 });
    const refs = [...loc.matchAll(/\[(e\d+)\][^\n]*/g)].map((m) => m[0]);
    const pick = refs.find((r) => r.toLowerCase().includes(label.split(" ")[0].toLowerCase().slice(0, 8))) || refs[0];
    const ref = pick && pick.match(/\[(e\d+)\]/) ? pick.match(/\[(e\d+)\]/)[1] : null;
    if (!ref) { console.log("\n### " + label + " -> NO REF (" + loc.slice(0, 120).replace(/\n/g, " ") + ")"); results[label] = { count: -1, tiles: [] }; continue; }
    await txt("click", { tabId, ref, force: true });
    await new Promise((r) => setTimeout(r, 1500));
    const raw = await txt("evaluate", { tabId, maxChars: 20000, expression: TILE_EXPR });
    const parsed = JSON.parse(raw);
    results[label] = parsed;
    console.log("\n### " + label + " -> " + parsed.count);
    for (const t of parsed.tiles) console.log("   " + t.k + "  " + t.n + (t.d ? "  [" + t.d + "]" : ""));
  } catch (e) {
    console.log("\n### " + label + " ERR " + e.message);
    results[label] = { count: -1, tiles: [], err: e.message };
  }
}
fs.writeFileSync(new URL("./views.json", import.meta.url), JSON.stringify(results, null, 1));
console.log("\nSAVED views.json");
relay.close();
