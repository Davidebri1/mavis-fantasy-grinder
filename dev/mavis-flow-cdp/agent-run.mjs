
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
const txt = async (tool, args, ms = 30000) => {
  const res = await withTimeout(relay.call(tool, args), ms, tool);
  if (!res.ok) return "ERR " + res.e;
  return res.r?.text ?? JSON.stringify(res.r);
};
const TAB = Number(process.argv[2]);
const promptFile = process.argv[3];
const maxMin = Number(process.argv[4] || 25);
const prompt = fs.readFileSync(promptFile, "utf8");

// 1) open agent panel
let loc = await txt("locate", { tabId: TAB, query: "Flow Agent", limit: 5 });
let m = loc.match(/\[(e\d+)\]/);
console.log("AGENT BTN:", m ? m[1] : "none", "|", String(loc).slice(0,120));
if (m) { await txt("click", { tabId: TAB, ref: m[1], force: true }); await new Promise(r=>setTimeout(r,1800)); }

// 2) prompt field
loc = await txt("locate", { tabId: TAB, query: "Describe your goal", limit: 5 });
m = loc.match(/\[(e\d+)\]/);
console.log("PROMPT FIELD:", m ? m[1] : "none");
if (!m) { console.log("NO PROMPT FIELD"); relay.close(); process.exit(2); }

// 3) type
console.log("typing", prompt.length, "chars ...");
await txt("type", { tabId: TAB, ref: m[1], text: prompt }, 120000);
await new Promise(r=>setTimeout(r,1500));

// 4) send - prefer the "Start generation" button
let sent = false;
loc = await txt("locate", { tabId: TAB, query: "Start generation", limit: 5 });
m = loc.match(/\[(e\d+)\]/);
if (m) { const c = await txt("click", { tabId: TAB, ref: m[1], force: true }); console.log("SENT via Start generation:", String(c).slice(0,80)); sent = true; }
if (!sent) {
  const snap = await txt("snapshot", { tabId: TAB, filter: "interactive", maxChars: 6000 }, 20000);
  const cand = [...String(snap).matchAll(/\[(e\d+)\] button "([^"]{0,40})"/g)].filter(x => /send|arrow|submit|generate|run/i.test(x[2]));
  console.log("SEND CANDS:", JSON.stringify(cand.map(c=>c[1]+":"+c[2])));
  if (cand.length) { await txt("click", { tabId: TAB, ref: cand[0][1], force: true }); sent = true; }
}
if (!sent) { await txt("press_key", { tabId: TAB, keys: "Enter" }); console.log("sent via Enter"); }

// 5) poll
const deadline = Date.now() + maxMin*60000;
let last = "";
let done = false;
while (Date.now() < deadline) {
  await new Promise(r=>setTimeout(r,25000));
  const out = await txt("evaluate", { tabId: TAB, maxChars: 55000, expression: ex("expr-agentpanel.js") }, 30000);
  const s = String(out);
  if (s.startsWith("ERR")) { console.log("poll err:", s.slice(0,90)); continue; }
  if (s !== last) {
    console.log("[poll " + new Date().toISOString().slice(11,19) + "] len=" + s.length);
    console.log(s.slice(-900));
    last = s;
  }
  if (s.indexOf("NAME | KIND") >= 0 || s.indexOf("ASSETS PROPOSED FOR TRASH") >= 0) { done = true; console.log("REPORT DETECTED"); break; }
}
fs.writeFileSync(process.argv[5], last);
console.log("DONE=" + done + " wrote " + process.argv[5]);
relay.close();
