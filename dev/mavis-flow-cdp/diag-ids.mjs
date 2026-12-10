
import { connectRelay } from './relayclient.mjs';
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||20000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
async function ev(expr,ms){ const r=await raw('evaluate',{tabId:1023356986,maxChars:20000,expression:expr},ms||60000); return r&&r.text!==undefined?String(r.text):JSON.stringify(r); }
const sleep = ms => new Promise(r=>setTimeout(r,ms));
await raw('goto',{tabId:1023356986,url:'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c'},30000);
await sleep(12000);
const out = String(await ev(`(() => {
  const H = (s) => { let h = 2166136261; for (let i=0;i<s.length;i++){ h ^= s.charCodeAt(i); h = (h * 16777619) >>> 0; } return h.toString(16); };
  const res = [];
  for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) {
    const b = t.querySelector(".footer-left");
    const n = b ? (b.getAttribute("aria-label")||"").trim() : "";
    if (!n) continue;
    if (n.indexOf("Getty") < 0 && n.indexOf("cosmic-nebula") < 0 && n.indexOf("ferrari") < 0) continue;
    const img = t.querySelector("img");
    const src = img ? (img.getAttribute("src")||"") : "";
    const mid = img ? (img.getAttribute("data-media-id")||"") : "";
    const clean = src.split("?")[0].replace(/=s[0-9]+(-rw)?$/,"");
    const seg = clean.split("/").pop() || clean || "empty";
    res.push({label:n, mid:mid, midHash: H("mid:"+mid), seg:seg, segHash: H("src:"+seg), srcTail: src.slice(-26)});
  }
  return res;
})()`, 40000));
console.log('DIAG', out.slice(0,3000));
relay.close();
