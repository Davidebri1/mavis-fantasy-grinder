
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
await txt("goto", { tabId: TAB, url: "https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c" }, 25000);
await new Promise(r=>setTimeout(r,9000));
const sel = await txt("evaluate", { tabId: TAB, maxChars: 1500, expression: ex("expr-selecttile.js") }, 25000);
console.log("SELECT:", sel);
await new Promise(r=>setTimeout(r,4000));
console.log("PROMPTSTATE:", await txt("evaluate", { tabId: TAB, maxChars: 4000, expression: ex("expr-promptstate.js") }, 20000));
const snap = await txt("snapshot", { tabId: TAB, filter: "interactive", maxChars: 9000 }, 25000);
console.log("SNAP:", String(snap).slice(0, 3500));
relay.close();
