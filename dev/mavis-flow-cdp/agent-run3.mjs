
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

let F = await probe();
let goal = F.find(f => (f.label||"").indexOf("Describe your goal") >= 0);
if (!goal) {
  // turn the agent ON via the visible toggle label
  let loc = await txt("locate", { tabId: TAB, query: "Turn on Flow Agent", limit: 5 });
  let m = loc.match(/\[(e\d+)\]/);
  console.log("TURN ON loc:", String(loc).slice(0,200));
  if (m) { await txt("click", { tabId: TAB, ref: m[1], force: true }); await new Promise(r=>setTimeout(r,3500)); }
  else {
    const r2 = await txt("evaluate", { tabId: TAB, maxChars: 1200, expression: "(() => { const b = Array.from(document.querySelectorAll('button,[role=\"button\"]')).find(x => /turn on flow agent/i.test((x.getAttribute('aria-label')||'')+' '+(x.textContent||''))); if (!b) return 'nobtn'; b.click(); return 'clicked:' + (b.getAttribute('aria-label')||b.textContent||'').trim().slice(0,40); })()" }, 20000);
    console.log("TURN ON dom:", String(r2).slice(0,200));
    await new Promise(r=>setTimeout(r,3500));
  }
  F = await probe();
  goal = F.find(f => (f.label||"").indexOf("Describe your goal") >= 0);
}
console.log("GOAL FIELD:", JSON.stringify(goal));
if (!goal) { console.log("ABORT: no Describe your goal field"); relay.close(); process.exit(5); }

await txt("click", { tabId: TAB, x: goal.x, y: goal.y });
await new Promise(r=>setTimeout(r,500));
const t1 = await txt("type", { tabId: TAB, x: goal.x, y: goal.y, text: prompt }, 180000);
console.log("TYPE:", String(t1).slice(0,160));
await new Promise(r=>setTimeout(r,1500));

const landed = await txt("evaluate", { tabId: TAB, maxChars: 1500, expression: "(() => { const el = document.querySelector('[aria-label*=\"Describe your goal\"]'); if (!el) return { found:false }; const t=(el.textContent||'').trim(); return { found:true, len:t.length, head:t.slice(0,70) }; })()" }, 20000);
console.log("LANDED:", landed);
let L = {}; try { L = JSON.parse(String(landed).trim()); } catch(e) {}
if (!L.found || !L.len || L.len < 200) { console.log("ABORT: prompt did not land"); relay.close(); process.exit(6); }

F = await probe();
const gb = (F.genButtons||[]).find(g => g.vis && !g.disabled);
let sent = false;
if (gb) { await txt("click", { tabId: TAB, x: gb.x, y: gb.y }); console.log("CLICKED Start generation", gb.x, gb.y); sent = true; }
if (!sent) { console.log("ABORT: Start generation not enabled"); relay.close(); process.exit(7); }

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
