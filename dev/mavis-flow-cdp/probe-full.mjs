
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
const FLOW_URL = "https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c";
const grp = await txt("group_status", {}, 15000);
console.log("GROUP:", String(grp).slice(0, 400));
let TAB = null;
const gm = String(grp).match(/tabId (\d+)/);
if (gm) TAB = Number(gm[1]);
await txt("goto", { tabId: TAB, url: FLOW_URL }, 25000);
await new Promise(r => setTimeout(r, 9000));
console.log("WHO:", await txt("evaluate", { tabId: TAB, maxChars: 900, expression: ex("expr-who.js") }, 25000));
const toks = await txt("evaluate", { tabId: TAB, maxChars: 4000, expression: ex("expr-toks.js") });
console.log("TOKS:", toks);
let T = {}; try { T = JSON.parse(toks.trim()); } catch(e) { console.log("tok parse fail"); }

if (T.img && T.img.src) {
  const bare = String(T.img.src).split("=")[0];
  const variants = [bare, bare+"=s512-rw", bare+"=s1600-rw", bare+"=s3200-rw", bare+"=s0-rw"];
  fs.writeFileSync(path.join(DIR, "expr-variants.js"), "(async () => {\n  const vs = " + JSON.stringify(variants) + ";\n  const out = [];\n  for (const u of vs) {\n    try { const r = await fetch(u, { credentials: \"include\" }); const b = await r.blob(); out.push({ tail: u.slice(-24), status: r.status, ct: r.headers.get(\"content-type\"), bytes: b.size }); }\n    catch(e) { out.push({ tail: u.slice(-24), err: String(e).slice(0,90) }); }\n  }\n  return out;\n})()");
  console.log("IMAGE VARIANTS:", await txt("evaluate", { tabId: TAB, maxChars: 6000, expression: ex("expr-variants.js") }, 60000));
  const name = T.img.name || "asset.jpg";
  fs.writeFileSync(path.join(DIR, "expr-dlimg.js"), "(async () => {\n  const bare = " + JSON.stringify(bare) + ";\n  const name = " + JSON.stringify(name) + ";\n  const cands = [bare+\"=s3200-rw\", bare+\"=s1600-rw\", bare];\n  let best = null;\n  for (const u of cands) {\n    try { const r = await fetch(u, {credentials:\"include\"}); const b = await r.blob(); if (!best || b.size > best.bytes) best = { u, bytes: b.size, blob: b }; } catch(e) {}\n  }\n  if (!best) return { err: \"no fetch\" };\n  const a = document.createElement(\"a\");\n  a.href = URL.createObjectURL(best.blob);\n  a.download = name;\n  document.body.appendChild(a); a.click();\n  return { name, bytes: best.bytes, used: best.u.slice(-16) };\n})()");
  console.log("IMAGE DOWNLOAD:", await txt("evaluate", { tabId: TAB, maxChars: 3000, expression: ex("expr-dlimg.js") }, 60000));
}
if (T.vid && T.vid.src) {
  fs.writeFileSync(path.join(DIR, "expr-dlvid.js"), "(async () => {\n  const u = " + JSON.stringify(T.vid.src) + ";\n  const name = " + JSON.stringify(T.vid.name) + ";\n  try {\n    const r = await fetch(u, { credentials: \"include\" });\n    const b = await r.blob();\n    if (b.size > 1000000) { const a = document.createElement(\"a\"); a.href = URL.createObjectURL(b); a.download = name + \".mp4\"; document.body.appendChild(a); a.click(); }\n    return { status: r.status, ct: r.headers.get(\"content-type\"), bytes: b.size, name };\n  } catch(e) { return { err: String(e).slice(0,120) }; }\n})()");
  console.log("VIDEO FETCH:", await txt("evaluate", { tabId: TAB, maxChars: 3000, expression: ex("expr-dlvid.js") }, 120000));
}
relay.close();
