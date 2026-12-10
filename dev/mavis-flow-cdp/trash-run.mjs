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
async function ev(expr,ms){ const r=await raw('evaluate',{tabId:TAB,maxChars:60000,expression:expr},ms||45000); return r&&r.text!==undefined?String(r.text):JSON.stringify(r); }
const sleep = ms => new Promise(r=>setTimeout(r,ms));
const results = [];
const FIND = '(() => { const label=' + JSON.stringify('__LABEL__') + '; const tail=' + JSON.stringify('__TAIL__') + '; const s=[]; for (const el of document.querySelectorAll("div,main,section")) { if (el.scrollHeight > el.clientHeight+120 && el.clientHeight>200) s.push(el); } const sc = s.sort((a,b)=>b.clientHeight-a.clientHeight)[0]||null; const match = () => { for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) { const b=t.querySelector(".footer-left"); const n=b?(b.getAttribute("aria-label")||"").trim():""; if (n!==label) continue; if (tail && tail !== "__TAIL__") { const img=t.querySelector("img"); const src=img?(img.getAttribute("src")||""):""; if (!src.endsWith(tail)) continue; } return t; } return null; }; return (async () => { let hit=match(); if (!hit && sc) { const max=sc.scrollHeight-sc.clientHeight; let pos=0; while (pos<=max) { sc.scrollTop=Math.min(pos+Math.floor(sc.clientHeight*0.8),max); await new Promise(function(r){setTimeout(r,450);}); hit=match(); if (hit) break; if (sc.scrollTop>=max) break; pos=sc.scrollTop; } } if (!hit) return {found:false}; const r=hit.getBoundingClientRect(); return {found:true, x:Math.round(r.x+r.width/2), y:Math.round(r.y+r.height/2), w:Math.round(r.width), h:Math.round(r.height)}; })(); })()';
const OPENMENU = '(() => { const label=' + JSON.stringify('__LABEL__') + '; const tail=' + JSON.stringify('__TAIL__') + '; for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) { const b=t.querySelector(".footer-left"); const n=b?(b.getAttribute("aria-label")||"").trim():""; if (n!==label) continue; if (tail && tail !== "__TAIL__") { const img=t.querySelector("img"); const src=img?(img.getAttribute("src")||""):""; if (!src.endsWith(tail)) continue; } const btn=t.querySelector("button[aria-label=\'More options\']"); if (btn) { btn.click(); return "clicked"; } return "no-more-btn"; } return "gone"; })()';
const CLICKITEM = '(() => { const want=' + JSON.stringify('__ITEM__') + '; for (const e of document.querySelectorAll("[role=menuitem], .mat-mdc-menu-item")) { const t=(e.innerText||"").replace(/\\s+/g," ").trim(); if (t.toLowerCase().indexOf(want.toLowerCase())>=0) { const r=e.getBoundingClientRect(); e.click(); return {clicked:true, text:t, x:Math.round(r.x+r.width/2), y:Math.round(r.y+r.height/2)}; } } return {clicked:false, items:Array.from(document.querySelectorAll("[role=menuitem]")).map(e=>(e.innerText||"").replace(/\\s+/g," ").trim())}; })()';
await raw('goto',{tabId:TAB,url:'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c'},25000);
await sleep(9000);
for (const it of items) {
  const rec = { label: it.label, srcTail: it.srcTail || null, ok:false };
  try {
    const findExpr = FIND.replace('__LABEL__', JSON.stringify(it.label).slice(1,-1)).replace('__TAIL__', JSON.stringify(it.srcTail || '').slice(1,-1));
    const f = JSON.parse(String(await ev(findExpr, 60000)));
    if (!f.found) { rec.err='tile not found'; results.push(rec); console.log('MISS', it.label); fs.writeFileSync(OUT, JSON.stringify(results,null,1)); continue; }
    await raw('hover',{tabId:TAB,x:f.x,y:f.y},15000);
    await sleep(800);
    const omRaw = String(await ev(OPENMENU.replace('__LABEL__', JSON.stringify(it.label).slice(1,-1)).replace('__TAIL__', JSON.stringify(it.srcTail || '').slice(1,-1)), 30000));
    let om; try { om = JSON.parse(omRaw.trim()); } catch(e) { om = omRaw.trim(); }
    rec.menu = om;
    if (om !== 'clicked') { rec.err='menu not opened: '+String(om); results.push(rec); console.log('NOMENU', it.label, om); fs.writeFileSync(OUT, JSON.stringify(results,null,1)); continue; }
    await sleep(1600);
    const ci = JSON.parse(String(await ev(CLICKITEM.replace('__ITEM__', 'Move to trash'), 30000)));
    rec.item = ci;
    if (!ci.clicked) { rec.err='item not found'; results.push(rec); console.log('NOITEM', it.label); fs.writeFileSync(OUT, JSON.stringify(results,null,1)); continue; }
    await sleep(3000);
    const conf = await ev('(() => { const b=Array.from(document.querySelectorAll("button")).find(x=>/^(delete|trash|move to trash|confirm)$/i.test((x.innerText||"").trim())); if (b) { b.click(); return "confirmed:"+(b.innerText||"").trim(); } return "no-dialog"; })()', 25000);
    rec.confirm = String(conf).slice(0,120);
    await sleep(2500);
    const still = JSON.parse(String(await ev('(() => { for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) { const b=t.querySelector(".footer-left"); const n=b?(b.getAttribute("aria-label")||"").trim():""; if (n === ' + JSON.stringify(it.label) + ') return true; } return false; })()', 30000)));
    rec.stillInGrid = still;
    rec.ok = true;
    results.push(rec);
    console.log('DONE', it.label, 'stillInGrid=', still);
  } catch (e) { rec.err = String(e).slice(0,160); results.push(rec); console.log('ERR', it.label, rec.err); }
  fs.writeFileSync(OUT, JSON.stringify(results,null,1));
}
fs.writeFileSync(OUT, JSON.stringify(results,null,1));
console.log('COMPLETE', results.length, 'ok=', results.filter(r=>r.ok).length);
relay.close();