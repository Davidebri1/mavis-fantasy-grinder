
import { connectRelay } from './relayclient.mjs';
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||20000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
async function ev(expr,ms){ const r=await raw('evaluate',{tabId:1023356985,maxChars:20000,expression:expr},ms||60000); return r&&r.text!==undefined?String(r.text):JSON.stringify(r); }
const sleep = ms => new Promise(r=>setTimeout(r,ms));
await raw('goto',{tabId:1023356985,url:'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c'},30000);
await sleep(10000);
// open the overflow menu on the first tile we can see
console.log('OPEN', String(await ev(`(() => {
  const tiles = document.querySelectorAll("flow-video-tile, flow-image-tile");
  for (const t of tiles) {
    const btn = t.querySelector("button[aria-label='More options']");
    if (btn) { btn.click(); return "clicked"; }
  }
  return "no-tiles";
})()`, 30000)).slice(0,200));
await sleep(1500);
const out = String(await ev(`(() => {
  const items = Array.from(document.querySelectorAll("[role=menuitem], .mat-mdc-menu-item"));
  return items.map(e => {
    const t = e.innerText || "";
    const codes = Array.from(t).map(c => c.charCodeAt(0)).join(",");
    return {text: t, codes: codes};
  });
})()`, 30000));
console.log('ITEMS', out.slice(0, 3000));
relay.close();
