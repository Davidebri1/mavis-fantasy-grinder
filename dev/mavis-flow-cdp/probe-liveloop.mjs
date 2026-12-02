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
out.models = await ev('(() => { const b=Array.from(document.querySelectorAll("button")).find(x=>(x.getAttribute("aria-label")||"")==="Select model family"); if (!b) return {none:true}; b.click(); return {clicked:true}; })()', 25000);
await sleep(2500);
out.modelOpts = await ev('(() => Array.from(document.querySelectorAll("[role=menuitem], .mat-mdc-menu-item")).map(e=>(e.innerText||"").replace(/\\s+/g," ").trim()).filter(t=>t&&t.length<70))()', 25000);
await raw('press_key',{tabId:TAB,keys:'Escape'},15000);
await sleep(1800);
out.open = await ev('(() => { const want="milford_2K_1440x2560_Live_Loop"; for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) { const b=t.querySelector(".footer-left"); if (b && (b.getAttribute("aria-label")||"").trim()===want) { const img=t.querySelector("img"); (img||b).click(); return "clicked"; } } return "gone"; })()', 30000);
await sleep(10000);
out.info = await ev('(() => { const v=document.querySelector("video"); const title=Array.from(document.querySelectorAll("input")).find(e=>(e.getAttribute("aria-label")||"")==="Editable text"); const body=document.body.innerText.replace(/\\s+/g," "); return { title: title?title.value:null, url:location.href, hasVideo: !!v, dur: v?v.duration:null, w:v?v.videoWidth:null, h:v?v.videoHeight:null, tail: body.slice(-420) }; })()', 30000);
fs.writeFileSync(OUT, JSON.stringify(out,null,1));
console.log('models', JSON.stringify(out.modelOpts));
console.log('info', JSON.stringify(out.info).slice(0,700));
relay.close();