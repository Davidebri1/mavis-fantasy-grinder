
import { connectRelay } from './relayclient.mjs';
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||20000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
for (const tab of [1023356988, 1023356985, 1023356945]) {
  const r = await raw('evaluate',{tabId:tab,maxChars:3000,expression:'(() => ({t:document.title, tiles:document.querySelectorAll("flow-video-tile, flow-image-tile").length}))()'},20000);
  console.log('TAB', tab, JSON.stringify(r).slice(0,220));
}
relay.close();
