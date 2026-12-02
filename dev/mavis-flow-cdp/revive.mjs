
import { connectRelay } from "./relayclient.mjs";
const relay = connectRelay();
await relay.ready;
const withTimeout = (p, ms, tag) => Promise.race([
  p.then(r => ({ ok: true, r })).catch(e => ({ ok: false, e: String(e.message).slice(0,140) })),
  new Promise(res => setTimeout(() => res({ ok: false, e: "LOCAL_TIMEOUT " + tag }), ms))
]);
const txt = async (tool, args, ms = 25000) => {
  const res = await withTimeout(relay.call(tool, args), ms, tool);
  if (!res.ok) return "ERR " + res.e;
  return res.r?.text ?? JSON.stringify(res.r);
};
const URL = "https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c";
console.log("GOTO: " + String(await txt("goto", { tabId: 1023356831, url: URL }, 25000)).slice(0,300));
await new Promise(r => setTimeout(r, 9000));
const r = await txt("evaluate", { tabId: 1023356831, maxChars: 3000, expression: "({url: location.href, title: document.title, tiles: document.querySelectorAll('flow-video-tile, flow-image-tile').length, hasAgent: !!document.querySelector('[aria-label=\"Describe your goal\"]')})" }, 25000);
console.log("STATE: " + String(r).slice(0,1500));
const snap = await txt("snapshot", { tabId: 1023356831, filter: "interactive", maxChars: 5000 }, 25000);
console.log("SNAP: " + String(snap).slice(0, 2500));
relay.close();
