
import { connectRelay } from './relayclient.mjs';
const relay = connectRelay();
await relay.ready;
function wt(p,ms){ return Promise.race([p.then(r=>({ok:true,r})).catch(e=>({ok:false,e:String(e.message).slice(0,200)})), new Promise(res=>setTimeout(()=>res({ok:false,e:'LOCAL_TIMEOUT'}),ms))]); }
async function raw(tool,args,ms){ ms=ms||20000; const res=await wt(relay.call(tool,args),ms); if(!res.ok) return {__err:res.e}; return res.r; }
const tabs = await raw('group_status',{},15000);
console.log('STATUS', JSON.stringify(tabs).slice(0,1200));
const r = await raw('evaluate',{tabId:1023356945,maxChars:8000,expression:'(() => ({title:document.title, url:location.href, tiles:document.querySelectorAll("flow-video-tile, flow-image-tile").length, body:document.body?document.body.innerText.slice(0,300):""}))()'},30000);
console.log('EVAL', JSON.stringify(r).slice(0,2000));
relay.close();
