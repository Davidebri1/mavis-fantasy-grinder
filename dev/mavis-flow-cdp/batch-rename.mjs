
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
const ROOT = "https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c";
const results = [];
for (const it of items) {
  await txt("goto", { tabId: TAB, url: ROOT }, 25000);
  await new Promise(r=>setTimeout(r,7000));
  const open = await txt("evaluate", { tabId: TAB, maxChars: 1200, expression: "(() => { const want=" + JSON.stringify(it.source) + "; for (const t of document.querySelectorAll('flow-video-tile, flow-image-tile')) { const b=t.querySelector('.footer-left'); const n=b?(b.getAttribute('aria-label')||'').trim():''; if (n === want || n.indexOf(want)===0) { const img=t.querySelector('img'); (img||b).click(); return n; } } return null; })()" }, 20000);
  if (!open) { results.push({ source: it.source, ok:false, err:"tile not found" }); console.log("MISS", it.source); continue; }
  await new Promise(r=>setTimeout(r,3000));
  const f = await txt("evaluate", { tabId: TAB, maxChars: 800, expression: ex("expr-rename.js") }, 20000);
  let F = {}; try { F = JSON.parse(String(f).trim()); } catch(e) {}
  if (!F.found) { results.push({ source: it.source, ok:false, err:"no title field" }); console.log("NOFIELD", it.source); continue; }
  await txt("click", { tabId: TAB, x: F.x, y: F.y });
  await new Promise(r=>setTimeout(r,350));
  await txt("press_key", { tabId: TAB, keys: "Control+a" });
  await new Promise(r=>setTimeout(r,200));
  await txt("type", { tabId: TAB, x: F.x, y: F.y, text: it.name });
  await new Promise(r=>setTimeout(r,400));
  await txt("press_key", { tabId: TAB, keys: "Enter" });
  await new Promise(r=>setTimeout(r,1500));
  const back = await txt("evaluate", { tabId: TAB, maxChars: 600, expression: ex("expr-readname.js") }, 20000);
  let B = {}; try { B = JSON.parse(String(back).trim()); } catch(e) {}
  const ok = B.value === it.name;
  results.push({ source: it.source, name: it.name, ok, readback: B.value });
  console.log((ok ? "OK  " : "FAIL") + " " + it.source + " -> " + B.value);
  fs.writeFileSync(path.join(path.dirname(process.argv[3]), "rename-results.json"), JSON.stringify(results, null, 1));
}
fs.writeFileSync(path.join(path.dirname(process.argv[3]), "rename-results.json"), JSON.stringify(results, null, 1));
console.log("DONE");
relay.close();
