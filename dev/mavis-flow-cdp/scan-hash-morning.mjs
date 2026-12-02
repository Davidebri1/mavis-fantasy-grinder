import { connectRelay } from './relayclient.mjs';
import fs from 'node:fs';
const TAB = Number(process.argv[2]);
const OUT = process.argv[3];
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||25000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
async function ev(expr,ms){ const r=await raw('evaluate',{tabId:TAB,maxChars:60000,expression:expr},ms||45000); return r&&r.text!==undefined?String(r.text):JSON.stringify(r); }
const out = {};
out.scan = await ev('(() => { const rows=[]; const scrollers=[]; for (const el of document.querySelectorAll("div,main,section")) { if (el.scrollHeight>el.clientHeight+120 && el.clientHeight>200) scrollers.push(el); } const sc=scrollers.sort((a,b)=>b.clientHeight-a.clientHeight)[0]||null; const collect=()=>{ for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) { const b=t.querySelector(".footer-left"); const n=b?(b.getAttribute("aria-label")||"").trim():""; const img=t.querySelector("img"); const src=img?(img.getAttribute("src")||""):""; const key=n+"|"+src.slice(-24); if(!rows.some(r=>r.key===key)) rows.push({key:key,label:n,src:src}); } }; return (async () => { collect(); const dl=Date.now()+25000; let st=0; while(Date.now()<dl){ const b=rows.length; if(sc){ const s=Math.max(250,Math.floor(sc.clientHeight*0.7)); sc.scrollTop=Math.min(sc.scrollTop+s,sc.scrollHeight); if(sc.scrollTop+sc.clientHeight>=sc.scrollHeight-30) sc.scrollTop=0; } await new Promise(function(r){setTimeout(r,170);}); collect(); if(rows.length===b) st++; else st=0; if(st>8) break; } return {n:rows.length, rows:rows}; })(); })()', 120000);
const S = JSON.parse(String(out.scan));
const mm = (S.rows||[]).filter(r => r.label === 'Morning Mist, Pine Valley');
out.mm = mm.map(r => r.src);
out.mmHashes = [];
for (const src of mm) {
  const h = await ev('(() => { const u=' + JSON.stringify(src) + '; return fetch(u,{credentials:"include"}).then(r=>r.arrayBuffer()).then(b=>{ const u8=new Uint8Array(b); let h=2166136261>>>0; for(let i=0;i<u8.length;i++){ h^=u8[i]; h=Math.imul(h,16777619)>>>0; } return {bytes:b.byteLength, hash:h.toString(16)}; }).catch(e=>({err:String(e).slice(0,100)})); })()', 90000);
  out.mmHashes.push(h);
}
out.all = (S.rows||[]).map(r => ({label:r.label, src:r.src}));
fs.writeFileSync(OUT, JSON.stringify(out,null,1));
console.log('mm hashes', JSON.stringify(out.mmHashes));
relay.close();