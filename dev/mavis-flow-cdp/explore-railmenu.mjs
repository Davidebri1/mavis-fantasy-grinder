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
const loc = await ev('(() => { for (const e of document.querySelectorAll("div.nested-list-row")) { if ((e.innerText||"").trim() === "Tier 3 - Good (8.5 - 8.9)") { const r = e.getBoundingClientRect(); return JSON.stringify({x:Math.round(r.x+r.width/2), y:Math.round(r.y+r.height/2)}); } } return "none"; })()', 25000);
out.loc = loc;
const L = JSON.parse(String(loc));
if (L && L.x) {
  out.rightclick = await raw('click',{tabId:TAB,x:L.x,y:L.y,button:'right'},20000);
  await sleep(2000);
  out.menu = await ev(fs.readFileSync(path.join(DIR,'expr-menudump2.js'),'utf8'), 30000);
}
fs.writeFileSync(OUT, JSON.stringify(out,null,1));
console.log('loc', loc);
console.log('menu', out.menu ? out.menu.slice(0,1200) : 'none');
relay.close();