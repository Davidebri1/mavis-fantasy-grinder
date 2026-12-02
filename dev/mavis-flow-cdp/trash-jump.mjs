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
async function ev(expr,ms){ const r=await raw('evaluate',{tabId:TAB,maxChars:12000,expression:expr},ms||40000); return r&&r.text!==undefined?String(r.text):JSON.stringify(r); }
const sleep = ms => new Promise(r=>setTimeout(r,ms));

const PRELUDE = `const biggestScroller = () => {
  const s = [];
  for (const el of document.querySelectorAll("div,main,section")) { if (el.scrollHeight > el.clientHeight+120 && el.clientHeight>200) s.push(el); }
  return s.sort((a,b)=>b.clientHeight-a.clientHeight)[0] || null;
};
const labelOf = (t) => { const b = t.querySelector(".footer-left"); return b ? (b.getAttribute("aria-label")||"").trim() : ""; };
const withLabel = (LABEL) => Array.from(document.querySelectorAll("flow-video-tile, flow-image-tile")).filter(t => labelOf(t) === LABEL);
const menuItems = () => Array.from(document.querySelectorAll("[role=menuitem], .mat-mdc-menu-item"));`;

// jump straight to the estimated grid position for the target, then take the rendered tile with that label
const JUMP = `(async () => { ${PRELUDE}
  const LABEL = __LABEL__; const RATIO = __RATIO__;
  const sc = biggestScroller();
  if (!sc) return {found:false, why:"no scroller"};
  const max = Math.max(0, sc.scrollHeight - sc.clientHeight);
  const offsets = [0, -0.03, 0.03, -0.06, 0.06, -0.10, 0.10];
  for (const off of offsets) {
    const r = Math.min(0.995, Math.max(0.005, RATIO + off));
    sc.scrollTop = Math.round(max * r);
    await new Promise(function(x){ setTimeout(x,900); });
    const list = withLabel(LABEL);
    if (list.length >= 1) {
      const t = list[0];
      const b = t.getBoundingClientRect();
      const vh = window.innerHeight || 900;
      if (b.top < 60 || b.bottom > vh - 40) {
        sc.scrollTop = Math.max(0, sc.scrollTop + (b.top + b.height/2) - vh/2);
        await new Promise(function(x){ setTimeout(x,700); });
      }
      const t2 = withLabel(LABEL)[0];
      const bb = t2.getBoundingClientRect();
      return {found:true, ratio:r, have:list.length, x:Math.round(bb.x+bb.width/2), y:Math.round(bb.y+bb.height/2)};
    }
  }
  return {found:false, why:"label not rendered at any offset"};
})()`;

const OPENMENU = `(async () => { ${PRELUDE}
  const LABEL = __LABEL__;
  for (let attempt = 0; attempt < 5; attempt++) {
    const list = withLabel(LABEL);
    if (!list.length) return "gone";
    const t = list[0];
    const btn = t.querySelector("button[aria-label='More options']");
    if (!btn) { await new Promise(function(r){ setTimeout(r,400); }); continue; }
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

await raw('goto',{tabId:TAB,url:'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c'},30000);
await sleep(12000);
const results = [];
for (const it of items) {
  const rec = { label: it.label, ratio: it.ratio, ok:false };
  try {
    const loc = JSON.parse(String(await ev(JUMP.replace('__LABEL__', JSON.stringify(it.label)).replace('__RATIO__', String(it.ratio)), 60000)));
    rec.loc = loc;
    if (!loc.found) { rec.err='not found'; results.push(rec); console.log('MISS', it.label); fs.writeFileSync(OUT, JSON.stringify(results,null,1)); continue; }
    await raw('hover',{tabId:TAB,x:loc.x,y:loc.y},20000);
    await sleep(700);
    const om = String(await ev(OPENMENU.replace('__LABEL__', JSON.stringify(it.label)), 40000)).trim();
    rec.menu = om;
    if (!om.startsWith('clicked')) { rec.err='menu not opened: '+om; results.push(rec); console.log('NOMENU', it.label, om); fs.writeFileSync(OUT, JSON.stringify(results,null,1)); continue; }
    const ci = JSON.parse(String(await ev(CLICKITEM, 40000)));
    rec.item = ci;
    if (!ci.clicked) { rec.err='menu item not found'; results.push(rec); console.log('NOITEM', it.label); fs.writeFileSync(OUT, JSON.stringify(results,null,1)); continue; }
    await sleep(3000);
    rec.ok = true;
    results.push(rec);
    console.log('OK  ', it.label, 'ratio', it.ratio, ci.how);
    fs.writeFileSync(OUT, JSON.stringify(results,null,1));
  } catch (e) {
    rec.err = 'EXC ' + String(e).slice(0,160); results.push(rec); console.log('EXC', it.label, rec.err);
    fs.writeFileSync(OUT, JSON.stringify(results,null,1));
  }
}
fs.writeFileSync(OUT, JSON.stringify(results,null,1));
console.log('DONE ok=' + results.filter(r=>r.ok).length + '/' + items.length);
relay.close();