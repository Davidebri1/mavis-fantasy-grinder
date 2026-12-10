import { connectRelay } from './relayclient.mjs';
import fs from 'node:fs';
import path from 'node:path';
const DIR = path.dirname(process.argv[1]);
const ex = (f) => fs.readFileSync(path.join(DIR, f), 'utf8');
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([ p.then(function(r){return {ok:true,r:r};}).catch(function(e){return {ok:false,e:String(e.message).slice(0,140)};}), new Promise(function(res){setTimeout(function(){res({ok:false,e:'LOCAL_TIMEOUT'});},ms);}) ]); }
async function txt(tool,args,ms){ ms=ms||25000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return 'ERR '+res.e; return res.r&&res.r.text!==undefined?res.r.text:JSON.stringify(res.r); }
const TAB = Number(process.argv[2]);
await txt('goto', { tabId: TAB, url: 'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c' }, 25000);
await new Promise(function(r){setTimeout(r,9000);});
console.log('OPEN:', await txt('evaluate', { tabId: TAB, maxChars: 1200, expression: "(() => { for (const t of document.querySelectorAll('flow-video-tile')) { const b=t.querySelector('.footer-left'); const n=b?(b.getAttribute('aria-label')||'').trim():''; if (n === 'Alpenglow Mirror') { const img=t.querySelector('img'); (img||b).click(); return n; } } return null; })()" }, 20000));
await new Promise(function(r){setTimeout(r,5000);});
console.log('FIELDS:', await txt('evaluate', { tabId: TAB, maxChars: 9000, expression: ex('expr-editbox.js') }, 20000));
const snap = await txt('snapshot', { tabId: TAB, filter: 'interactive', maxChars: 9000 }, 25000);
console.log('SNAP:', String(snap).slice(0, 3000));
relay.close();