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
async function ev(expr,ms){ const r=await raw('evaluate',{tabId:TAB,maxChars:55000,expression:expr},ms||180000); return r&&r.text!==undefined?String(r.text):JSON.stringify(r); }
await raw('goto',{tabId:TAB,url:'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c'},30000);
await new Promise(function(r){setTimeout(r,11000);});
const txt = await ev(fs.readFileSync(path.join(DIR,'expr-gridrows2.js'),'utf8'), 180000);
let obj; try { obj = JSON.parse(txt.trim()); } catch(e) { console.log('PARSE_FAIL len=' + txt.length + ' :: ' + txt.slice(0,200)); relay.close(); process.exit(3); }
obj.scannedAt = new Date().toISOString();
fs.writeFileSync(OUT, JSON.stringify(obj));
console.log('tiles', obj.n, 'labels', obj.lab, 'bytes', fs.statSync(OUT).size);
relay.close();