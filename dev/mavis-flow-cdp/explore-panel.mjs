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
async function ev(expr,ms){ const r = await raw('evaluate',{tabId:TAB,maxChars:90000,expression:expr},ms||45000); return r && r.text!==undefined ? String(r.text) : JSON.stringify(r); }
const sleep = ms => new Promise(r=>setTimeout(r,ms));
const out = {};
out.clickInfo = await ev(fs.readFileSync(path.join(DIR,'expr-clickinfo.js'),'utf8'), 25000);
await sleep(2500);
out.info = await ev(fs.readFileSync(path.join(DIR,'expr-infopanel.js'),'utf8'), 30000);
await txt_escape();
function txt_escape(){ return raw('press_key',{tabId:TAB,keys:'Escape'},15000).then(()=>sleep(1200)); }
out.clickMore = await ev(fs.readFileSync(path.join(DIR,'expr-clickmore.js'),'utf8'), 25000);
await sleep(2500);
out.more = await ev(fs.readFileSync(path.join(DIR,'expr-infopanel.js'),'utf8'), 30000);
fs.writeFileSync(OUT, JSON.stringify(out, null, 1));
console.log('clickInfo',out.clickInfo,'clickMore',out.clickMore);
relay.close();