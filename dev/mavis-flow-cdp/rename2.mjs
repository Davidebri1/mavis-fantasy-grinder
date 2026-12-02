import { connectRelay } from './relayclient.mjs';
import fs from 'node:fs';

const TAB = Number(process.argv[2]);
const targets = JSON.parse(fs.readFileSync(process.argv[3], 'utf8'));
const OUTP = process.argv[4];
const ROOT = 'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c';

const relay = connectRelay();
await relay.ready;
function wt(p, ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function txt(tool,args,ms){ ms=ms||25000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return 'ERR '+res.e; const t=res.r&&res.r.text!==undefined?res.r.text:JSON.stringify(res.r); return String(t); }
async function evj(expr,ms){ const t=await txt('evaluate',{tabId:TAB,maxChars:20000,expression:expr},ms||45000); try{ return JSON.parse(t.trim()); }catch(e){ return {parseError:t.slice(0,300)}; } }
const sleep = ms => new Promise(r=>setTimeout(r,ms));
const norm = s => String(s||'').toLowerCase().replace(/\.[a-z0-9]{1,5}$/,'').replace(/[\s_\-]+/g,'');
const esc = s => JSON.stringify(s);

const FIND_TILE = (want) => '(() => { const want=' + esc(want) + '; const scrollers=[]; for (const el of document.querySelectorAll("div,main,section")) { if (el.scrollHeight > el.clientHeight + 120 && el.clientHeight > 200) scrollers.push(el); } const sc = scrollers.sort((a,b)=>b.clientHeight-a.clientHeight)[0] || null; const find = () => { for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) { const b = t.querySelector(".footer-left"); const n = b ? (b.getAttribute("aria-label")||"").trim() : ""; if (n === want) return t; } return null; }; return (async () => { let hit = find(); if (!hit && sc) { const max = sc.scrollHeight - sc.clientHeight; let pos = 0; while (pos <= max) { sc.scrollTop = Math.min(pos + Math.floor(sc.clientHeight*0.8), max); await new Promise(function(r){setTimeout(r,450);}); hit = find(); if (hit) break; if (sc.scrollTop >= max) break; pos = sc.scrollTop; } } if (!hit) return { hit:false }; const img = hit.querySelector("img"); const r = (img||hit).getBoundingClientRect(); return { hit:true, x:Math.round(r.x+r.width/2), y:Math.round(r.y+r.height/2), tag:hit.tagName.toLowerCase(), src:(img&&img.getAttribute("src"))||"" }; })(); })()';

const CLICK_TILE = (want) => '(() => { const want=' + esc(want) + '; const scrollers=[]; for (const el of document.querySelectorAll("div,main,section")) { if (el.scrollHeight > el.clientHeight + 120 && el.clientHeight > 200) scrollers.push(el); } const sc = scrollers.sort((a,b)=>b.clientHeight-a.clientHeight)[0] || null; const find = () => { for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) { const b = t.querySelector(".footer-left"); const n = b ? (b.getAttribute("aria-label")||"").trim() : ""; if (n === want) return t; } return null; }; return (async () => { let hit = find(); if (!hit && sc) { const max = sc.scrollHeight - sc.clientHeight; let pos = 0; while (pos <= max) { sc.scrollTop = Math.min(pos + Math.floor(sc.clientHeight*0.8), max); await new Promise(function(r){setTimeout(r,450);}); hit = find(); if (hit) break; if (sc.scrollTop >= max) break; pos = sc.scrollTop; } } if (!hit) return { clicked:false, reason:"tile not in DOM" }; const img = hit.querySelector("img"); const target = img || hit.querySelector(".footer-left") || hit; target.click(); return { clicked:true, hadImg: !!img }; })(); })()';

const TITLE = '(() => { const el = Array.from(document.querySelectorAll("input")).find(e => (e.getAttribute("aria-label")||"") === "Editable text"); if (!el) return { found:false }; const r = el.getBoundingClientRect(); return { found:true, value: el.value, x:Math.round(r.x+r.width/2), y:Math.round(r.y+r.height/2), readOnly: el.readOnly, disabled: el.disabled }; })()';

const results = [];
console.log('START ' + targets.length + ' targets');

for (const t of targets) {
  const rec = { tile: t.tile, name: t.name, ok:false, step:'start' };
  try {
    await txt('press_key', { tabId: TAB, keys: 'Escape' });
    await sleep(600);
    rec.step = 'find';
    const f = await evj(FIND_TILE(t.tile), 60000);
    if (!f.hit) { rec.err = 'tile not found in grid'; results.push(rec); console.log('MISS  ' + t.tile); fs.writeFileSync(OUTP, JSON.stringify(results,null,1)); continue; }
    rec.kind = f.tag; rec.tileSrc = (f.src||'').slice(-60);
    rec.step = 'click';
    const c = await evj(CLICK_TILE(t.tile), 60000);
    if (!c.clicked) { rec.err = 'dom click failed'; results.push(rec); console.log('NOCLK ' + t.tile); fs.writeFileSync(OUTP, JSON.stringify(results,null,1)); continue; }
    rec.step = 'identify';
    let title = { found:false };
    for (let i=0;i<18;i++) {
      await sleep(800);
      title = await evj(TITLE, 20000);
      if (title.found && norm(title.value) === norm(t.tile)) break;
    }
    rec.editorTitle = title.value;
    if (!title.found) { rec.err = 'editor did not open'; results.push(rec); console.log('NOEDT ' + t.tile); fs.writeFileSync(OUTP, JSON.stringify(results,null,1)); continue; }
    if (norm(title.value) !== norm(t.tile)) { rec.err = 'editor shows a different asset: ' + title.value; results.push(rec); console.log('WRONG ' + t.tile + ' -> ' + title.value); fs.writeFileSync(OUTP, JSON.stringify(results,null,1)); continue; }
    rec.step = 'type';
    await txt('click', { tabId: TAB, x: title.x, y: title.y });
    await sleep(400);
    await txt('press_key', { tabId: TAB, keys: 'Control+a' });
    await sleep(250);
    await txt('type', { tabId: TAB, x: title.x, y: title.y, text: t.name });
    await sleep(600);
    rec.step = 'commit';
    await txt('press_key', { tabId: TAB, keys: 'Enter' });
    await sleep(1200);
    let after = { found:false };
    for (let i=0;i<10;i++) {
      after = await evj(TITLE, 20000);
      if (after.found && after.value === t.name) break;
      await sleep(500);
    }
    rec.readback = after.value;
    const done = await txt('locate', { tabId: TAB, query: 'Done editing scene', limit: 4 });
    const dm = String(done).match(/\[(e\d+)\]/);
    if (dm) { await txt('click', { tabId: TAB, ref: dm[1], force: true }); await sleep(1800); rec.step = 'done-clicked'; }
    else rec.step = 'no-done-button';
    rec.ok = (after.value === t.name);
    results.push(rec);
    console.log((rec.ok ? 'SET   ' : 'UNCLEAR ') + t.tile + ' -> ' + after.value);
  } catch (e) {
    rec.err = String(e).slice(0,200);
    results.push(rec);
    console.log('ERR   ' + t.tile + ' ' + rec.err);
  }
  fs.writeFileSync(OUTP, JSON.stringify(results,null,1));
}
fs.writeFileSync(OUTP, JSON.stringify(results,null,1));
console.log('DONE ' + results.length);
relay.close();
