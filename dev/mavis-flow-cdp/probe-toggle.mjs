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
out.toggle = await ev(fs.readFileSync(path.join(DIR,'expr-agenttoggle2.js'),'utf8'), 25000);
await sleep(5000);
out.toggleAfter = await ev('(() => { const b = Array.from(document.querySelectorAll("button")).find(x => (x.getAttribute("aria-label")||"") === "Flow Agent"); const goal = Array.from(document.querySelectorAll("[aria-label*=goal], [aria-label*=Describe]")).map(e=>e.getAttribute("aria-label")); return { checked: b ? b.getAttribute("aria-checked") : null, goalFields: goal }; })()', 25000);
out.open = await ev('(() => { const want="Sunbeams Through the Pines"; for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) { const b=t.querySelector(".footer-left"); if (b && (b.getAttribute("aria-label")||"").trim()===want) { const img=t.querySelector("img"); (img||b).click(); return "clicked"; } } return "gone"; })()', 30000);
await sleep(8000);
out.box = await ev('(() => { const el = document.querySelector("div[role=textbox][aria-label*=Describe]"); if (!el) return { none:true }; const r = el.getBoundingClientRect(); return { editable: el.isContentEditable, attr: el.getAttribute("contenteditable"), x: Math.round(r.x+40), y: Math.round(r.y+r.height/2) }; })()', 25000);
fs.writeFileSync(OUT, JSON.stringify(out,null,1));
console.log('toggle', out.toggle);
console.log('toggleAfter', out.toggleAfter);
console.log('box', out.box);
relay.close();