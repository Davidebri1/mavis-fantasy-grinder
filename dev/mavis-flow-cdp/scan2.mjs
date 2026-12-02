
import { connectRelay } from "./relayclient.mjs";
import fs from "node:fs";
const relay = connectRelay();
await relay.ready;
const txt = async (tool, args) => { const r = await relay.call(tool, args); return r.text ?? ""; };

const COLLECT = `(() => {
  const seen = new Map();
  const scrollers = [];
  for (const el of document.querySelectorAll("div,main,section")) {
    if (el.scrollHeight > el.clientHeight + 120 && el.clientHeight > 200) scrollers.push(el);
  }
  const sc = scrollers.sort((a,b)=>b.clientHeight-a.clientHeight)[0] || null;
  const collect = () => {
    const tiles = document.querySelectorAll("flow-video-tile, flow-image-tile");
    for (let i = 0; i < tiles.length; i++) {
      const t = tiles[i];
      const btn = t.querySelector(".footer-left");
      const name = btn ? (btn.getAttribute("aria-label") || btn.innerText || "").replace(/\\s+/g," ").trim() : "";
      if (!name) continue;
      const isV = t.tagName.toLowerCase() === "flow-video-tile";
      const imgs = t.querySelectorAll("img");
      let src = "";
      for (let j = 0; j < imgs.length; j++) { const s = imgs[j].currentSrc || imgs[j].src || ""; if (s) { src = s; break; } }
      if (!src) { const v = t.querySelector("video"); if (v) src = v.currentSrc || v.src || ""; }
      const prev = seen.get(name);
      if (!prev) seen.set(name, { k: isV ? "v" : "i", src: src.slice(0,90) });
      else if (src && !prev.src) prev.src = src.slice(0,90);
    }
  };
  return (async () => {
    collect();
    const deadline = Date.now() + 20000;
    let stagnant = 0;
    while (Date.now() < deadline) {
      const before = seen.size;
      if (sc) {
        const step = Math.max(250, Math.floor(sc.clientHeight * 0.7));
        sc.scrollTop = Math.min(sc.scrollTop + step, sc.scrollHeight);
        if (sc.scrollTop + sc.clientHeight >= sc.scrollHeight - 30) { sc.scrollTop = 0; }
      } else { window.scrollBy(0, 600); }
      await new Promise(r => setTimeout(r, 220));
      collect();
      if (seen.size === before) stagnant++; else stagnant = 0;
      if (stagnant > 6) break;
    }
    return { n: seen.size, items: Array.from(seen.entries()).map(e => ({ n: e[0], k: e[1].k, s: e[1].src })) };
  })();
})()`;

const targets = JSON.parse(fs.readFileSync(process.argv[2], "utf8"));
const out = {};
for (const t of targets) {
  let how = "dom";
  const loc = await txt("locate", { tabId: 1023356822, query: t.query, limit: 5 });
  const m = loc.match(/\[(e\d+)\]/);
  if (m) { await txt("click", { tabId: 1023356822, ref: m[1], force: true }); how = "ref:" + m[1]; }
  else {
    const r = await txt("evaluate", { tabId: 1023356822, maxChars: 1200, expression: `(() => {
      const lbl = ${JSON.stringify(t.query)};
      const nodes = Array.from(document.querySelectorAll("button,a,[role='button'],.nested-list-node"));
      const hit = nodes.find(n => ((n.getAttribute("aria-label")||"") + " " + (n.textContent||"")).replace(/\\s+/g," ").trim().toLowerCase() === lbl.toLowerCase())
        || nodes.find(n => ((n.getAttribute("aria-label")||"") + " " + (n.textContent||"")).replace(/\\s+/g," ").trim().toLowerCase().startsWith(lbl.toLowerCase()));
      if (hit) { const b = hit.querySelector("button") || hit; b.click(); return "domclick:" + lbl; }
      return "nohit:" + lbl;
    })()` });
    how = String(r).slice(0, 60);
  }
  await new Promise(r => setTimeout(r, 2200));
  let parsed = null;
  try {
    const dump = await txt("evaluate", { tabId: 1023356822, maxChars: 58000, expression: COLLECT });
    parsed = JSON.parse(dump.trim());
  } catch(e) { parsed = { n: 0, items: [], raw: "ERR " + e.message }; }
  out[t.key] = { how, n: parsed?.n ?? 0, items: parsed?.items || [] };
  console.error("[" + t.key + "] " + how + " -> n=" + out[t.key].n);
}
fs.writeFileSync(process.argv[3], JSON.stringify(out, null, 1));
console.log("WROTE " + process.argv[3]);
relay.close();
