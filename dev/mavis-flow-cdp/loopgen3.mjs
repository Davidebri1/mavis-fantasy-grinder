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
const step = (n,d) => { const e = { t:new Date().toISOString().slice(11,19), step:n, data:d }; log.push(e); console.log('[' + e.t + '] ' + n + ' ' + JSON.stringify(d).slice(0,300)); fs.writeFileSync(OUT, JSON.stringify(log,null,1)); };
await raw('goto',{tabId:TAB,url:'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c'},25000);
await sleep(9000);
const openExpr = '(() => { const want=' + JSON.stringify(LABEL) + '; for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) { const b=t.querySelector(".footer-left"); if (b && (b.getAttribute("aria-label")||"").trim()===want) { const img=t.querySelector("img"); (img||b).click(); return "clicked:"+want; } } return "gone"; })()';
step('open', await ev(openExpr, 30000));
await sleep(8000);
let S = {};
S = JSON.parse(String(await ev("(() => { const el = document.querySelector('div[role=textbox][aria-label*=Describe]'); const title = Array.from(document.querySelectorAll('input')).find(e=>(e.getAttribute('aria-label')||'')==='Editable text'); const body = document.body.innerText.replace(/\\s+/g,' '); const trim = Array.from(document.querySelectorAll('button')).filter(b=>/Trim automatically/i.test(b.innerText||'')).length; const gen = Array.from(document.querySelectorAll('button')).filter(b=>(b.getAttribute('aria-label')||'')==='Start generation').map(b=>b.disabled); return { title: title?title.value:null, editable: el?el.isContentEditable:null, dur:(body.match(/Total duration: ([0-9:]+)/)||[])[1], trimBtn: trim, genDisabled: gen, url: location.href }; })()", 30000)));
step('state', S);
if (S.title !== LABEL) { step('abort','wrong asset ' + S.title); relay.close(); process.exit(3); }
if (!S.editable && S.trimBtn > 0) {
  const tr = await ev('(() => { const b = Array.from(document.querySelectorAll("button")).find(x => /Trim automatically/i.test(x.innerText||"")); if (!b) return {none:true}; const r=b.getBoundingClientRect(); b.click(); return {clicked:true,x:Math.round(r.x+r.width/2),y:Math.round(r.y+r.height/2)}; })()', 25000);
  step('trim', tr);
  await sleep(11000);
  S = JSON.parse(String(await ev("(() => { const el = document.querySelector('div[role=textbox][aria-label*=Describe]'); const title = Array.from(document.querySelectorAll('input')).find(e=>(e.getAttribute('aria-label')||'')==='Editable text'); const body = document.body.innerText.replace(/\\s+/g,' '); const trim = Array.from(document.querySelectorAll('button')).filter(b=>/Trim automatically/i.test(b.innerText||'')).length; const gen = Array.from(document.querySelectorAll('button')).filter(b=>(b.getAttribute('aria-label')||'')==='Start generation').map(b=>b.disabled); return { title: title?title.value:null, editable: el?el.isContentEditable:null, dur:(body.match(/Total duration: ([0-9:]+)/)||[])[1], trimBtn: trim, genDisabled: gen, url: location.href }; })()", 30000)));
  step('state2', S);
}
if (!S.editable) { step('abort','prompt box still read-only'); relay.close(); process.exit(4); }
const boxExpr = '(() => { const el = document.querySelector("div[role=textbox][aria-label*=Describe]"); const r = el.getBoundingClientRect(); return { x: Math.round(r.x+40), y: Math.round(r.y+r.height/2) }; })()';
const BX = JSON.parse(String(await ev(boxExpr, 25000)));
await raw('click',{tabId:TAB,x:BX.x,y:BX.y},15000);
await sleep(900);
await raw('type',{tabId:TAB,x:BX.x,y:BX.y,text:PROMPT},180000);
await sleep(2500);
let LN = JSON.parse(String(await ev("(() => { const el = document.querySelector('div[role=textbox][aria-label*=Describe]'); const t = el ? (el.textContent||'') : ''; const gen = Array.from(document.querySelectorAll('button')).filter(b=>(b.getAttribute('aria-label')||'')==='Start generation').map(b=>{const r=b.getBoundingClientRect(); return {dis:b.disabled,x:Math.round(r.x+r.width/2),y:Math.round(r.y+r.height/2)};}); return { len:t.length, head:t.slice(0,120), gen:gen }; })()", 25000)));
step('landed', LN);
if (!LN.len || LN.len < 60) {
  const inj = '(() => { const el = document.querySelector("div[role=textbox][aria-label*=Describe]"); if (!el) return {none:true}; el.focus(); const sel=window.getSelection(); const rg=document.createRange(); rg.selectNodeContents(el); sel.removeAllRanges(); sel.addRange(rg); const ok=document.execCommand("insertText", false, ' + JSON.stringify(PROMPT) + '); return { ok:ok, len:(el.textContent||"").length }; })()';
  step('injectFallback', await ev(inj, 25000));
  await sleep(1500);
  LN = JSON.parse(String(await ev("(() => { const el = document.querySelector('div[role=textbox][aria-label*=Describe]'); const t = el ? (el.textContent||'') : ''; const gen = Array.from(document.querySelectorAll('button')).filter(b=>(b.getAttribute('aria-label')||'')==='Start generation').map(b=>{const r=b.getBoundingClientRect(); return {dis:b.disabled,x:Math.round(r.x+r.width/2),y:Math.round(r.y+r.height/2)};}); return { len:t.length, head:t.slice(0,120), gen:gen }; })()", 25000)));
  step('landed2', LN);
}
const gb = (LN.gen||[]).filter(g=>!g.dis)[0] || (LN.gen||[])[0];
if (!gb) { step('abort','no start generation'); relay.close(); process.exit(10); }
await raw('click',{tabId:TAB,x:gb.x,y:gb.y},20000);
step('generation-started', gb);
const iters = Math.max(1, Math.ceil((MAXMIN*60000)/20000));
for (let i = 0; i < iters; i++) {
  await sleep(20000);
  const st = await ev('(() => { const strip = Array.from(document.querySelectorAll("button.thumbnail-button")).map(b=>(b.getAttribute("aria-label")||"").trim()); const body = document.body.innerText.replace(/\\s+/g," "); const gen = Array.from(document.querySelectorAll("button")).filter(b=>(b.getAttribute("aria-label")||"")==="Start generation").map(b=>b.disabled); const busy = document.querySelectorAll("[aria-busy=true], .mat-mdc-progress-bar, mat-progress-bar, [class*=loading]").length; const clips = document.querySelectorAll("[class*=clip], flow-clip").length; return { thumbs: strip.length, last: strip.slice(-6), genDisabled: gen, busy: busy, tail: body.slice(-380) }; })()', 30000);
  step('poll' + i, String(st).slice(0,540));
}
step('done','finished polling');
fs.writeFileSync(OUT, JSON.stringify(log,null,1));
relay.close();