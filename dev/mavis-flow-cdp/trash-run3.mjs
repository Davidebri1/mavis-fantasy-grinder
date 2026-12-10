import { connectRelay } from './relayclient.mjs';
import fs from 'node:fs';
import path from 'node:path';
const DIR = path.dirname(process.argv[1]);
const TAB = Number(process.argv[2]);
const PLAN = process.argv[3];
const OUT = process.argv[4];
const items = JSON.parse(fs.readFileSync(PLAN,'utf8'));
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||25000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
async function ev(expr,ms){ const r=await raw('evaluate',{tabId:TAB,maxChars:20000,expression:expr},ms||90000); return r&&r.text!==undefined?String(r.text):JSON.stringify(r); }
const sleep = ms => new Promise(r=>setTimeout(r,ms));

const PRELUDE = `const HASH = (s) => { let h = 2166136261; for (let i=0;i<s.length;i++){ h ^= s.charCodeAt(i); h = (h * 16777619) >>> 0; } return h.toString(16); };
const stableId = (t) => {
  const img = t.querySelector("img");
  const mid = img ? (img.getAttribute("data-media-id")||"") : "";
  if (mid) return "mid:" + mid;
  const src = img ? (img.getAttribute("src")||"") : "";
  const clean = src.split("?")[0].replace(/=s[0-9]+(-rw)?$/,"");
  const seg = clean.split("/").pop() || clean || "empty";
  return "src:" + seg;
};
const biggestScroller = () => {
  const s = [];
  for (const el of document.querySelectorAll("div,main,section")) { if (el.scrollHeight > el.clientHeight+120 && el.clientHeight>200) s.push(el); }
  return s.sort((a,b)=>b.clientHeight-a.clientHeight)[0] || null;
};`;

const LOCATE = `(async () => { ${PRELUDE}
  const LABEL = __LABEL__; const WANT = __HASH__;
  const find = () => {
    for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) {
      const b = t.querySelector(".footer-left");
      const n = b ? (b.getAttribute("aria-label")||"").trim() : "";
      if (n !== LABEL) continue;
      if (HASH(stableId(t)) === WANT) return t;
    }
    return null;
  };
  const sc = biggestScroller();
  let hit = find();
  let steps = 0;
  if (!hit && sc) {
    const max = Math.max(0, sc.scrollHeight - sc.clientHeight);
    let pos = sc.scrollTop;
    while (!hit && steps < 90) {
      const next = Math.min(pos + Math.max(200, Math.floor(sc.clientHeight*0.8)), max);
      sc.scrollTop = next;
      await new Promise(function(r){ setTimeout(r,380); });
      hit = find();
      steps++;
      if (hit) break;
      if (sc.scrollTop >= max - 2) { sc.scrollTop = 0; await new Promise(function(r){ setTimeout(r,420); }); hit = find(); break; }
      pos = sc.scrollTop;
    }
  }
  if (!hit) return {found:false, steps:steps};
  const vh = window.innerHeight || 900;
  let r = hit.getBoundingClientRect();
  if ((r.top < 70 || r.bottom > vh-30) && sc) {
    sc.scrollTop = Math.max(0, r.top + r.height/2 - sc.clientHeight/2);
    await new Promise(function(r2){ setTimeout(r2,450); });
    r = hit.getBoundingClientRect();
  }
  return {found:true, steps:steps, x:Math.round(r.x+r.width/2), y:Math.round(r.y+r.height/2)};
})()`;

const OPENMENU = `(() => { ${PRELUDE}
  const LABEL = __LABEL__; const WANT = __HASH__;
  for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) {
    const b = t.querySelector(".footer-left");
    const n = b ? (b.getAttribute("aria-label")||"").trim() : "";
    if (n !== LABEL) continue;
    if (HASH(stableId(t)) !== WANT) continue;
    const btn = t.querySelector("button[aria-label='More options']");
    if (btn) { btn.click(); return "clicked"; }
    return "no-more-btn";
  }
  return "gone";
})()`;

const CLICKITEM = `(() => {
  const want = 'Move to trash';
  for (const e of document.querySelectorAll("[role=menuitem], .mat-mdc-menu-item")) {
    const t = (e.innerText||"").replace(/\s+/g," ").trim();
    if (t.toLowerCase().indexOf(want.toLowerCase())>=0) { e.click(); return {clicked:true, text:t}; }
  }
  return {clicked:false, items:Array.from(document.querySelectorAll("[role=menuitem]")).map(e=>(e.innerText||"").replace(/\s+/g," ").trim())};
})()`;

const GROUPSTATE = `(() => { ${PRELUDE}
  const LABEL = __LABEL__; const WANT = __HASH__; const KEEPER = __KEEPER__;
  let total=0, target=0, keeper=0;
  for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) {
    const b = t.querySelector(".footer-left");
    const n = b ? (b.getAttribute("aria-label")||"").trim() : "";
    if (n !== LABEL) continue;
    total++;
    const h = HASH(stableId(t));
    if (h === WANT) target++;
    if (h === KEEPER) keeper++;
  }
  return {total:total, target:target, keeper:keeper};
})()`;

await raw('goto',{tabId:TAB,url:'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c'},30000);
await sleep(11000);
const results = [];
for (const it of items) {
  const rec = { label: it.label, hash: it.h, occ: it.o, keeper: it.keeper, ok:false };
  try {
    const lexpr = LOCATE.replace('__LABEL__', JSON.stringify(it.label)).replace('__HASH__', JSON.stringify(it.h));
    let loc = JSON.parse(String(await ev(lexpr, 90000)));
    rec.steps = loc.steps;
    if (!loc.found) { rec.err='no exact media-id match (scanned)'; results.push(rec); console.log('MISS', it.label); fs.writeFileSync(OUT, JSON.stringify(results,null,1)); continue; }
    await raw('hover',{tabId:TAB,x:loc.x,y:loc.y},20000);
    await sleep(900);
    const om = String(await ev(OPENMENU.replace('__LABEL__', JSON.stringify(it.label)).replace('__HASH__', JSON.stringify(it.h)), 40000)).trim();
    rec.menu = om;
    if (om !== 'clicked') { rec.err='menu not opened: '+om; results.push(rec); console.log('NOMENU', it.label, om); fs.writeFileSync(OUT, JSON.stringify(results,null,1)); continue; }
    await sleep(1500);
    const ci = JSON.parse(String(await ev(CLICKITEM, 40000)));
    rec.item = ci;
    if (!ci.clicked) { rec.err='menu item not found: '+JSON.stringify(ci.items); results.push(rec); console.log('NOITEM', it.label); fs.writeFileSync(OUT, JSON.stringify(results,null,1)); continue; }
    await sleep(3200);
    const gs = JSON.parse(String(await ev(GROUPSTATE.replace('__LABEL__', JSON.stringify(it.label)).replace('__HASH__', JSON.stringify(it.h)).replace('__KEEPER__', JSON.stringify(it.keeper||'')), 40000)));
    rec.groupState = gs;
    rec.ok = (gs.target === 0);
    rec.err = rec.ok ? null : ('target still present: '+JSON.stringify(gs));
    results.push(rec);
    console.log((rec.ok?'OK  ':'FAIL'), it.label, '->', JSON.stringify(gs));
    fs.writeFileSync(OUT, JSON.stringify(results,null,1));
  } catch (e) {
    rec.err = 'EXC ' + String(e).slice(0,160); results.push(rec); console.log('EXC', it.label, rec.err);
    fs.writeFileSync(OUT, JSON.stringify(results,null,1));
  }
}
fs.writeFileSync(OUT, JSON.stringify(results,null,1));
console.log('DONE ok=' + results.filter(r=>r.ok).length + '/' + items.length);
relay.close();