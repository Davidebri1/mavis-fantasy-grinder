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
out.click = await ev(fs.readFileSync(path.join(DIR,'expr-filterclick.js'),'utf8'), 30000);
await sleep(2500);
out.panel = await ev('(() => { const ov=document.querySelectorAll(".cdk-overlay-container"); let txt=""; let html=""; for (const o of ov) { const t=(o.innerText||"").replace(/\\s+/g," ").trim(); if (t.length>txt.length) { txt=t; html=o.innerHTML.slice(0,3000); } } const chips=Array.from(document.querySelectorAll("[aria-label*=Remove], .mdc-evolution-chip__action, mat-chip, .filter-chip")).map(e=>(e.innerText||e.getAttribute("aria-label")||"").replace(/\\s+/g," ").trim().slice(0,40)); return { txt: txt.slice(0,900), chips: chips, html: html.slice(0,1500) }; })()', 30000);
fs.writeFileSync(OUT, JSON.stringify(out,null,1));
console.log('CLICK', out.click);
console.log('PANEL', out.panel.slice(0,1200));
relay.close();