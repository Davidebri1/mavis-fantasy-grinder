import fs from 'node:fs';
const PORT = 9222;
const [, , mode, arg] = process.argv;
async function targets(){ const r = await fetch('http://127.0.0.1:'+PORT+'/json/list'); return await r.json(); }
function conn(target){
  const ws = new WebSocket(target.webSocketDebuggerUrl);
  let id = 0; const pending = new Map();
  ws.onmessage = (m) => { const d = JSON.parse(m.data); if (d.id && pending.has(d.id)) { pending.get(d.id)(d); pending.delete(d.id); } };
  const ready = new Promise((res, rej) => { ws.onopen = () => res(); ws.onerror = () => rej(new Error('ws')); });
  return { ws, ready, send(method, params={}) { return new Promise((res, rej) => { const i = ++id; pending.set(i, res); ws.send(JSON.stringify({ id: i, method, params })); setTimeout(()=>{ if(pending.has(i)){ pending.delete(i); rej(new Error('timeout '+method)); } }, 180000); }); } };
}
const list = await targets();
if (mode === 'list') { console.log(JSON.stringify(list.map(t=>({type:t.type,url:t.url,title:t.title})))); process.exit(0); }
const target = list.find(t => t.type === 'page' && t.url.includes(mode));
if (!target) { console.log(JSON.stringify({ error: 'no target', pages: list.filter(t=>t.type==='page').map(t=>t.url) })); process.exit(0); }
const c = conn(target);
await c.ready;
try {
  if (arg === 'cookies') {
    const r = await c.send('Network.getCookies', { urls: ['https://accounts.google.com','https://www.google.com','https://flow.google.com'] });
    const names = (r.result.cookies||[]).map(k=>k.domain+':'+k.name);
    console.log(JSON.stringify({ count: names.length, hasSession: names.filter(n=>/SID|SAPISID|__Secure-1PSID|__Secure-3PSID/i.test(n)).slice(0,20), sample: names.slice(0,40) }));
  } else if (arg.endsWith('.nav.js')) {
    const url = fs.readFileSync(arg, 'utf8').trim();
    const r = await c.send('Page.navigate', { url });
    console.log(JSON.stringify(r.result));
  } else {
    const expr = fs.readFileSync(arg, 'utf8');
    const r = await c.send('Runtime.evaluate', { expression: expr, awaitPromise: true, returnByValue: true });
    const res = r.result;
    console.log(JSON.stringify(res.exceptionDetails ? { exception: res.exceptionDetails.text, detail: res.exceptionDetails.exception?.description } : res.result.value, null, 1));
  }
} catch (e) { console.log(JSON.stringify({ error: String(e) })); }
try { c.ws.close(); } catch {}
process.exit(0);
