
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
const items = JSON.parse(fs.readFileSync(process.argv[3], "utf8"));
const OUTP = process.argv[4];
const ROOT = "https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c";
const results = [];

const instruction = (name) =>
  "Extend this clip into a seamlessly loopable live wallpaper with rhythmic, CYCLICAL motion rather than linear motion. " +
  "The motion must drift, pulse, rotate, sway or flow in a repeating cycle, and every action inside the clip must complete SEVERAL FULL REVOLUTIONS during the runtime, so that the first frame and the last frame match and the clip repeats with no visible seam. " +
  "Keep the same subject, colour palette, framing and resolution as the original " + name + ". Produce the looped version only.";

for (const it of items) {
  let step = "start";
  try {
    await txt("goto", { tabId: TAB, url: ROOT }, 25000);
    await new Promise(r=>setTimeout(r,7000));
    const open = await txt("evaluate", { tabId: TAB, maxChars: 1200, expression: "(() => { const want=" + JSON.stringify(it.name) + "; for (const t of document.querySelectorAll('flow-video-tile')) { const b=t.querySelector('.footer-left'); const n=b?(b.getAttribute('aria-label')||'').trim():''; if (n === want) { const img=t.querySelector('img'); (img||b).click(); return n; } } return null; })()" }, 20000);
    if (!open) { results.push({ name: it.name, ok:false, err:"tile not found" }); console.log("MISS", it.name); continue; }
    await new Promise(r=>setTimeout(r,3500));
    step = "open";
    const eb = await txt("evaluate", { tabId: TAB, maxChars: 900, expression: ex("expr-editbox.js") }, 20000);
    let E = {}; try { E = JSON.parse(String(eb).trim()); } catch(e) {}
    if (!E.found) { results.push({ name: it.name, ok:false, err:"no edit box", step }); console.log("NOEDITBOX", it.name); continue; }
    await txt("click", { tabId: TAB, x: E.x, y: E.y });
    await new Promise(r=>setTimeout(r,400));
    await txt("type", { tabId: TAB, x: E.x, y: E.y, text: instruction(it.name) }, 90000);
    await new Promise(r=>setTimeout(r,1200));
    step = "typed";
    const landed = await txt("evaluate", { tabId: TAB, maxChars: 700, expression: "(() => { const el=document.querySelector('[aria-label*=\"Describe how to edit this video\"]'); return { len: el ? (el.textContent||'').trim().length : 0 }; })()" }, 15000);
    let L = {}; try { L = JSON.parse(String(landed).trim()); } catch(e) {}
    if (!L.len || L.len < 100) { results.push({ name: it.name, ok:false, err:"instruction did not land", step }); console.log("NOLAND", it.name); continue; }
    const snap = await txt("snapshot", { tabId: TAB, filter: "interactive", maxChars: 9000 }, 25000);
    const cands = [...String(snap).matchAll(/\[(e\d+)\] button "([^"]{0,40})"([^\n]*)/g)].filter(x => /start generation/i.test(x[2]));
    let sent = false;
    for (const c of cands) {
      if (/disabled/i.test(c[3])) continue;
      await txt("click", { tabId: TAB, ref: c[1], force: true });
      sent = true; console.log("SENT", it.name, "ref", c[1]); break;
    }
    if (!sent) { results.push({ name: it.name, ok:false, err:"start generation disabled", step }); console.log("NOGEN", it.name); continue; }
    step = "sent";
    // wait for generation to finish
    let done = false, lastTail = "";
    for (let i = 0; i < 40; i++) {
      await new Promise(r=>setTimeout(r,20000));
      const st = await txt("evaluate", { tabId: TAB, maxChars: 6000, expression: ex("expr-genstate.js") }, 25000);
      let S = {}; try { S = JSON.parse(String(st).trim()); } catch(e) {}
      if (S.tail && S.tail !== lastTail) { lastTail = S.tail; console.log("  [" + it.name + "] " + S.tail.slice(-160)); }
      if (S.busy) continue;
      const genBtn = (S.btns||[]).find(b => /start generation/i.test(b) && !/disabled/i.test(b));
      if (genBtn) { done = true; break; }
    }
    const final = await txt("evaluate", { tabId: TAB, maxChars: 8000, expression: ex("expr-genstate.js") }, 25000);
    let F2 = {}; try { F2 = JSON.parse(String(final).trim()); } catch(e) {}
    results.push({ name: it.name, ok: done, step, vids: F2.vids, btns: F2.btns, tail: (F2.tail||"").slice(-400) });
    console.log((done ? "DONE " : "TIMEOUT ") + it.name);
    fs.writeFileSync(OUTP, JSON.stringify(results, null, 1));
  } catch (e) {
    results.push({ name: it.name, ok:false, err: String(e).slice(0,160), step });
    console.log("ERR", it.name, String(e).slice(0,120));
    fs.writeFileSync(OUTP, JSON.stringify(results, null, 1));
  }
}
fs.writeFileSync(OUTP, JSON.stringify(results, null, 1));
console.log("ALL DONE", results.length);
relay.close();
