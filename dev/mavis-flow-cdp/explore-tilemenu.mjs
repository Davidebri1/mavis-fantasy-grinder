import { connectRelay } from './relayclient.mjs';
import fs from 'node:fs';
import path from 'node:path';
const DIR = path.dirname(process.argv[1]);
const TAB = Number(process.argv[2]);
const OUT = process.argv[3];
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||25000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
async function ev(expr,ms){ const r = await raw('evaluate',{tabId:TAB,maxChars:60000,expression:expr},ms||45000); return r && r.text!==undefined ? String(r.text) : JSON.stringify(r); }
const sleep = ms => new Promise(r=>setTimeout(r,ms));
const out = {};
await raw('goto',{tabId:TAB,url:'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c'},25000);
await sleep(9000);
out.tile = await ev(fs.readFileSync(path.join(DIR,'expr-tileinfo.js'),'utf8'), 30000);
let T = {}; try { T = JSON.parse(out.tile); } catch(e) {}
if (T.found && T.rect) { await raw('hover',{tabId:TAB,x:T.rect.x+Math.round(T.rect.w/2),y:T.rect.y+Math.round(T.rect.h/2)},15000); await sleep(1200); }
out.tileHover = await ev(fs.readFileSync(path.join(DIR,'expr-tileinfo.js'),'utf8'), 30000);
let H = {}; try { H = JSON.parse(out.tileHover); } catch(e) {}
const menuBtn = (H.btns||[]).find(b => /more|option|menu/i.test((b.aria||'')+' '+(b.text||'')));
out.menuBtn = menuBtn || null;
if (menuBtn) {
  await ev('(() => { const want=' + JSON.stringify('Menorca Cove') + '; for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) { const b = t.querySelector(".footer-left"); if (b && (b.getAttribute("aria-label")||"").trim()===want) { const btns = Array.from(t.querySelectorAll("button,[role=button]")).filter(e => /more|option|menu/i.test((e.getAttribute("aria-label")||"")+" "+(e.innerText||""))); if (btns[0]) { btns[0].click(); return "clicked"; } } } return "no btn"; })()', 25000);
  await sleep(2000);
  out.menu = await ev(fs.readFileSync(path.join(DIR,'expr-menudump.js'),'utf8'), 30000);
}
fs.writeFileSync(OUT, JSON.stringify(out, null, 1));
console.log('tileBtns', JSON.stringify((H.btns||[]).map(b=>b.aria||b.text)));
console.log('menu', out.menu ? out.menu.slice(0,900) : 'none');
relay.close();