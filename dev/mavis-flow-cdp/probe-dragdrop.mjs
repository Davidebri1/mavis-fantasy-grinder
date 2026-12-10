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
await raw('goto',{tabId:TAB,url:'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c'},25000);
await sleep(9000);
out.drag = await ev(fs.readFileSync(path.join(DIR,'expr-dragdrop.js'),'utf8'), 30000);
await sleep(5000);
out.check = await ev('(() => { const row=Array.from(document.querySelectorAll("div.nested-list-row")).find(e=>(e.innerText||"").trim()==="Tier 2 - Great (9.0 - 9.4)"); if(!row) return {row:false}; row.click(); return {clicked:true}; })()', 25000);
await sleep(8000);
out.coll = await ev('(() => { const tiles=Array.from(document.querySelectorAll("flow-video-tile, flow-image-tile")).map(t=>{const b=t.querySelector(".footer-left"); return b?(b.getAttribute("aria-label")||"").trim():"";}); return { n: tiles.length, names: tiles.slice(0,30), url: location.href }; })()', 30000);
fs.writeFileSync(OUT, JSON.stringify(out,null,1));
console.log('DRAG', out.drag);
console.log('COLL', out.coll.slice(0,600));
relay.close();