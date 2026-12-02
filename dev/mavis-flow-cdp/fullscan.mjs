
import { connectRelay } from "./relayclient.mjs";
import fs from "node:fs";
const relay = connectRelay();
await relay.ready;
const txt = async (tool, args) => { const r = await relay.call(tool, args); return r.text ?? ""; };

const COLLECT = `(() => {
  const seen = new Map();
  const scrollers = [];
  for (const el of document.querySelectorAll("div,main,section")) {
    if (el.scrollHeight > el.clientHeight + 150 && el.clientHeight > 200) scrollers.push(el);
  }
  const sc = scrollers.sort((a,b)=>b.clientHeight-a.clientHeight)[0] || null;
  const collect = () => {
    for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) {
      const btn = t.querySelector(".footer-left");
      const name = btn ? (btn.getAttribute("aria-label") || btn.innerText || "").replace(/\\s+/g," ").trim() : "";
      if (!name) continue;
      const isV = t.tagName.toLowerCase() === "flow-video-tile";
      const imgs = Array.from(t.querySelectorAll("img")).map(i => (i.currentSrc||i.src||"")).filter(Boolean);
      const vid = t.querySelector("video");
      const vsrc = vid ? (vid.currentSrc||vid.src||"") : "";
      const prev = seen.get(name);
      const src = imgs[0] || vsrc || "";
      if (!prev || (src && !prev.src)) seen.set(name, { k: isV ? "v" : "i", src: src.slice(0,90) });
      else if (src && !prev.src) prev.src = src.slice(0,90);
    }
  };
  return (async () => {
    collect();
    if (sc) {
      let stagnant = 0;
      for (let i = 0; i < 120; i++) {
        const before = seen.size;
        sc.scrollTop = Math.min(sc.scrollTop + Math.max(280, Math.floor(sc.clientHeight * 0.75)), sc.scrollHeight);
        await new Promise(r => setTimeout(r, 320));
        collect();
        if (seen.size === before) { stagnant++; if (stagnant >= 4) break; } else stagnant = 0;
        if (sc.scrollTop + sc.clientHeight >= sc.scrollHeight - 24 && stagnant >= 2) break;
      }
    }
    return { n: seen.size, items: Array.from(seen.entries()).map(([name, v]) => ({ n: name, k: v.k, s: v.src })) };
  })();
})()`;

const targets = JSON.parse(fs.readFileSync(process.argv[2], "utf8"));
const out = {};
for (const t of targets) {
  // click by locating the rail node
  let clicked = false;
  const loc = await txt("locate", { tabId: 1023356822, query: t.query, limit: 5 });
  const m = loc.match(/\[(e\d+)\]/);
  if (m) {
    await txt("click", { tabId: 1023356822, ref: m[1], force: true });
    clicked = true;
  } else {
    // fallback: DOM click on matching node
    const r = await txt("evaluate", { tabId: 1023356822, maxChars: 2000, expression: `(() => {
      const lbl = ${JSON.stringify(t.query)};
      const nodes = Array.from(document.querySelectorAll(".nested-list-node,button,a,[role='button']"));
      const hit = nodes.find(n => {
        const txt = (n.textContent||"").replace(/\\s+/g," ").trim();
        return txt.toLowerCase() === lbl.toLowerCase();
      });
      if (hit) { (hit.querySelector("button") || hit).click(); return "domclick"; }
      return "nohit";
    })()` });
    clicked = String(r).includes("domclick");
  }
  await new Promise(r => setTimeout(r, 2200));
  const dump = await txt("evaluate", { tabId: 1023356822, maxChars: 58000, expression: COLLECT });
  let parsed = null;
  try { parsed = JSON.parse(dump.trim()); } catch(e) { parsed = { raw: String(dump).slice(0,1500) }; }
  out[t.key] = { clicked, query: t.query, n: parsed?.n ?? 0, items: parsed?.items || [], raw: parsed?.raw };
  console.error("[" + t.key + "] clicked=" + clicked + " n=" + out[t.key].n);
}
fs.writeFileSync(process.argv[3], JSON.stringify(out, null, 1));
console.log("WROTE " + process.argv[3]);
relay.close();
