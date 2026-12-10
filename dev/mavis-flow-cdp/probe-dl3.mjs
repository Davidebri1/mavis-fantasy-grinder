
import { connectRelay } from "./relayclient.mjs";
const relay = connectRelay();
await relay.ready;
const withTimeout = (p, ms, tag) => Promise.race([
  p.then(r => ({ ok: true, r })).catch(e => ({ ok: false, e: String(e.message).slice(0,140) })),
  new Promise(res => setTimeout(() => res({ ok: false, e: "LOCAL_TIMEOUT " + tag }), ms))
]);
const txt = async (tool, args, ms = 30000) => {
  const res = await withTimeout(relay.call(tool, args), ms, tool);
  if (!res.ok) return "ERR " + res.e;
  return res.r?.text ?? JSON.stringify(res.r);
};
const TAB = 1023356831;

// open the hoh image tile
const open = await txt("evaluate", { tabId: TAB, maxChars: 2000, expression: `(() => {
  const tiles = Array.from(document.querySelectorAll("flow-image-tile"));
  for (const t of tiles) {
    const b = t.querySelector(".footer-left");
    const n = b ? (b.getAttribute("aria-label")||"").trim() : "";
    if (n.indexOf("hoh_2K") >= 0) { b.click(); return "opened:" + n; }
  }
  return "not-found";
})()` });
console.log("OPEN:", open);
await new Promise(r => setTimeout(r, 4000));

const btns = await txt("evaluate", { tabId: TAB, maxChars: 12000, expression: `(() => {
  const out = [];
  const all = document.querySelectorAll("button,[role='button'],a");
  for (let i = 0; i < all.length; i++) {
    const b = all[i];
    const lab = (b.getAttribute("aria-label")||b.getAttribute("title")||(b.textContent||"")).replace(/\\s+/g," ").trim();
    if (!lab) continue;
    const r = b.getBoundingClientRect();
    if (r.width < 3 || r.height < 3) continue;
    out.push({ lab: lab.slice(0,40), tag: b.tagName.toLowerCase(), href: (b.getAttribute("href")||"").slice(0,80), x: Math.round(r.x+r.width/2), y: Math.round(r.y+r.height/2) });
  }
  return out.slice(-45);
})()` });
console.log("BTNS:", btns);

// try to click a download control
let clicked = "none";
const loc = await txt("locate", { tabId: TAB, query: "Download", limit: 8 });
console.log("LOCATE:", loc.slice(0, 700));
const m = loc.match(/\[(e\d+)\]/);
if (m) { await txt("click", { tabId: TAB, ref: m[1], force: true }); clicked = "ref " + m[1]; }
else {
  const parsed = JSON.parse(btns.trim());
  const hit = parsed.find(b => b.lab.toLowerCase().indexOf("download") >= 0);
  if (hit) { await txt("click", { tabId: TAB, x: hit.x, y: hit.y }); clicked = "xy " + hit.lab; }
}
console.log("CLICKED:", clicked);
await new Promise(r => setTimeout(r, 9000));
relay.close();
