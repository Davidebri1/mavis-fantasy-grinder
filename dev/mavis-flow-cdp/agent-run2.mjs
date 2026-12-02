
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
const prompt = fs.readFileSync(process.argv[3], "utf8");
const maxMin = Number(process.argv[4] || 30);
const outPath = process.argv[5];

const probe = async () => { try { return JSON.parse((await txt("evaluate", { tabId: TAB, maxChars: 12000, expression: ex("expr-field.js") }, 20000)).trim()); } catch(e) { return { fields: [], genButtons: [] }; } };

let st = await probe();
console.log("FIELDS(before):", JSON.stringify(st.fields.map(f => f.aria || f.ph || f.cls)).slice(0,400));
if (!st.fields.length) {
  // open the agent panel only if it is not already open
  const loc = await txt("locate", { tabId: TAB, query: "Flow Agent", limit: 5 });
  const m = loc.match(/\[(e\d+)\]/);
  console.log("AGENT BTN:", m ? m[1] : "none");
  if (m) { await txt("click", { tabId: TAB, ref: m[1], force: true }); await new Promise(r=>setTimeout(r,2500)); }
  st = await probe();
  console.log("FIELDS(after open):", JSON.stringify(st.fields.map(f => f.aria || f.ph || f.cls)).slice(0,400));
}
if (!st.fields.length) { console.log("NO PROMPT FIELD - abort"); relay.close(); process.exit(3); }
const target = st.fields.find(f => (f.aria||"").indexOf("Describe your goal") >= 0) || st.fields[0];
console.log("TARGET FIELD:", JSON.stringify(target));

// type
console.log("typing", prompt.length, "chars ...");
await txt("click", { tabId: TAB, x: target.x, y: target.y });
await new Promise(r=>setTimeout(r,600));
await txt("type", { tabId: TAB, x: target.x, y: target.y, text: prompt }, 180000);
await new Promise(r=>setTimeout(r,2000));

// verify the prompt landed
const landed = await txt("evaluate", { tabId: TAB, maxChars: 3000, expression: "(() => { const el = document.querySelector('[aria-label*=\"Describe your goal\"]'); const t = el ? (el.textContent||'') : ''; return { len: t.length, head: t.slice(0,120), tail: t.slice(-120) }; })()" }, 20000);
console.log("LANDED:", landed);

// send
let sent = false;
st = await probe();
const gb = (st.genButtons||[]).find(g => g.vis && !g.disabled);
if (gb) { await txt("click", { tabId: TAB, x: gb.x, y: gb.y }); console.log("CLICKED Start generation at", gb.x, gb.y); sent = true; }
if (!sent) {
  const loc = await txt("locate", { tabId: TAB, query: "Start generation", limit: 5 });
  const m = loc.match(/\[(e\d+)\]/);
  if (m) { await txt("click", { tabId: TAB, ref: m[1], force: true }); console.log("CLICKED Start generation via ref", m[1]); sent = true; }
}
if (!sent) { console.log("NO SEND BUTTON - pressing Enter"); await txt("press_key", { tabId: TAB, keys: "Enter" }); sent = true; }

// poll for the report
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
    last = s;
    fs.writeFileSync(outPath, s);
  }
  if (s.indexOf("NAME | KIND") >= 0) { console.log("REPORT DETECTED"); break; }
}
fs.writeFileSync(outPath, last);
console.log("FINAL written to " + outPath);
relay.close();
