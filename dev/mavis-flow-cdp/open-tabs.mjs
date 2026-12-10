import { connectRelay } from './relayclient.mjs';
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||25000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
const out = [];
for (let i=0;i<3;i++){
  const r = await raw('tab_open', { url: 'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c' }, 40000);
  out.push(r);
  console.log('TAB', i, JSON.stringify(r).slice(0,200));
  await new Promise(res=>setTimeout(res,3000));
}
const g = await raw('group_status', {}, 25000);
console.log('GROUPS', JSON.stringify(g).slice(0,600));
relay.close();