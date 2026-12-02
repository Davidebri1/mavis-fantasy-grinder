
import { connectRelay } from './relayclient.mjs';
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||20000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
for (const t of [1023356982, 1023356983, 1023356984, 1023356985, 1023356986, 1023356987, 1023356988]) {
  const r = await raw('tab_close',{tabId:t},15000);
  console.log('close', t, JSON.stringify(r).slice(0,90));
}
const g = await raw('group_done',{keep:true},20000);
console.log('GROUP', String(g.text||JSON.stringify(g)).slice(0,400));
relay.close();
