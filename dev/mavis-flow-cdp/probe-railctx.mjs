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
const loc = JSON.parse(String(await ev('(() => { for (const e of document.querySelectorAll("div.nested-list-row")) { if ((e.innerText||"").trim() === "Tier 3 - Good (8.5 - 8.9)") { const r=e.getBoundingClientRect(); return JSON.stringify({x:Math.round(r.x+90),y:Math.round(r.y+r.height/2),id:e.getAttribute("data-item-id")}); } } return "{}"; })()', 25000)));
out.loc = loc;
out.rc = await raw('click',{tabId:TAB,x:loc.x,y:loc.y,button:'right'},25000);
await sleep(2500);
out.menu = await ev(fs.readFileSync(path.join(DIR,'expr-menudump2.js'),'utf8'), 30000);
fs.writeFileSync(OUT, JSON.stringify(out,null,1));
console.log('LOC', JSON.stringify(loc));
console.log('MENU', out.menu.slice(0,900));
relay.close();