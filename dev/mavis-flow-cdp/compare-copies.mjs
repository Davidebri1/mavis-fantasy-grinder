import { connectRelay } from './relayclient.mjs';
import fs from 'node:fs';
import path from 'node:path';
const DIR = path.dirname(process.argv[1]);
const TAB = Number(process.argv[2]);
const LABEL = process.argv[3];
const TAILS = process.argv[4].split(',');
const OUT = process.argv[5];
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||25000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
async function ev(expr,ms){ const r=await raw('evaluate',{tabId:TAB,maxChars:60000,expression:expr},ms||45000); return r&&r.text!==undefined?String(r.text):JSON.stringify(r); }
const sleep = ms => new Promise(r=>setTimeout(r,ms));
const out = [];
const FIND = '(() => { const want=' + JSON.stringify(LABEL) + '; const tail=' + JSON.stringify(TAILS) + '; const s=[]; for (const el of document.querySelectorAll("div,main,section")) { if (el.scrollHeight > el.clientHeight+120 && el.clientHeight>200) s.push(el); } const sc = s.sort((a,b)=>b.clientHeight-a.clientHeight)[0]||null; const match = () => { for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) { const b=t.querySelector(".footer-left"); const n=b?(b.getAttribute("aria-label")||"").trim():""; if (n!==want) continue; const img=t.querySelector("img"); const src=img?(img.getAttribute("src")||""):""; if (tail.some(x => src.endsWith(x))) return { t:t, src:src }; } return null; }; return (async () => { let hit=match(); if (!hit && sc) { const max=sc.scrollHeight-sc.clientHeight; let pos=0; while (pos<=max) { sc.scrollTop=Math.min(pos+Math.floor(sc.clientHeight*0.8),max); await new Promise(function(r){setTimeout(r,450);}); hit=match(); if (hit) break; if (sc.scrollTop>=max) break; pos=sc.scrollTop; } } if (!hit) return {found:false}; const img=hit.t.querySelector("img"); const r=(img||hit.t).getBoundingClientRect(); return {found:true, src:hit.src, x:Math.round(r.x+r.width/2), y:Math.round(r.y+r.height/2)}; })(); })()';
const CLICK = '(() => { const want=' + JSON.stringify(LABEL) + '; const tail=' + JSON.stringify(TAILS) + '; for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) { const b=t.querySelector(".footer-left"); const n=b?(b.getAttribute("aria-label")||"").trim():""; if (n!==want) continue; const img=t.querySelector("img"); const src=img?(img.getAttribute("src")||""):""; if (tail.some(x => src.endsWith(x))) { (img||b).click(); return "clicked:"+src.slice(-24); } } return "gone"; })()';
const VINFO = '(() => { const v=document.querySelector("video"); const t=Array.from(document.querySelectorAll("input")).find(e=>(e.getAttribute("aria-label")||"")==="Editable text"); return { title:t?t.value:null, url:location.href, videoSrc:v?(v.currentSrc||v.src||""):"", dur:v?Math.round((v.duration||0)*100)/100:null, w:v?v.videoWidth:null, h:v?v.videoHeight:null }; })()';
const HASH = '(() => { const v=document.querySelector("video"); const u=v?(v.currentSrc||v.src):""; if (!u) return {err:"no video"}; return fetch(u,{credentials:"include"}).then(r=>r.arrayBuffer()).then(b=>{ const u8=new Uint8Array(b); let h=2166136261>>>0; const step=Math.max(1,Math.floor(u8.length/2000000)); for (let i=0;i<u8.length;i+=step){ h^=u8[i]; h=Math.imul(h,16777619)>>>0; } return { bytes:b.byteLength, hash:h.toString(16), url:u.slice(0,140) }; }).catch(e=>({err:String(e).slice(0,140)})); })()';
await raw('goto',{tabId:TAB,url:'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c'},25000);
await sleep(9000);
for (const tail of TAILS) {
  const f = JSON.parse(String(await ev(FIND, 60000)));
  if (!f.found) { out.push({ tail: tail, found:false }); fs.writeFileSync(OUT, JSON.stringify(out,null,1)); continue; }
  await ev(CLICK, 30000);
  await sleep(8000);
  const info = JSON.parse(String(await ev(VINFO, 30000)));
  const hs = JSON.parse(String(await ev(HASH, 150000)));
  out.push({ tail: tail, found:true, title:info.title, url:info.url, dur:info.dur, w:info.w, h:info.h, hash:hs });
  console.log('TAIL', tail, JSON.stringify(out[out.length-1]).slice(0,320));
  fs.writeFileSync(OUT, JSON.stringify(out,null,1));
  await ev('(() => { const b=Array.from(document.querySelectorAll("button")).find(x=>(x.getAttribute("aria-label")||"")==="Done editing scene"); if (b) b.click(); return "done"; })()', 20000);
  await sleep(4000);
}
fs.writeFileSync(OUT, JSON.stringify(out,null,1));
relay.close();