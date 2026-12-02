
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
const prompt = fs.readFileSync(process.argv[3], "utf8");
const maxMin = Number(process.argv[4] || 30);
const outPath = process.argv[5];

const probe = async () => { try { return JSON.parse((await txt("evaluate", { tabId: TAB, maxChars: 12000, expression: ex("expr-fields.js") }, 20000)).trim()); } catch(e) { return []; } };
const toggleState = async () => { try { return JSON.parse((await txt("evaluate", { tabId: TAB, maxChars: 3000, expression: "(() => { const b = Array.from(document.querySelectorAll('button')).find(x => (x.getAttribute('aria-label')||'') === 'Flow Agent'); return b ? { checked: b.getAttribute('aria-checked'), x: Math.round(b.getBoundingClientRect().x+10), y: Math.round(b.getBoundingClientRect().y+10) } : null; })()" }, 15000)).trim()); } catch(e) { return null; } };

// make sure we are on the project root, not a collection page
await txt("goto", { tabId: TAB, url: "https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c" }, 25000);
await new Promise(r=>setTimeout(r,8000));

let st = await toggleState();
console.log("TOGGLE before:", JSON.stringify(st));
let F = await probe();
let goal = F.find(f => (f.label||"").indexOf("Describe your goal") >= 0);
if (!goal) {
  if (st && st.x) { await txt("click", { tabId: TAB, x: st.x, y: st.y }); console.log("clicked toggle at", st.x, st.y); }
  else {
    const loc = await txt("locate", { tabId: TAB, query: "Flow Agent", limit: 5 });
    const m = loc.match(/\[(e\d+)\]/);
    if (m) { await txt("click", { tabId: TAB, ref: m[1], force: true }); console.log("clicked toggle ref", m[1]); }
  }
  await new Promise(r=>setTimeout(r,4000));
  F = await probe();
  goal = F.find(f => (f.label||"").indexOf("Describe your goal") >= 0);
}
console.log("TOGGLE after:", JSON.stringify(await toggleState()));
console.log("GOAL FIELD:", JSON.stringify(goal));
if (!goal) { console.log("ABORT: agent panel has no Describe your goal field"); relay.close(); process.exit(5); }

await txt("click", { tabId: TAB, x: goal.x, y: goal.y });
await new Promise(r=>setTimeout(r,600));
const t1 = await txt("type", { tabId: TAB, x: goal.x, y: goal.y, text: prompt }, 180000);
console.log("TYPE:", String(t1).slice(0,160));
await new Promise(r=>setTimeout(r,1800));

const landed = await txt("evaluate", { tabId: TAB, maxChars: 1500, expression: "(() => { const el = document.querySelector('[aria-label*=\"Describe your goal\"]'); if (!el) return { found:false }; const t=(el.textContent||'').trim(); return { found:true, len:t.length, head:t.slice(0,70) }; })()" }, 20000);
console.log("LANDED:", landed);
let L = {}; try { L = JSON.parse(String(landed).trim()); } catch(e) {}
if (!L.found || !L.len || L.len < 300) { console.log("ABORT: prompt did not land"); relay.close(); process.exit(6); }

// find Start generation (now enabled) - must not be the create-mode one
const snap = await txt("snapshot", { tabId: TAB, filter: "interactive", maxChars: 9000 }, 25000);
const cands = [...String(snap).matchAll(/\[(e\d+)\] button "([^"]{0,40})"([^\n]*)/g)].filter(x => /start generation/i.test(x[2]));
console.log("GEN CANDS:", JSON.stringify(cands.map(x=>x[1]+":"+x[2]+":"+x[3].trim())));
let sent = false;
for (const c of cands) {
  if (/disabled/i.test(c[3])) { console.log("skip disabled", c[1]); continue; }
  await txt("click", { tabId: TAB, ref: c[1], force: true });
  console.log("CLICKED Start generation ref", c[1]); sent = true; break;
}
if (!sent) { console.log("ABORT: Start generation still disabled"); relay.close(); process.exit(7); }

const deadline = Date.now() + maxMin*60000;
let last = "";
while (Date.now() < deadline) {
  await new Promise(r=>setTimeout(r,25000));
  const out = await txt("evaluate", { tabId: TAB, maxChars: 55000, expression: ex("expr-agentpanel.js") }, 30000);
  const s = String(out);
  if (s.startsWith("ERR")) { console.log("poll err:", s.slice(0,80)); continue; }
  if (s !== last) {
    console.log("[poll " + new Date().toISOString().slice(11,19) + "] len=" + s.length);
    console.log(s.slice(-700));
    last = s; fs.writeFileSync(outPath, s);
  }
  if (s.indexOf("ORIGINAL FILENAME") >= 0 && s.indexOf("TIER COLLECTION") >= 0) { console.log("REPORT COMPLETE"); break; }
}
fs.writeFileSync(outPath, last);
console.log("WROTE " + outPath);
relay.close();
