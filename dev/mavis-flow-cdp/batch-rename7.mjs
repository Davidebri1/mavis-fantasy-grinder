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
const items = JSON.parse(fs.readFileSync(process.argv[3], 'utf8'));
const OUTP = process.argv[4];
const ROOT = 'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c';
const results = [];
for (const it of items) {
  let step = 'start';
  try {
    await txt('goto', { tabId: TAB, url: ROOT }, 25000);
    await new Promise(function(r){setTimeout(r,8000);});
    step = 'scroll';
    const f = await txt('evaluate', { tabId: TAB, maxChars: 1500, expression: ex('expr-scrollonly.js').replace('__WANT__', it.tile) }, 60000);
    let F = {}; try { F = JSON.parse(String(f).trim()); } catch(e) {}
    if (!F.hit) { results.push({ source: it.source, name: it.name, ok:false, err:'tile not in DOM: ' + (F.reason||''), step:step }); console.log('MISS', it.source); fs.writeFileSync(OUTP, JSON.stringify(results,null,1)); continue; }
    step = 'clicked';
    const clk = await txt('evaluate', { tabId: TAB, maxChars: 600, expression: ex('expr-domclick.js').replace('__WANT__', it.tile) }, 20000);
    console.log('  click:', String(clk).slice(0,60));
    let url = '';
    for (let i = 0; i < 20; i++) {
      await new Promise(function(r){setTimeout(r,1500);});
      url = String(await txt('evaluate', { tabId: TAB, maxChars: 300, expression: 'location.href' }, 15000));
      if (url.indexOf('/edit/') >= 0) break;
    }
    if (url.indexOf('/edit/') < 0) { results.push({ source: it.source, name: it.name, ok:false, err:'editor did not open', step:step }); console.log('NOEDITOR', it.source); fs.writeFileSync(OUTP, JSON.stringify(results,null,1)); continue; }
    step = 'editor';
    const t = await txt('evaluate', { tabId: TAB, maxChars: 900, expression: ex('expr-rename.js') }, 20000);
    let T = {}; try { T = JSON.parse(String(t).trim()); } catch(e) {}
    if (!T.found) { results.push({ source: it.source, name: it.name, ok:false, err:'no title field', step:step }); console.log('NOFIELD', it.source); fs.writeFileSync(OUTP, JSON.stringify(results,null,1)); continue; }
    if (T.before !== it.source && T.before !== it.tile) { results.push({ source: it.source, name: it.name, ok:false, err:'editor shows different asset: ' + T.before + ' (wanted ' + it.tile + ')', step:step }); console.log('WRONGASSET', it.source, '->', T.before); fs.writeFileSync(OUTP, JSON.stringify(results,null,1)); continue; }
    await txt('click', { tabId: TAB, x: T.x, y: T.y });
    await new Promise(function(r){setTimeout(r,350);});
    await txt('press_key', { tabId: TAB, keys: 'Control+a' });
    await new Promise(function(r){setTimeout(r,200);});
    await txt('type', { tabId: TAB, x: T.x, y: T.y, text: it.name });
    await new Promise(function(r){setTimeout(r,500);});
    await txt('press_key', { tabId: TAB, keys: 'Enter' });
    await new Promise(function(r){setTimeout(r,1000);});
    step = 'typed';
    const done = await txt('locate', { tabId: TAB, query: 'Done editing scene', limit: 4 });
    const dm = done.match(/\[(e\d+)\]/);
    if (dm) { await txt('click', { tabId: TAB, ref: dm[1], force: true }); await new Promise(function(r){setTimeout(r,1800);}); }
    step = 'committed';
    const back = await txt('evaluate', { tabId: TAB, maxChars: 700, expression: ex('expr-readname.js') }, 20000);
    let B = {}; try { B = JSON.parse(String(back).trim()); } catch(e) {}
    results.push({ source: it.source, name: it.name, ok: B.value === it.name, readback: B.value, step:step });
    console.log((B.value === it.name ? 'SET  ' : 'UNCLEAR ') + it.source + ' -> ' + B.value);
    fs.writeFileSync(OUTP, JSON.stringify(results,null,1));
  } catch (e) {
    results.push({ source: it.source, name: it.name, ok:false, err: String(e).slice(0,140), step:step });
    console.log('ERR', it.source, String(e).slice(0,100));
    fs.writeFileSync(OUTP, JSON.stringify(results,null,1));
  }
}
fs.writeFileSync(OUTP, JSON.stringify(results,null,1));
console.log('DONE', results.length);
relay.close();