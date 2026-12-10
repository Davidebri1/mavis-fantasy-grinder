
import { connectRelay } from './relayclient.mjs';
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||20000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
async function ev(expr,ms){ const r=await raw('evaluate',{tabId:1023356988,maxChars:20000,expression:expr},ms||90000); return r&&r.text!==undefined?String(r.text):JSON.stringify(r); }
const sleep = ms => new Promise(r=>setTimeout(r,ms));
const r2 = String(await ev("(() => { const items = Array.from(document.querySelectorAll('[role=menuitem], .mat-mdc-menu-item')); return {n: items.length, overlays: document.querySelectorAll('.mat-mdc-menu-panel').length, texts: items.map(e=>e.innerText)}; })()", 40000));
console.log('MENU', r2.slice(0,900));
relay.close();
