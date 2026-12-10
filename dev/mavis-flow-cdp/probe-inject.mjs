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
async function ev(expr,ms){ const r=await raw('evaluate',{tabId:TAB,maxChars:60000,expression:expr},ms||45000); return r&&r.text!==undefined?String(r.text):JSON.stringify(r); }
const sleep = ms => new Promise(r=>setTimeout(r,ms));
const out = {};
out.inject = await ev(fs.readFileSync(path.join(DIR,'expr-inject.js'),'utf8'), 30000);
await sleep(1500);
out.after = await ev('(() => { const el = document.querySelector("div[role=textbox][aria-label*=Describe]"); const btn = Array.from(document.querySelectorAll("button")).filter(b=>(b.getAttribute("aria-label")||"")==="Start generation").map(b=>b.disabled); return { len:(el?(el.textContent||""):"").length, head:(el?(el.textContent||"").slice(0,40):""), genDisabled: btn, active: document.activeElement ? document.activeElement.tagName+"."+String(document.activeElement.className||"").slice(0,30) : null }; })()', 25000);
fs.writeFileSync(OUT, JSON.stringify(out,null,1));
console.log('INJECT', out.inject);
console.log('AFTER', out.after);
relay.close();