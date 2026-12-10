
import { connectRelay } from "./relayclient.mjs";
const relay = connectRelay();
await relay.ready;
const txt = async (tool, args) => { const r = await relay.call(tool, args); return r.text ?? ""; };
const targets = process.argv.slice(2);
for (const t of targets) {
  const loc = await txt("locate", { tabId: 1023356822, query: t, limit: 6 });
  const m = loc.match(/\[(e\d+)\]/);
  console.log("=== LOCATE " + t + " -> " + (m ? m[1] : "NONE") + " ===");
  console.log(loc.slice(0, 600));
  if (!m) continue;
  await txt("click", { tabId: 1023356822, ref: m[1], force: true });
  await new Promise(r => setTimeout(r, 2500));
  const dump = await txt("evaluate", { tabId: 1023356822, maxChars: 40000, expression: `(() => {
    const scrollers = [];
    for (const el of document.querySelectorAll("div,main,section")) {
      if (el.scrollHeight > el.clientHeight + 150 && el.clientHeight > 200) scrollers.push(el);
    }
    return { count: document.querySelectorAll("flow-video-tile, flow-image-tile").length, scrollers: scrollers.length };
  })()` });
  console.log("AFTER CLICK " + t + ": " + dump);
}
relay.close();
