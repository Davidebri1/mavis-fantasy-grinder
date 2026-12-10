import { connectRelay } from './relayclient.mjs';
import fs from 'node:fs';
const relay = connectRelay();
await relay.ready;
function wt(p, ms) {
  return Promise.race([
    p.then(function(r){ return { ok: true, r: r }; }).catch(function(e){ return { ok: false, e: String(e.message).slice(0,140) }; }),
    new Promise(function(res){ setTimeout(function(){ res({ ok: false, e: 'LOCAL_TIMEOUT' }); }, ms); })
  ]);
}
async function txt(tool, args, ms) {
  ms = ms || 25000;
  const res = await wt(relay.call(tool, args), ms);
  if (!res.ok) return 'ERR ' + res.e;
  return res.r && res.r.text !== undefined ? res.r.text : JSON.stringify(res.r);
}
const TAB = Number(process.argv[2]);
const out = await txt('screenshot', { tabId: TAB }, 30000);
fs.writeFileSync(process.argv[3], String(out));
console.log('SHOT len', String(out).length);
console.log(String(out).slice(0, 200));
relay.close();