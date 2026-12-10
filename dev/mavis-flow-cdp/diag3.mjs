
import { connectRelay } from './relayclient.mjs';
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||20000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
async function ev(expr,ms,tab){ const r=await raw('evaluate',{tabId:tab,maxChars:30000,expression:expr},ms||90000); return r&&r.text!==undefined?String(r.text):JSON.stringify(r); }
const sleep = ms => new Promise(r=>setTimeout(r,ms));
const open = await raw('tab_open',{url:'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c'},30000);
const txt = String(open.text||"");
const m = txt.match(/tabId (\d+)/);
const TAB = m ? Number(m[1]) : 0;
console.log('DIAG TAB', TAB);
await sleep(13000);
const out = String(await ev(`(() => {
  const res = {imgTile:null, vidTile:null};
  for (const t of document.querySelectorAll("flow-image-tile")) {
    if (res.imgTile) continue;
    const img = t.querySelector("img");
    const b = t.querySelector(".footer-left");
    res.imgTile = {
      label: b ? b.getAttribute("aria-label") : null,
      imgAttrs: img ? Array.from(img.attributes).map(a=>a.name+"="+a.value.slice(0,90)) : null,
      imgSrc: img ? (img.getAttribute("src")||"").slice(0,160) : null,
      buttons: Array.from(t.querySelectorAll("button")).map(x=>x.getAttribute("aria-label"))
    };
  }
  for (const t of document.querySelectorAll("flow-video-tile")) {
    if (res.vidTile) continue;
    const img = t.querySelector("img");
    const b = t.querySelector(".footer-left");
    res.vidTile = {
      label: b ? b.getAttribute("aria-label") : null,
      imgAttrs: img ? Array.from(img.attributes).map(a=>a.name+"="+a.value.slice(0,90)) : null,
      imgSrc: img ? (img.getAttribute("src")||"").slice(0,160) : null,
      buttons: Array.from(t.querySelectorAll("button")).map(x=>x.getAttribute("aria-label"))
    };
  }
  return res;
})()`, 60000, TAB));
console.log('DOM', out.slice(0,3500));
relay.close();
