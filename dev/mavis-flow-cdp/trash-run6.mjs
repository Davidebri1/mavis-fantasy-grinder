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
async function ev(expr,ms){ const r=await raw('evaluate',{tabId:TAB,maxChars:20000,expression:expr},ms||120000); return r&&r.text!==undefined?String(r.text):JSON.stringify(r); }
const sleep = ms => new Promise(r=>setTimeout(r,ms));

const PRELUDE = `const HASH = (s) => { let h = 2166136261; for (let i=0;i<s.length;i++){ h ^= s.charCodeAt(i); h = (h * 16777619) >>> 0; } return h.toString(16); };
const stableId = (t) => {
  const img = t.querySelector("img");
  const mid = img ? (img.getAttribute("data-media-id")||"") : "";
  if (mid) return "mid:" + mid;
  const src = img ? (img.getAttribute("src")||"") : "";
  const clean = src.split("?")[0];
  const seg = clean.split("/").pop() || clean || "empty";
  return "src:" + seg;
};
const biggestScroller = () => {
  const s = [];
  for (const el of document.querySelectorAll("div,main,section")) { if (el.scrollHeight > el.clientHeight+120 && el.clientHeight>200) s.push(el); }
  return s.sort((a,b)=>b.clientHeight-a.clientHeight)[0] || null;
};
const findTile = (LABEL, WANT) => {
  for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) {
    const b = t.querySelector(".footer-left");
    const n = b ? (b.getAttribute("aria-label")||"").trim() : "";
    if (n !== LABEL) continue;
    if (HASH(stableId(t)) === WANT) return t;
  }
  return null;
};
const centre = (t) => {
  const sc = biggestScroller();
  if (!sc) return;
  const r = t.getBoundingClientRect();
  const vh = window.innerHeight || 900;
  if (r.top > 90 && r.bottom < vh - 60) return;
  sc.scrollTop = Math.max(0, sc.scrollTop + (r.top + r.height/2) - vh/2);
};
const menuItems = () => Array.from(document.querySelectorAll("[role=menuitem], .mat-mdc-menu-item"));`;

// scroll-search the whole grid for the exact hash, then centre the tile
const LOCATE = `(async () => { ${PRELUDE}
  const LABEL = __LABEL__; const WANT = __HASH__;
  const sc = biggestScroller();
  let hit = findTile(LABEL, WANT);
  let steps = 0;
  if (!hit && sc) {
    const max = Math.max(0, sc.scrollHeight - sc.clientHeight);
    for (let pass = 0; pass < 2 && !hit; pass++) {
      let pos = sc.scrollTop;
      while (!hit && steps < 500) {
        const next = Math.min(pos + Math.max(200, Math.floor(sc.clientHeight*0.8)), max);
        sc.scrollTop = next;
        await new Promise(function(r){ setTimeout(r,260); });
        hit = findTile(LABEL, WANT); steps++;
        if (hit) break;
        if (sc.scrollTop >= max - 2) { sc.scrollTop = 0; await new Promise(function(r){ setTimeout(r,320); }); hit = findTile(LABEL, WANT); steps++; break; }
        pos = sc.scrollTop;
      }
    }
  }
  if (!hit) return {found:false, steps:steps};
  centre(hit);
  await new Promise(function(r){ setTimeout(r,400); });
  hit = findTile(LABEL, WANT) || hit;
  const r = hit.getBoundingClientRect();
  const vh = window.innerHeight || 900;
  return {found:true, steps:steps, visible: (r.top > 0 && r.bottom < vh), x:Math.round(r.x+r.width/2), y:Math.round(r.y+r.height/2)};
})()`;

// open the tile overflow menu, retrying with a re-find until items appear
const OPENMENU = `(async () => { ${PRELUDE}
  const LABEL = __LABEL__; const WANT = __HASH__;
  for (let attempt = 0; attempt < 4; attempt++) {
    let hit = findTile(LABEL, WANT);
    if (!hit) {
      const sc = biggestScroller();
      if (sc) {
        const max = Math.max(0, sc.scrollHeight - sc.clientHeight);
        let pos = sc.scrollTop;
        for (let pass = 0; pass < 2 && !hit; pass++) {
          while (!hit) {
            const next = Math.min(pos + Math.max(200, Math.floor(sc.clientHeight*0.8)), max);
            sc.scrollTop = next;
            await new Promise(function(r){ setTimeout(r,260); });
            hit = findTile(LABEL, WANT);
            if (hit) break;
            if (sc.scrollTop >= max - 2) { sc.scrollTop = 0; await new Promise(function(r){ setTimeout(r,320); }); hit = findTile(LABEL, WANT); break; }
            pos = sc.scrollTop;
          }
          if (hit) break;
        }
      }
    }
    if (!hit) return "gone";
    centre(hit);
    await new Promise(function(r){ setTimeout(r,450); });
    hit = findTile(LABEL, WANT) || hit;
    const btn = hit.querySelector("button[aria-label='More options']");
    if (!btn) { await new Promise(function(r){ setTimeout(r,400); }); continue; }
    btn.click();
    for (let i = 0; i < 8; i++) {
      await new Promise(function(r){ setTimeout(r,350); });
      if (menuItems().length > 0) return "clicked";
    }
  }
  return "no-menu-items";
})()`;

// Material renders "<icon ligature>\n<label>"; "delete" is the ligature of Move to trash.
const CLICKITEM = `(() => {
  const items = Array.from(document.querySelectorAll("[role=menuitem], .mat-mdc-menu-item"));
  if (!items.length) return {clicked:false, why:"no items"};
  const alnum = (t) => (t||"").split("").filter(c => (c >= "a" && c <= "z") || (c >= "0" && c <= "9")).join("").toLowerCase();
  let el = items.find(e => alnum(e.innerText).indexOf("movetotra") >= 0);
  let how = "stem";
  if (!el) { el = items.find(e => (e.innerText||"").trim().toLowerCase().indexOf("delete") === 0); how = "ligature"; }
  if (!el) { el = items[items.length-1]; how = "last"; }
  el.click();
  return {clicked:true, how:how, n:items.length};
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
await sleep(12000);
const results = [];
for (const it of items) {
  const rec = { label: it.label, hash: it.h, occ: it.o, keeper: it.keeper, ok:false };
  try {
    const lexpr = LOCATE.replace('__LABEL__', JSON.stringify(it.label)).replace('__HASH__', JSON.stringify(it.h));
    const mexpr = OPENMENU.replace('__LABEL__', JSON.stringify(it.label)).replace('__HASH__', JSON.stringify(it.h));
    let loc = JSON.parse(String(await ev(lexpr, 120000)));
    rec.steps = loc.steps;
    if (!loc.found) { rec.err='hash not found in grid'; results.push(rec); console.log('MISS', it.label); fs.writeFileSync(OUT, JSON.stringify(results,null,1)); continue; }
    await raw('hover',{tabId:TAB,x:loc.x,y:loc.y},20000);
    await sleep(700);
    const om = String(await ev(mexpr, 120000)).trim();
    rec.menu = om;
    if (!om.startsWith('clicked')) { rec.err='menu not opened: '+om; results.push(rec); console.log('NOMENU', it.label, om); fs.writeFileSync(OUT, JSON.stringify(results,null,1)); continue; }
    const ci = JSON.parse(String(await ev(CLICKITEM, 40000)));
    rec.item = ci;
    if (!ci.clicked) { rec.err='menu item not found'; results.push(rec); console.log('NOITEM', it.label); fs.writeFileSync(OUT, JSON.stringify(results,null,1)); continue; }
    await sleep(3000);
    const gs = JSON.parse(String(await ev(GROUPSTATE.replace('__LABEL__', JSON.stringify(it.label)).replace('__HASH__', JSON.stringify(it.h)).replace('__KEEPER__', JSON.stringify(it.keeper||'')), 40000)));
    rec.groupState = gs;
    rec.ok = (gs.target === 0);
    rec.err = rec.ok ? null : ('target still present: '+JSON.stringify(gs));
    results.push(rec);
    console.log((rec.ok?'OK  ':'FAIL'), it.label, '->', JSON.stringify(gs), ci.how||'');
    fs.writeFileSync(OUT, JSON.stringify(results,null,1));
  } catch (e) {
    rec.err = 'EXC ' + String(e).slice(0,160); results.push(rec); console.log('EXC', it.label, rec.err);
    fs.writeFileSync(OUT, JSON.stringify(results,null,1));
  }
}
fs.writeFileSync(OUT, JSON.stringify(results,null,1));
console.log('DONE ok=' + results.filter(r=>r.ok).length + '/' + items.length);
relay.close();