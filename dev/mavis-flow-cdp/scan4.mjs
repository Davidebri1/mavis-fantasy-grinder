
import { connectRelay } from "./relayclient.mjs";
import fs from "node:fs";
const relay = connectRelay();
await relay.ready;
const withTimeout = (p, ms, tag) => Promise.race([
  p.then(r => ({ ok: true, r })).catch(e => ({ ok: false, e: String(e.message).slice(0,140) })),
  new Promise(res => setTimeout(() => res({ ok: false, e: "LOCAL_TIMEOUT " + tag }), ms))
]);
const txt = async (tool, args, ms = 40000) => {
  const res = await withTimeout(relay.call(tool, args), ms, tool);
  if (!res.ok) return "ERR " + res.e;
  return res.r?.text ?? JSON.stringify(res.r);
};
const TAB = 1023356831;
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
      if (!seen.has(name)) seen.set(name, t.tagName.toLowerCase() === "flow-video-tile" ? "v" : "i");
    }
  };
  return (async () => {
    collect();
    const deadline = Date.now() + 13000;
    let stagnant = 0;
    while (Date.now() < deadline) {
      const before = seen.size;
      if (sc) { const step = Math.max(250, Math.floor(sc.clientHeight*0.7)); sc.scrollTop = Math.min(sc.scrollTop+step, sc.scrollHeight); if (sc.scrollTop+sc.clientHeight >= sc.scrollHeight-30) sc.scrollTop = 0; }
      else window.scrollBy(0,600);
      await new Promise(r => setTimeout(r, 200));
      collect();
      if (seen.size === before) stagnant++; else stagnant = 0;
      if (stagnant > 7) break;
    }
    return { n: seen.size, items: Array.from(seen.entries()).map(e => ({ n: e[0], k: e[1] })) };
  })();
})()`;
const out = {};
for (const t of JSON.parse(fs.readFileSync(process.argv[2], "utf8"))) {
  const loc = await txt("locate", { tabId: TAB, query: t.query, limit: 6 });
  const m = loc.match(/\[(e\d+)\]/);
  let how = "none";
  if (m) { await txt("click", { tabId: TAB, ref: m[1], force: true }); how = "ref:" + m[1]; }
  else {
    const r = await txt("evaluate", { tabId: TAB, maxChars: 1000, expression: `(() => {
      const lbl = ${JSON.stringify(t.query)};
      const low = lbl.toLowerCase();
      const nodes = Array.from(document.querySelectorAll("button,[role='button'],.nested-list-node"));
      const hit = nodes.find(n => ((n.getAttribute("aria-label")||"")+" "+(n.textContent||"")).replace(/\\s+/g," ").trim().toLowerCase() === low);
      if (hit) { (hit.querySelector("button")||hit).click(); return "dom:"+lbl; }
      return "nohit:"+lbl;
    })()` });
    how = String(r).slice(0,50);
  }
  await new Promise(r => setTimeout(r, 2200));
  let parsed = { n: 0, items: [] };
  try { parsed = JSON.parse((await txt("evaluate", { tabId: TAB, maxChars: 55000, expression: COLLECT })).trim()); }
  catch(e) { parsed = { n: 0, items: [], err: String(e).slice(0,80) }; }
  out[t.key] = { how, n: parsed.n, items: parsed.items };
  console.error("[" + t.key + "] " + how + " n=" + parsed.n);
}
fs.writeFileSync(process.argv[3], JSON.stringify(out, null, 1));
console.log("WROTE " + process.argv[3]);
relay.close();
