
import { connectRelay } from "./relayclient.mjs";
import fs from "node:fs";
import path from "node:path";
const DIR = path.dirname(process.argv[1]);
const ex = (f) => fs.readFileSync(path.join(DIR, f), "utf8");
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
const TAB = Number(process.argv[2]);
const NEWNAME = process.argv[3];
await txt("press_key", { tabId: TAB, keys: "Escape" });
await new Promise(r=>setTimeout(r,800));
const f = await txt("evaluate", { tabId: TAB, maxChars: 1200, expression: ex("expr-rename.js") }, 20000);
console.log("TITLE FIELD:", f);
let F = {}; try { F = JSON.parse(String(f).trim()); } catch(e) {}
if (F.found) {
  await txt("click", { tabId: TAB, x: F.x, y: F.y });
  await new Promise(r=>setTimeout(r,400));
  await txt("press_key", { tabId: TAB, keys: "Control+a" });
  await new Promise(r=>setTimeout(r,200));
  await txt("type", { tabId: TAB, x: F.x, y: F.y, text: NEWNAME });
  await new Promise(r=>setTimeout(r,500));
  await txt("press_key", { tabId: TAB, keys: "Enter" });
  await new Promise(r=>setTimeout(r,1500));
  console.log("AFTER RENAME:", await txt("evaluate", { tabId: TAB, maxChars: 600, expression: ex("expr-readname.js") }, 20000));
}
// library_add icon -> collection menu
const lib = await txt("evaluate", { tabId: TAB, maxChars: 1200, expression: "(() => { const els = Array.from(document.querySelectorAll('button,[role=\"button\"]')); for (const e of els) { const t=(e.textContent||'').trim(); if (t === 'library_add') { const r=e.getBoundingClientRect(); return { x: Math.round(r.x+r.width/2), y: Math.round(r.y+r.height/2) }; } } return null; })()" }, 20000);
console.log("LIBRARY_ADD:", lib);
let L = null; try { L = JSON.parse(String(lib).trim()); } catch(e) {}
if (L && L.x) {
  await txt("click", { tabId: TAB, x: L.x, y: L.y });
  await new Promise(r=>setTimeout(r,2200));
  console.log("COLLECTIONS:", await txt("evaluate", { tabId: TAB, maxChars: 8000, expression: ex("expr-collections.js") }, 20000));
}
relay.close();
