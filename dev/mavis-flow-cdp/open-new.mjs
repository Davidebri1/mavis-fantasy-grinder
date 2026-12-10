
import { connectRelay } from './relayclient.mjs';
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||20000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
const open = await raw('tab_open',{url:'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c'},30000);
console.log('OPEN', JSON.stringify(open).slice(0,600));
await new Promise(r=>setTimeout(r,15000));
const st = await raw('group_status',{},20000);
console.log('STATUS', JSON.stringify(st).slice(0,900));
relay.close();
