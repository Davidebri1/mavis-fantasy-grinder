
import { connectRelay } from './relayclient.mjs';
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||20000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
const TAB = 1023356945;
const health = await raw('page_health',{tabId:TAB},20000);
console.log('HEALTH', JSON.stringify(health).slice(0,700));
console.log('GOTO', JSON.stringify(await raw('goto',{tabId:TAB,url:'https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c'},30000)).slice(0,300));
await new Promise(r=>setTimeout(r,14000));
for (let i=0;i<3;i++){
  const r = await raw('evaluate',{tabId:TAB,maxChars:4000,expression:'(() => ({t:document.title, n:document.querySelectorAll("flow-video-tile, flow-image-tile").length}))()'},25000);
  console.log('EVAL'+i, JSON.stringify(r).slice(0,400));
  if (!r.__err) break;
  await new Promise(r=>setTimeout(r,6000));
}
relay.close();
