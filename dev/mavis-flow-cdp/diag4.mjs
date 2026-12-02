
import { connectRelay } from './relayclient.mjs';
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||20000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
async function ev(expr,ms){ const r=await raw('evaluate',{tabId:1023356986,maxChars:20000,expression:expr},ms||60000); return r&&r.text!==undefined?String(r.text):JSON.stringify(r); }
const sleep = ms => new Promise(r=>setTimeout(r,ms));
const out = String(await ev("(() => { const t = document.querySelector('flow-video-tile'); if (!t) return 'no tile'; const attrs = Array.from(t.attributes).map(a=>a.name+'='+String(a.value).slice(0,70)); const img = t.querySelector('img'); return {tileAttrs: attrs, imgAttrs: img ? Array.from(img.attributes).map(a=>a.name+'='+String(a.value).slice(0,60)) : null, html: t.outerHTML.slice(0,600)}; })()", 60000));
console.log('VIDTILE', out.slice(0,2500));
relay.close();
