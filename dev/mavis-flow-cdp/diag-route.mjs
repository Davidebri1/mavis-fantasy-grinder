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
const info = await txt('evaluate', { tabId: TAB, maxChars: 4000, expression: ex('expr-route.js') }, 20000);
console.log('INFO:', info);
let I = {}; try { I = JSON.parse(String(info).trim()); } catch(e) {}
const url = async () => String(await txt('evaluate', { tabId: TAB, maxChars: 300, expression: 'location.href' }, 15000));
const waitEdit = async (max) => { for (let i=0;i<max;i++){ await new Promise(function(r){setTimeout(r,1500);}); const u = await url(); if (u.indexOf('/edit/')>=0) return u; } return null; };
if (I.found) {
  // variant A: click the thumbnail image by coordinate
  await txt('click', { tabId: TAB, x: I.imgX, y: I.imgY });
  let u = await waitEdit(12);
  console.log('VARIANT A (img coord):', u ? 'EDIT OPEN ' + u : 'no edit, url=' + await url());
  if (!u) {
    // variant B: click each tile button by coordinate until the editor opens
    for (const b of (I.tileButtons||[])) {
      await txt('click', { tabId: TAB, x: b.x, y: b.y });
      const u2 = await waitEdit(6);
      if (u2) { console.log('VARIANT B worked via button: ' + b.a + ' -> ' + u2); u = u2; break; }
    }
  }
  if (!u) {
    const snap = await txt('snapshot', { tabId: TAB, filter: 'interactive', maxChars: 6000 }, 20000);
    console.log('SNAP:', String(snap).slice(0, 2200));
  }
}
relay.close();