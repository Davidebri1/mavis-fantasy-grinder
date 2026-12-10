
import { connectRelay } from "./relayclient.mjs";
const relay = connectRelay();
await relay.ready;
const txt = async (tool, args) => { const r = await relay.call(tool, args); return r.text ?? ""; };
for (const [label, ref] of [["Images","e15"],["Videos","e16"]]) {
  await txt("click", { tabId: 1023356822, ref, force: true });
  await new Promise(r => setTimeout(r, 2500));
  const dump = await txt("evaluate", { tabId: 1023356822, maxChars: 55000, expression: `(() => {
    const scrollers = [];
    for (const el of document.querySelectorAll("div,main,section")) {
      if (el.scrollHeight > el.clientHeight + 150 && el.clientHeight > 200) scrollers.push(el);
    }
    for (const s of scrollers) { s.scrollTop = s.scrollHeight; }
    return new Promise(res => setTimeout(() => {
      const tiles = Array.from(document.querySelectorAll("flow-video-tile, flow-image-tile")).map(t => {
        const isV = t.tagName.toLowerCase() === "flow-video-tile";
        const btn = t.querySelector(".footer-left");
        const name = btn ? (btn.getAttribute("aria-label") || btn.innerText || "").replace(/\\s+/g," ").trim() : "";
        const th = t.querySelector("img.thumbnail"); const vi = t.querySelector("video");
        const src = th ? (th.currentSrc||th.src||"") : (vi ? (vi.currentSrc||vi.src||"") : "");
        const dur = t.querySelector(".duration, [class*='duration']");
        return { k: isV ? "v" : "i", n: name.slice(0,120), d: dur ? (dur.innerText||"").trim().slice(0,12) : "", s: src };
      });
      res({ label: ${JSON.stringify(label)}, n: tiles.length, tiles });
    }, 1200));
  })()` });
  console.log("===VIEW " + label + "===");
  console.log(dump);
}
relay.close();
