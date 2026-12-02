
import { connectRelay } from "./relayclient.mjs";
const relay = connectRelay();
await relay.ready;
const withTimeout = (p, ms, tag) => Promise.race([
  p.then(r => ({ ok: true, r })).catch(e => ({ ok: false, e: String(e.message).slice(0,120) })),
  new Promise(res => setTimeout(() => res({ ok: false, e: "LOCAL_TIMEOUT " + tag }), ms))
]);
const txt = async (tool, args, ms = 20000) => {
  const res = await withTimeout(relay.call(tool, args), ms, tool);
  if (!res.ok) return "ERR " + res.e;
  return res.r?.text ?? JSON.stringify(res.r);
};
console.log("VERSION: " + (await txt("version", {}, 10000)).slice(0,300));
console.log("GROUP: " + (await txt("group_status", {}, 15000)).slice(0,900));
for (const tid of [1023356822, 1023356831]) {
  const r = await txt("evaluate", { tabId: tid, maxChars: 800, expression: "({url: location.href, tiles: document.querySelectorAll('flow-video-tile, flow-image-tile').length})" }, 18000);
  console.log("TAB " + tid + ": " + String(r).slice(0,400));
}
relay.close();
