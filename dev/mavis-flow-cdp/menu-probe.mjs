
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
// open the More options menu (e32) on the asset editor
const loc = await txt("locate", { tabId: TAB, query: "More options", limit: 6 });
console.log("LOC:", String(loc).slice(0,300));
const m = loc.match(/\[(e\d+)\]/);
if (m) { await txt("click", { tabId: TAB, ref: m[1], force: true }); await new Promise(r=>setTimeout(r,1800)); }
console.log("MENU:", await txt("evaluate", { tabId: TAB, maxChars: 8000, expression: ex("expr-menu.js") }, 20000));
relay.close();
