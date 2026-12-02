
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
const fields = await txt("evaluate", { tabId: TAB, maxChars: 8000, expression: ex("expr-fields.js") });
console.log("FIELDS:", String(fields).slice(0, 2500));
let F = []; try { F = JSON.parse(String(fields).trim()); } catch(e) {}
const goal = F.find(f => (f.label||"").indexOf("Describe your goal") >= 0);
console.log("GOAL FIELD:", JSON.stringify(goal));
if (!goal) { console.log("NO GOAL FIELD"); relay.close(); process.exit(4); }

await txt("click", { tabId: TAB, x: goal.x, y: goal.y });
await new Promise(r=>setTimeout(r,500));
const t1 = await txt("type", { tabId: TAB, x: goal.x, y: goal.y, text: "TESTPROMPT" });
console.log("TYPE1:", String(t1).slice(0,240));
await new Promise(r=>setTimeout(r,900));
console.log("READBACK1:", await txt("evaluate", { tabId: TAB, maxChars: 1200, expression: "(() => { const el = document.querySelector('[aria-label*=\"Describe your goal\"]'); if (!el) return { found:false }; const t=(el.textContent||'').trim(); return { found:true, len:t.length, text:t.slice(0,80) }; })()" }));

// try a long payload via evaluate + execCommand insertText on a focused editor
const long = "AAA first paragraph line one. BBB second paragraph line two. CCC third paragraph line three. DDD fourth paragraph with more text to reach a length of roughly six hundred characters so we can see whether a long payload survives the paste path at all. EEE fifth paragraph continues here. FFF sixth paragraph ends the test payload. GGG seventh paragraph adds more. HHH eighth paragraph adds even more. III ninth paragraph adds still more text to be safe. JJJ tenth paragraph closes the test payload out.";
const longExpr = "(() => { const el = document.querySelector('[aria-label*=\"Describe your goal\"]'); if (!el) return 'nofield'; el.focus(); const t = " + JSON.stringify(long) + "; document.execCommand('insertText', false, t); return { len: (el.textContent||'').trim().length, head: (el.textContent||'').trim().slice(0,60) }; })()";
console.log("LONG-INJECT:", await txt("evaluate", { tabId: TAB, maxChars: 1200, expression: longExpr }));
await new Promise(r=>setTimeout(r,800));
console.log("READBACK2:", await txt("evaluate", { tabId: TAB, maxChars: 1200, expression: "(() => { const el = document.querySelector('[aria-label*=\"Describe your goal\"]'); if (!el) return { found:false }; const t=(el.textContent||'').trim(); return { found:true, len:t.length, tail:t.slice(-60) }; })()" }));
relay.close();
