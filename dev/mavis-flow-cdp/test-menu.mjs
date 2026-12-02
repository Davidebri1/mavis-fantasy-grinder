
import { connectRelay } from './relayclient.mjs';
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||20000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
async function ev(expr,ms){ const r=await raw('evaluate',{tabId:1023356988,maxChars:20000,expression:expr},ms||90000); return r&&r.text!==undefined?String(r.text):JSON.stringify(r); }
const sleep = ms => new Promise(r=>setTimeout(r,ms));
// find an image tile by scrolling, then open its menu
const loc = String(await ev(`(() => {
  const scrollers = [];
  for (const el of document.querySelectorAll("div,main,section")) { if (el.scrollHeight > el.clientHeight+120 && el.clientHeight>200) scrollers.push(el); }
  const sc = scrollers.sort((a,b)=>b.clientHeight-a.clientHeight)[0] || null;
  for (const t of document.querySelectorAll("flow-image-tile")) {
    const r = t.getBoundingClientRect();
    if (r.top > 80 && r.bottom < (window.innerHeight||900)-40) {
      const b = t.querySelector(".footer-left");
      return {label: b?b.getAttribute("aria-label"):null, x: Math.round(r.x+r.width/2), y: Math.round(r.y+r.height/2)};
    }
  }
  return {none:true};
})()`, 40000));
console.log('LOC', loc.slice(0,300));
let o = {};
try { o = JSON.parse(loc); } catch(e) {}
if (o.x) {
  await raw('hover',{tabId:1023356988,x:o.x,y:o.y},20000);
  await sleep(900);
  const r1 = String(await ev(`(() => {
    const t = document.elementFromPoint(0,0);
    const tiles = document.querySelectorAll("flow-image-tile");
    let clicked = 0, btns = 0;
    for (const x of tiles) {
      const r = x.getBoundingClientRect();
      if (r.top > 80 && r.bottom < (window.innerHeight||900)-40) {
        const b = x.querySelector("button[aria-label='More options']");
        if (b) { btns++; b.click(); clicked++; break; }
      }
    }
    return {clicked, btns};
  })()`, 40000));
  console.log('CLICK', r1.slice(0,300));
  await sleep(2000);
  const r2 = String(await ev(`(() => {
    const items = Array.from(document.querySelectorAll("[role=menuitem], .mat-mdc-menu-item"));
    const overlays = document.querySelectorAll(".mat-mdc-menu-panel, [role=menu]").length;
    return {n: items.length, overlays, texts: items.map(e=>(e.innerText||"").split("\n").slice(-1)[0])};
  })()`, 40000));
  console.log('MENU', r2.slice(0,600));
}
relay.close();
