
import { connectRelay } from './relayclient.mjs';
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||20000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
async function ev(expr,ms){ const r=await raw('evaluate',{tabId:1023356985,maxChars:20000,expression:expr},ms||60000); return r&&r.text!==undefined?String(r.text):JSON.stringify(r); }
const sleep = ms => new Promise(r=>setTimeout(r,ms));
await raw('press_key',{tabId:1023356985,key:'Escape'},15000);
await sleep(600);
await ev(`(() => { const t = document.querySelector("flow-video-tile, flow-image-tile"); const b = t && t.querySelector("button[aria-label='More options']"); if (b) b.click(); return "x"; })()`, 30000);
await sleep(1600);
const res = String(await ev(`(() => {
  const stem = "movetotra";
  const items = Array.from(document.querySelectorAll("[role=menuitem], .mat-mdc-menu-item"));
  const norm = (e) => (e.innerText||"").replace(/\s+/g,"").toLowerCase();
  const hits = items.filter(e => norm(e).indexOf(stem) >= 0);
  return {n: items.length, hits: hits.length, norms: items.map(e=>norm(e))};
})()`, 30000));
console.log('TEST', res.slice(0,1500));
relay.close();
