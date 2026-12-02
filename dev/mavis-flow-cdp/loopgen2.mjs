import { connectRelay } from './relayclient.mjs';
import fs from 'node:fs';
import path from 'node:path';
const DIR = path.dirname(process.argv[1]);
const TAB = Number(process.argv[2]);
const LABEL = process.argv[3];
const PROMPT = fs.readFileSync(process.argv[4],'utf8');
const OUT = process.argv[5];
const MAXMIN = Number(process.argv[6]||12);
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||25000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
async function ev(expr,ms){ const r=await raw('evaluate',{tabId:TAB,maxChars:60000,expression:expr},ms||45000); return r&&r.text!==undefined?String(r.text):JSON.stringify(r); }
const sleep = ms => new Promise(r=>setTimeout(r,ms));
const log = [];
const step = (n,d) => { const e = { t:new Date().toISOString().slice(11,19), step:n, data:d }; log.push(e); console.log('[' + e.t + '] ' + n + ' ' + JSON.stringify(d).slice(0,280)); fs.writeFileSync(OUT, JSON.stringify(log,null,1)); };
await raw('goto',{tabId:TAB,url:'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c'},25000);
await sleep(9000);
const openExpr = '(() => { const want=' + JSON.stringify(LABEL) + '; for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) { const b=t.querySelector(".footer-left"); if (b && (b.getAttribute("aria-label")||"").trim()===want) { const img=t.querySelector("img"); (img||b).click(); return "clicked:"+want; } } return "gone"; })()';
step('open', await ev(openExpr, 30000));
await sleep(7000);
const boxExpr = '(() => { const el = document.querySelector("div[role=textbox][aria-label*=Describe]") || document.querySelector("div.ProseMirror[role=textbox]"); if (!el) return { none:true, all: Array.from(document.querySelectorAll("[role=textbox]")).map(e=>e.getAttribute("aria-label")) }; const r = el.getBoundingClientRect(); const title = Array.from(document.querySelectorAll("input")).find(e=>(e.getAttribute("aria-label")||"")==="Editable text"); return { x:Math.round(r.x+40), y:Math.round(r.y+r.height/2), title: title?title.value:null, url: location.href }; })()';
const bx = await ev(boxExpr, 30000);
step('box', bx);
let B={}; try { B=JSON.parse(String(bx)); } catch(e) {}
if (!B.x) { step('abort','no prompt box'); relay.close(); process.exit(9); }
await raw('click',{tabId:TAB,x:B.x,y:B.y},15000);
await sleep(900);
const typeRes = await raw('type',{tabId:TAB,x:B.x,y:B.y,text:PROMPT},180000);
step('typed', String(typeRes).slice(0,120));
await sleep(2500);
const landedExpr = '(() => { const el = document.querySelector("div[role=textbox][aria-label*=Describe]"); const t = el ? (el.textContent||"") : ""; const btn = Array.from(document.querySelectorAll("button")).filter(b=>(b.getAttribute("aria-label")||"")==="Start generation").map(b=>{const r=b.getBoundingClientRect(); return { dis:b.disabled, x:Math.round(r.x+r.width/2), y:Math.round(r.y+r.height/2) };}); return { len:t.length, head:t.slice(0,110), buttons:btn }; })()';
const landed = await ev(landedExpr, 25000);
step('landed', landed);
let L2={}; try { L2=JSON.parse(String(landed)); } catch(e) {}
const btn = (L2.buttons||[]).filter(b=>!b.dis)[0] || (L2.buttons||[])[0];
if (!btn) { step('abort','no start generation button'); relay.close(); process.exit(10); }
await raw('click',{tabId:TAB,x:btn.x,y:btn.y},20000);
step('clicked-generation', btn);
const deadline = Date.now() + MAXMIN*60000;
const iters = Math.max(1, Math.ceil((MAXMIN*60000)/20000));
for (let i = 0; i < iters; i++) {
  await sleep(20000);
  const st = await ev('(() => { const strip = Array.from(document.querySelectorAll("button.thumbnail-button")).map(b=>(b.getAttribute("aria-label")||"").trim()); const body = document.body.innerText.replace(/\\s+/g," "); const gen = Array.from(document.querySelectorAll("button")).filter(b=>(b.getAttribute("aria-label")||"")==="Start generation").map(b=>b.disabled); const busy = document.querySelectorAll("[aria-busy=true], .mat-mdc-progress-bar, mat-progress-bar").length; return { url: location.href, thumbs: strip.length, loopNames: strip.filter(n=>/loop|live/i.test(n)), genDisabled: gen, busy: busy, tail: body.slice(-420) }; })()', 30000);
  step('poll' + i, String(st).slice(0,560));
  if (Date.now() > deadline) break;
}
step('done','loop finished');
fs.writeFileSync(OUT, JSON.stringify(log,null,1));
relay.close();