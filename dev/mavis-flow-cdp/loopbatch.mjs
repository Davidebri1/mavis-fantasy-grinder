import { connectRelay } from './relayclient.mjs';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
const TAB = Number(process.argv[2]);
const LABELS = JSON.parse(fs.readFileSync(process.argv[3],'utf8'));
const PROMPT = fs.readFileSync(process.argv[4],'utf8');
const OUTDIR = process.argv[5];
const LOG = process.argv[6];
const MAXMIN = Number(process.argv[7]||10);
const DOWNLOADS = path.join(os.homedir(), 'Downloads');
fs.mkdirSync(OUTDIR, { recursive: true });
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||25000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
async function ev(expr,ms){ const r=await raw('evaluate',{tabId:TAB,maxChars:60000,expression:expr},ms||45000); return r&&r.text!==undefined?String(r.text):JSON.stringify(r); }
const sleep = ms => new Promise(r=>setTimeout(r,ms));
const log = [];
const step = (n,d) => { const e={t:new Date().toISOString().slice(11,19), step:n, data:d}; log.push(e); console.log('['+e.t+'] '+n+' '+JSON.stringify(d).slice(0,240)); fs.writeFileSync(LOG, JSON.stringify(log,null,1)); };
function newestDownload(before) {
  let files=[]; try { files=fs.readdirSync(DOWNLOADS).filter(f=>/\.(mp4|mov|webm)$/i.test(f)); } catch(e) {}
  const fresh=files.filter(f=>!before.includes(f));
  return fresh.length ? fresh.sort((a,b)=>fs.statSync(path.join(DOWNLOADS,b)).mtimeMs-fs.statSync(path.join(DOWNLOADS,a)).mtimeMs)[0] : null;
}
function downloadList() { try { return fs.readdirSync(DOWNLOADS).filter(f=>/\.(mp4|mov|webm)$/i.test(f)); } catch(e) { return []; } }
const OPEN = '(() => { const want=LABELX; for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) { const b=t.querySelector(".footer-left"); if (b && (b.getAttribute("aria-label")||"").trim()===want) { const img=t.querySelector("img"); (img||b).click(); return "clicked"; } } return "gone"; })()';
const STATE = '(() => { const el=document.querySelector("div[role=textbox][aria-label*=Describe]"); const title=Array.from(document.querySelectorAll("input")).find(e=>(e.getAttribute("aria-label")||"")==="Editable text"); const body=document.body.innerText.replace(/\\s+/g," "); const trim=Array.from(document.querySelectorAll("button")).filter(b=>/Trim automatically/i.test(b.innerText||"")).length; const gen=Array.from(document.querySelectorAll("button")).filter(b=>(b.getAttribute("aria-label")||"")==="Start generation").map(b=>({dis:b.disabled,x:Math.round(b.getBoundingClientRect().x+b.getBoundingClientRect().width/2),y:Math.round(b.getBoundingClientRect().y+b.getBoundingClientRect().height/2)})); const outCards=document.querySelectorAll("button[aria-label=\'Flag output\']").length; const busy=document.querySelectorAll("[aria-busy=true], .mat-mdc-progress-bar, mat-progress-bar").length; return { title:title?title.value:null, editable: el?el.isContentEditable:null, trim:trim, gen:gen, outCards:outCards, busy:busy }; })()';
const TYPED = '(() => { const el=document.querySelector("div[role=textbox][aria-label*=Describe]"); const t=el?(el.textContent||""):""; const gen=Array.from(document.querySelectorAll("button")).filter(b=>(b.getAttribute("aria-label")||"")==="Start generation").map(b=>({dis:b.disabled,x:Math.round(b.getBoundingClientRect().x+b.getBoundingClientRect().width/2),y:Math.round(b.getBoundingClientRect().y+b.getBoundingClientRect().height/2)})); return { len:t.length, gen:gen }; })()';
const CLICKCARDDL = '(() => { const flag=Array.from(document.querySelectorAll("button")).find(e=>(e.getAttribute("aria-label")||"")==="Flag output"); if (!flag) return {none:true}; let card=flag.parentElement; for (let i=0;i<7&&card;i++){ const dl=Array.from(card.querySelectorAll("button")).find(e=>(e.getAttribute("aria-label")||"")==="Download"); if (dl){ dl.click(); return {clicked:true}; } card=card.parentElement; } return {noDl:true}; })()';
const CLICK720 = '(() => { for (const e of document.querySelectorAll("button, [role=menuitem], li, div")) { const t=(e.innerText||"").replace(/\\s+/g," ").trim(); if (/^720p/.test(t) && /Original size/i.test(t)) { const r=e.getBoundingClientRect(); if (r.width>10) { e.click(); return {clicked:true,text:t}; } } } return {none:true, items:Array.from(document.querySelectorAll("[role=menuitem]")).map(e=>(e.innerText||"").replace(/\\s+/g," ").trim()).slice(0,10)}; })()';
await raw('goto',{tabId:TAB,url:'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c'},25000);
await sleep(9000);
for (const label of LABELS) {
  const rec = { label: label, file: null, ok:false };
  const before = downloadList();
  try {
    await raw('goto',{tabId:TAB,url:'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c'},25000);
    await sleep(8000);
    const op = await ev(OPEN.replace('LABELX', JSON.stringify(label)), 30000);
    step('open:'+label, op);
    await sleep(8000);
    let S = JSON.parse(String(await ev(STATE, 30000)));
    step('state:'+label, S);
    if (S.title !== label) { rec.err='wrong asset '+S.title; throw new Error(rec.err); }
    if (!S.editable && S.trim > 0) {
      const tr = await ev('(() => { const b=Array.from(document.querySelectorAll("button")).find(x=>/Trim automatically/i.test(x.innerText||"")); if(!b) return {none:true}; b.click(); return {clicked:true}; })()', 25000);
      step('trim:'+label, tr);
      await sleep(12000);
      S = JSON.parse(String(await ev(STATE, 30000)));
      step('state2:'+label, S);
    }
    if (!S.editable) { rec.err='prompt not editable'; throw new Error(rec.err); }
    const bx = JSON.parse(String(await ev('(() => { const el=document.querySelector("div[role=textbox][aria-label*=Describe]"); const r=el.getBoundingClientRect(); return {x:Math.round(r.x+40),y:Math.round(r.y+r.height/2)}; })()', 25000)));
    await raw('click',{tabId:TAB,x:bx.x,y:bx.y},15000);
    await sleep(800);
    await raw('type',{tabId:TAB,x:bx.x,y:bx.y,text:PROMPT},180000);
    await sleep(2500);
    let LN = JSON.parse(String(await ev(TYPED, 25000)));
    step('typed:'+label, LN);
    if (!LN.len || LN.len < 60) { rec.err='prompt did not land'; throw new Error(rec.err); }
    const gb = (LN.gen||[]).filter(g=>!g.dis)[0] || (LN.gen||[])[0];
    if (!gb) { rec.err='no start generation'; throw new Error(rec.err); }
    await raw('click',{tabId:TAB,x:gb.x,y:gb.y},20000);
    step('started:'+label, gb);
    const dl0 = Date.now();
    let done = false;
    const iters = Math.max(2, Math.ceil((MAXMIN*60000)/15000));
    for (let i=0;i<iters;i++){
      await sleep(15000);
      const st = JSON.parse(String(await ev(STATE, 30000)));
      step('poll:'+label+':'+i, {busy:st.busy,outCards:st.outCards,gen:st.gen});
      if (st.outCards > 0 && st.busy === 0) { done = true; break; }
    }
    if (!done) { rec.err='generation timed out'; throw new Error(rec.err); }
    await sleep(4000);
    const cd = JSON.parse(String(await ev(CLICKCARDDL, 30000)));
    step('dlmenu:'+label, cd);
    await sleep(3000);
    const c7 = JSON.parse(String(await ev(CLICK720, 30000)));
    step('dl720:'+label, c7);
    await sleep(12000);
    const f = newestDownload(before);
    if (f) { const dest = path.join(OUTDIR, label.replace(/[^A-Za-z0-9]+/g,'-') + '.mp4'); fs.copyFileSync(path.join(DOWNLOADS,f), dest); rec.file = dest; rec.srcName = f; rec.ok = true; }
    else { rec.err='download not found'; }
  } catch (e) { rec.err = String(e.message||e).slice(0,160); }
  log.push({ t:new Date().toISOString().slice(11,19), step:'result', data:rec });
  console.log('RESULT', JSON.stringify(rec));
  fs.writeFileSync(LOG, JSON.stringify(log,null,1));
}
fs.writeFileSync(LOG, JSON.stringify(log,null,1));
console.log('BATCH DONE', LABELS.length);
relay.close();