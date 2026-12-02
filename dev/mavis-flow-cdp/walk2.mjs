// Walk every Flow library view by clicking rail buttons (aria-label + real coordinates)
// and enumerate the media tiles in each view.
import { connectRelay } from "./relayclient.mjs";
import fs from "node:fs";

const tabId = Number(process.argv[2]);
const relay = connectRelay();
await relay.ready;
const txt = async (tool, args) => {
  const r = await relay.call(tool, args);
  return r.text ?? "";
};

// Rail buttons: aria-label is intact even where innerText drops characters.
const railRaw = await txt("evaluate", {
  tabId,
  maxChars: 10000,
  expression: `(() => {
    const nav = document.querySelector("[role='navigation']");
    if (!nav) return { items: [] };
    const items = [];
    const seen = new Set();
    for (const el of nav.querySelectorAll("button,a,[role='button']")) {
      const label = (el.getAttribute("aria-label") || el.innerText || "").replace(/\s+/g, " ").trim();
      const r = el.getBoundingClientRect();
      if (!label || label.length > 80) continue;
      if (r.width < 4 || r.height < 4) continue;
      const key = label + "@" + Math.round(r.x) + "," + Math.round(r.y);
      if (seen.has(key)) continue;
      seen.add(key);
      items.push({ label, x: Math.round(r.x + r.width / 2), y: Math.round(r.y + r.height / 2) });
    }
    return { items };
  })()`
});
const items = JSON.parse(railRaw).items;
console.log("RAIL ITEMS:", items.length);
for (const i of items) console.log("  " + i.label + "  @(" + i.x + "," + i.y + ")");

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
for (const it of items) {
  try {
    await txt("click", { tabId, x: it.x, y: it.y, force: true });
    await new Promise((r) => setTimeout(r, 1400));
    const raw = await txt("evaluate", { tabId, maxChars: 20000, expression: TILE_EXPR });
    const parsed = JSON.parse(raw);
    results[it.label] = parsed;
    console.log("\n### " + it.label + " -> " + parsed.count);
    for (const t of parsed.tiles) console.log("   " + t.k + "  " + t.n);
  } catch (e) {
    console.log("\n### " + it.label + " ERR " + e.message);
    results[it.label] = { count: -1, tiles: [], err: e.message };
  }
}
fs.writeFileSync(new URL("./views.json", import.meta.url), JSON.stringify(results, null, 1));
console.log("\nSAVED views.json");
relay.close();
