
import { connectRelay } from './relayclient.mjs';
import fs from 'node:fs';
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||20000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
async function ev(expr,ms){ const r=await raw('evaluate',{tabId:1023356945,maxChars:20000,expression:expr},ms||120000); return r&&r.text!==undefined?String(r.text):JSON.stringify(r); }
const sleep = ms => new Promise(r=>setTimeout(r,ms));
await raw('goto',{tabId:1023356945,url:'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c'},30000);
await sleep(12000);
const out = String(await ev(`(() => {
  const H = (s) => { let h = 2166136261; for (let i=0;i<s.length;i++){ h ^= s.charCodeAt(i); h = (h * 16777619) >>> 0; } return h.toString(16); };
  const WANT = ["ferrari-f40-night-drive-moewalls-com","GettyImages-1216668776","cosmic-nebula-space-background (1) - Copy - Copy.jpg","saint-michaels-mount-moewalls-com"];
  const seen = {};
  const scrollers = [];
  for (const el of document.querySelectorAll("div,main,section")) { if (el.scrollHeight > el.clientHeight+120 && el.clientHeight>200) scrollers.push(el); }
  const sc = scrollers.sort((a,b)=>b.clientHeight-a.clientHeight)[0] || null;
  const collect = () => {
    for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) {
      const b = t.querySelector(".footer-left");
      const n = b ? (b.getAttribute("aria-label")||"").trim() : "";
      if (WANT.indexOf(n) < 0) continue;
      const img = t.querySelector("img");
      const src = img ? (img.getAttribute("src")||"") : "";
      const mid = img ? (img.getAttribute("data-media-id")||"") : "";
      const clean = src.split("?")[0].replace(/=s[0-9]+(-rw)?$/,"");
      const seg = clean.split("/").pop() || clean || "empty";
      const key = n+"|"+H("src:"+seg);
      if (!seen[key]) seen[key] = {label:n, segHash:H("src:"+seg), midHash: mid ? H("mid:"+mid) : null, mid: mid, tail: src.slice(-22)};
    }
  };
  return (async () => {
    collect();
    const dl = Date.now()+40000; let st=0;
    while (Date.now()<dl) {
      const b0 = Object.keys(seen).length;
      if (sc) { const s=Math.max(250,Math.floor(sc.clientHeight*0.7)); sc.scrollTop=Math.min(sc.scrollTop+s, sc.scrollHeight); if (sc.scrollTop+sc.clientHeight>=sc.scrollHeight-30) sc.scrollTop=0; }
      await new Promise(function(r){setTimeout(r,170);});
      collect();
      if (Object.keys(seen).length===b0) st++; else st=0;
      if (st>6) break;
    }
    return Object.values(seen);
  })();
})()`, 120000));
console.log('DIAG', out.slice(0,4000));
relay.close();
