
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
const clickIcon = async (name) => {
  const r = await txt("evaluate", { tabId: TAB, maxChars: 1200, expression: "(() => { const els = Array.from(document.querySelectorAll('button,[role=\"button\"]')); for (const e of els) { const t=(e.textContent||'').trim(); if (t === " + JSON.stringify(name) + ") { const r=e.getBoundingClientRect(); return { x: Math.round(r.x+r.width/2), y: Math.round(r.y+r.height/2) }; } } return null; })()" }, 20000);
  let L = null; try { L = JSON.parse(String(r).trim()); } catch(e) {}
  console.log("ICON " + name + ":", JSON.stringify(L));
  if (!L) return false;
  await txt("click", { tabId: TAB, x: L.x, y: L.y });
  await new Promise(r=>setTimeout(r,2500));
  console.log("OVERLAY after " + name + ":", await txt("evaluate", { tabId: TAB, maxChars: 10000, expression: ex("expr-overlay.js") }, 20000));
  return true;
};
await txt("press_key", { tabId: TAB, keys: "Escape" });
await new Promise(r=>setTimeout(r,700));
await clickIcon("library_add");
await txt("press_key", { tabId: TAB, keys: "Escape" });
await new Promise(r=>setTimeout(r,900));
await clickIcon("more_vert");
relay.close();
