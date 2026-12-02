
import { connectRelay } from "./relayclient.mjs";
import fs from "node:fs";
const relay = connectRelay();
await relay.ready;
const withTimeout = (p, ms, tag) => Promise.race([
  p.then(r => ({ ok: true, r })).catch(e => ({ ok: false, e: String(e.message).slice(0,140) })),
  new Promise(res => setTimeout(() => res({ ok: false, e: "LOCAL_TIMEOUT " + tag }), ms))
]);
const txt = async (tool, args, ms = 25000) => {
  const res = await withTimeout(relay.call(tool, args), ms, tool);
  if (!res.ok) return "ERR " + res.e;
  return res.r?.text ?? JSON.stringify(res.r);
};
let TAB = Number(process.argv[4]);
const FLOW_URL = "https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c";

async function alive(tab) {
  const r = await txt("evaluate", { tabId: tab, maxChars: 300, expression: "location.href.length" }, 12000);
  return !String(r).startsWith("ERR");
}
async function ensure(tab) {
  if (await alive(tab)) return true;
  console.error("tab " + tab + " dead - re-navigating");
  await txt("goto", { tabId: tab, url: FLOW_URL }, 25000);
  await new Promise(r => setTimeout(r, 9000));
  return await alive(tab);
}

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
    const deadline = Date.now() + 11000;
    let stagnant = 0;
    while (Date.now() < deadline) {
      const before = seen.size;
      if (sc) { const step = Math.max(250, Math.floor(sc.clientHeight*0.7)); sc.scrollTop = Math.min(sc.scrollTop+step, sc.scrollHeight); if (sc.scrollTop+sc.clientHeight >= sc.scrollHeight-30) sc.scrollTop = 0; }
      else window.scrollBy(0,600);
      await new Promise(r => setTimeout(r, 190));
      collect();
      if (seen.size === before) stagnant++; else stagnant = 0;
      if (stagnant > 7) break;
    }
    return { n: seen.size, items: Array.from(seen.entries()).map(e => ({ n: e[0], k: e[1] })) };
  })();
})()`;

const out = {};
const outPath = process.argv[3];
for (const t of JSON.parse(fs.readFileSync(process.argv[2], "utf8"))) {
  if (!(await ensure(TAB))) { console.error("[" + t.key + "] TAB DEAD, skipping"); continue; }
  const res = await txt("evaluate", { tabId: TAB, maxChars: 1500, expression: `(() => {
    const lbl = ${JSON.stringify(t.query)};
    const low = lbl.toLowerCase();
    const norm = (s) => (s||"").replace(/\\s+/g," ").trim().toLowerCase();
    let hit = Array.from(document.querySelectorAll(".nested-list-node")).find(n => norm(n.textContent) === low);
    if (!hit) hit = Array.from(document.querySelectorAll("button,[role='button']")).find(n => norm((n.getAttribute("aria-label")||"")+" "+n.textContent) === low);
    if (!hit) return "nohit:"+lbl;
    hit.scrollIntoView({ block: "center" });
    (hit.querySelector("button") || hit).click();
    return "clicked:"+lbl;
  })()` });
  await new Promise(r => setTimeout(r, 2600));
  let parsed = { n: 0, items: [] };
  const dump = await txt("evaluate", { tabId: TAB, maxChars: 55000, expression: COLLECT });
  try { parsed = JSON.parse(dump.trim()); } catch(e) { parsed = { n: 0, items: [], err: String(dump).slice(0,100) }; }
  out[t.key] = { res: String(res).slice(0,60), n: parsed.n, items: parsed.items };
  console.error("[" + t.key + "] " + String(res).slice(0,40) + " n=" + parsed.n);
  fs.writeFileSync(outPath, JSON.stringify(out, null, 1));
  fs.writeFileSync(outPath, JSON.stringify(out, null, 1));
}
console.log("WROTE " + outPath);
relay.close();
