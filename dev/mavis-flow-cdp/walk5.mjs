// Click each collection node in the Flow library tree (by its measured coordinates)
// and enumerate the media tiles it contains.
import { connectRelay } from "./relayclient.mjs";
import fs from "node:fs";

const tabId = Number(process.argv[2]);
const relay = connectRelay();
await relay.ready;
const txt = async (tool, args) => {
  const r = await relay.call(tool, args);
  return r.text ?? "";
};

const NAV_EXPR = fs.readFileSync(new URL("./expr-assets.js", import.meta.url), "utf8");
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

// Collection nodes (labels + y offsets measured from the library tree)
const nav = JSON.parse(await txt("evaluate", { tabId, maxChars: 30000, expression: NAV_EXPR }));
const colls = nav.nodes.filter((n) => n.cls.includes("nested-list-node"));
console.log("COLLECTIONS:", colls.length);

const results = {};
for (const c of colls) {
  // Scroll the tree so the node is visible, then click it
  await txt("evaluate", {
    tabId,
    maxChars: 1500,
    expression: `(() => {
      const nodes = Array.from(document.querySelectorAll(".nested-list-node"));
      const n = nodes.find(e => ((e.innerText||"").replace(/\\s+/g," ").trim()) === ${JSON.stringify(c.label)});
      if (n) { n.scrollIntoView({ block: "center" }); return { found: true, y: Math.round(n.getBoundingClientRect().y) }; }
      return { found: false };
    })()`
  });
  await new Promise((r) => setTimeout(r, 500));
  const pos = JSON.parse(await txt("evaluate", {
    tabId,
    maxChars: 1500,
    expression: `(() => {
      const nodes = Array.from(document.querySelectorAll(".nested-list-node"));
      const n = nodes.find(e => ((e.innerText||"").replace(/\\s+/g," ").trim()) === ${JSON.stringify(c.label)});
      if (!n) return { found: false };
      const r = n.getBoundingClientRect();
      return { found: true, x: Math.round(r.x + 30), y: Math.round(r.y + r.height/2) };
    })()`
  }));
  if (!pos.found) { console.log("\n### " + c.label + " -> NOT FOUND"); results[c.label] = { count: -1, tiles: [] }; continue; }
  try {
    await txt("click", { tabId, x: pos.x, y: pos.y, force: true });
    await new Promise((r) => setTimeout(r, 1500));
    const parsed = JSON.parse(await txt("evaluate", { tabId, maxChars: 20000, expression: TILE_EXPR }));
    results[c.label] = parsed;
    console.log("\n### " + c.label + " -> " + parsed.count);
    for (const t of parsed.tiles) console.log("   " + t.k + "  " + t.n);
  } catch (e) {
    console.log("\n### " + c.label + " ERR " + e.message);
    results[c.label] = { count: -1, tiles: [], err: e.message };
  }
}
fs.writeFileSync(new URL("./collections.json", import.meta.url), JSON.stringify(results, null, 1));
console.log("\nSAVED collections.json");
relay.close();
