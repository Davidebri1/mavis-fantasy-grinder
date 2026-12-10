import { connectRelay } from './relayclient.mjs';
import fs from 'node:fs';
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

const PRELUDE = `const biggestScroller = () => {
  const s = [];
  for (const el of document.querySelectorAll("div,main,section")) { if (el.scrollHeight > el.clientHeight+120 && el.clientHeight>200) s.push(el); }
  return s.sort((a,b)=>b.clientHeight-a.clientHeight)[0] || null;
};
const labelOf = (t) => { const b = t.querySelector(".footer-left"); return b ? (b.getAttribute("aria-label")||"").trim() : ""; };
const withLabel = (LABEL) => Array.from(document.querySelectorAll("flow-video-tile, flow-image-tile")).filter(t => labelOf(t) === LABEL);
const menuItems = () => Array.from(document.querySelectorAll("[role=menuitem], .mat-mdc-menu-item"));`;

// scroll until >= NEED tiles with this label are rendered, then return the Nth one's rect
const FINDOCC = `(async () => { ${PRELUDE}
  const LABEL = __LABEL__; const N = __N__; const NEED = __NEED__;
  const sc = biggestScroller();
  const max = sc ? Math.max(0, sc.scrollHeight - sc.clientHeight) : 0;
  let pos = sc ? sc.scrollTop : 0;
  let found = [];
  for (let pass = 0; pass < 3; pass++) {
    while (true) {
      found = withLabel(LABEL);
      if (found.length >= NEED) break;
      if (!sc) return {found:false, why:"no scroller", have:found.length};
      const next = Math.min(pos + Math.max(200, Math.floor(sc.clientHeight*0.8)), max);
      sc.scrollTop = next;
      await new Promise(function(r){ setTimeout(r,280); });
      if (sc.scrollTop >= max - 2) {
        sc.scrollTop = 0; pos = 0;
        await new Promise(function(r){ setTimeout(r,350); });
        found = withLabel(LABEL);
        if (found.length >= NEED) break;
        break;
      }
      pos = sc.scrollTop;
    }
    if (found.length >= NEED) break;
  }
  if (found.length < NEED) return {found:false, why:"not enough rendered", have:found.length};
  const t = found[N-1];
  const r = t.getBoundingClientRect();
  const vh = window.innerHeight || 900;
  if ((r.top < 70 || r.bottom > vh-40) && sc) {
    sc.scrollTop = Math.max(0, sc.scrollTop + (r.top + r.height/2) - vh/2);
    await new Promise(function(r2){ setTimeout(r2,450); });
  }
  const t2 = withLabel(LABEL)[N-1];
  const r2 = t2.getBoundingClientRect();
  return {found:true, have:found.length, x:Math.round(r2.x+r2.width/2), y:Math.round(r2.y+r2.height/2)};
})()`;

const OPENMENU = `(async () => { ${PRELUDE}
  const LABEL = __LABEL__; const N = __N__;
  for (let attempt = 0; attempt < 5; attempt++) {
    const list = withLabel(LABEL);
    if (list.length < N) return "gone:" + list.length;
    const t = list[N-1];
    const btn = t.querySelector("button[aria-label='More options']");
    if (!btn) { await new Promise(function(r){ setTimeout(r,350); }); continue; }
    btn.click();
    for (let i = 0; i < 8; i++) {
      await new Promise(function(r){ setTimeout(r,350); });
      if (menuItems().length > 0) return "clicked";
    }
  }
  return "no-menu-items";
})()`;

const CLICKITEM = `(() => {
  const items = Array.from(document.querySelectorAll("[role=menuitem], .mat-mdc-menu-item"));
  if (!items.length) return {clicked:false, why:"no items"};
  const alnum = (t) => (t||"").split("").filter(c => (c >= "a" && c <= "z") || (c >= "0" && c <= "9")).join("").toLowerCase();
  let el = items.find(e => alnum(e.innerText).indexOf("movetotra") >= 0);
  let how = "stem";
  if (!el) { el = items.find(e => (e.innerText||"").trim().toLowerCase().indexOf("delete") === 0); how = "ligature"; }
  if (!el) { el = items[items.length-1]; how = "last"; }
  el.click();
  return {clicked:true, how:how};
})()`;

const COUNT = `(() => { ${PRELUDE}
  return {count: withLabel(__LABEL__).length};
})()`;

await raw('goto',{tabId:TAB,url:'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c'},30000);
await sleep(12000);
const results = [];
for (const it of items) {
  const rec = { label: it.label, mode: "occurrence", ok:false };
  try {
    const fo = FINDOCC.replace('__LABEL__', JSON.stringify(it.label)).replace('__N__', String(it.trashOcc)).replace('__NEED__', String(it.need || 2));
    const om2 = OPENMENU.replace('__LABEL__', JSON.stringify(it.label)).replace('__N__', String(it.trashOcc));
    const before = JSON.parse(String(await ev(COUNT.replace('__LABEL__', JSON.stringify(it.label)), 40000)));
    rec.before = before.count;
    let loc = JSON.parse(String(await ev(fo, 120000)));
    rec.loc = loc;
    if (!loc.found) { rec.err='not found: '+JSON.stringify(loc); results.push(rec); console.log('MISS', it.label); fs.writeFileSync(OUT, JSON.stringify(results,null,1)); continue; }
    await raw('hover',{tabId:TAB,x:loc.x,y:loc.y},20000);
    await sleep(700);
    const om = String(await ev(om2, 90000)).trim();
    rec.menu = om;
    if (!om.startsWith('clicked')) { rec.err='menu not opened: '+om; results.push(rec); console.log('NOMENU', it.label, om); fs.writeFileSync(OUT, JSON.stringify(results,null,1)); continue; }
    const ci = JSON.parse(String(await ev(CLICKITEM, 40000)));
    rec.item = ci;
    if (!ci.clicked) { rec.err='menu item not found'; results.push(rec); console.log('NOITEM', it.label); fs.writeFileSync(OUT, JSON.stringify(results,null,1)); continue; }
    await sleep(3200);
    const after = JSON.parse(String(await ev(COUNT.replace('__LABEL__', JSON.stringify(it.label)), 40000)));
    rec.after = after.count;
    rec.ok = (after.count === rec.before - 1);
    rec.err = rec.ok ? null : ('count did not drop: ' + rec.before + ' -> ' + after.count);
    results.push(rec);
    console.log((rec.ok?'OK  ':'FAIL'), it.label, rec.before, '->', after.count);
    fs.writeFileSync(OUT, JSON.stringify(results,null,1));
  } catch (e) {
    rec.err = 'EXC ' + String(e).slice(0,160); results.push(rec); console.log('EXC', it.label, rec.err);
    fs.writeFileSync(OUT, JSON.stringify(results,null,1));
  }
}
fs.writeFileSync(OUT, JSON.stringify(results,null,1));
console.log('DONE ok=' + results.filter(r=>r.ok).length + '/' + items.length);
relay.close();