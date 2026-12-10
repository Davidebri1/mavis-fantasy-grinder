import { connectRelay } from './relayclient.mjs';
import fs from 'node:fs';
const TAB = Number(process.argv[2]);
const OUT = process.argv[3];
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
const res = await wt(relay.call('screenshot', { tabId: TAB, format: 'png' }), 40000);
if (!res.ok) { console.log('ERR', res.e); process.exit(1); }
const r = res.r;
console.log('keys', Object.keys(r));
const img = r.image;
console.log('img type', typeof img, img && !Array.isArray(img) ? Object.keys(img) : Array.isArray(img) ? 'array len '+img.length : '');
let b64 = null;
if (typeof img === 'string') b64 = img;
else if (img && typeof img === 'object') {
  if (Array.isArray(img.data)) b64 = img.data.join('');
  else if (typeof img.data === 'string') b64 = img.data;
  else if (typeof img.base64 === 'string') b64 = img.base64;
  else if (typeof img.content === 'string') b64 = img.content;
}
if (!b64) { fs.writeFileSync(OUT + '.meta.json', JSON.stringify({ keys:Object.keys(r), img: typeof img==='object' ? Object.fromEntries(Object.entries(img||{}).map(([k,v])=>[k, typeof v==='string'? v.length : typeof v])) : typeof img }, null, 1)); console.log('NO BASE64'); process.exit(2); }
const clean = b64.replace(/^data:image\/png;base64,/, '');
fs.writeFileSync(OUT, Buffer.from(clean, 'base64'));
console.log('WROTE', OUT, fs.statSync(OUT).size);
relay.close();