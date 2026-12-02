import { connectRelay } from './relayclient.mjs';
import fs from 'node:fs';
import path from 'node:path';
const DIR = path.dirname(process.argv[1]);
const TAB = Number(process.argv[2]);
const WANT = process.argv[3];
const OUT = process.argv[4];
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||25000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
async function ev(expr,ms){ const r = await raw('evaluate',{tabId:TAB,maxChars:30000,expression:expr},ms||45000); return r && r.text!==undefined ? String(r.text) : JSON.stringify(r); }
const sleep = ms => new Promise(r=>setTimeout(r,ms));
const out = {};
const FIND = '(() => { const want=' + JSON.stringify(WANT) + '; for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) { const b = t.querySelector(".footer-left"); const n = b ? (b.getAttribute("aria-label")||"").trim() : ""; if (n === want) { const img = t.querySelector("img"); (img||b).click(); return "clicked:"+n; } } return "gone"; })()';
out.find = await ev(FIND, 30000);
await sleep(6000);
const DUMP = fs.readFileSync(path.join(DIR, 'expr-editordump.js'), 'utf8');
out.dump = await ev(DUMP, 30000);
const shot = await raw('screenshot', { tabId: TAB, format: 'png' });
out.shotType = typeof shot;
out.shotKeys = shot && typeof shot === 'object' ? Object.keys(shot) : null;
out.shotMeta = JSON.stringify(shot && typeof shot === 'object' ? Object.fromEntries(Object.entries(shot).map(function(e){ return [e[0], typeof e[1] === 'string' ? (e[1].length > 300 ? e[1].length + ':' + e[1].slice(0,120) : e[1]) : typeof e[1]]; })) : shot);
fs.writeFileSync(OUT, JSON.stringify(out, null, 1));
let D = {}; try { D = JSON.parse(out.dump); } catch(e) {}
console.log('nodes', (D.nodes||[]).length, 'overlays', (D.overlays||[]).length, 'url', D.url);
console.log('shotMeta', out.shotMeta);
relay.close();