
import { connectRelay } from "./relayclient.mjs";
const relay = connectRelay();
await relay.ready;
const withTimeout = (p, ms, tag) => Promise.race([
  p.then(r => ({ ok: true, r })).catch(e => ({ ok: false, e: String(e.message).slice(0,140) })),
  new Promise(res => setTimeout(() => res({ ok: false, e: "LOCAL_TIMEOUT " + tag }), ms))
]);
const txt = async (tool, args, ms = 30000) => {
  const res = await withTimeout(relay.call(tool, args), ms, tool);
  if (!res.ok) return "ERR " + res.e;
  return res.r?.text ?? JSON.stringify(res.r);
};
const TAB = 1023356831;

// 1) ensure Uploads view + click a real image tile (ursa-major constellation jpg if reachable)
const pre = await txt("evaluate", { tabId: TAB, maxChars: 6000, expression: `(() => {
  const tiles = Array.from(document.querySelectorAll("flow-image-tile"));
  const info = tiles.map(t => {
    const b = t.querySelector(".footer-left");
    return { n: b ? (b.getAttribute("aria-label")||"").trim() : "", x: Math.round(t.getBoundingClientRect().x+40), y: Math.round(t.getBoundingClientRect().y+40) };
  });
  return { count: tiles.length, info: info.slice(0,12) };
})()` });
console.log("TILES:", pre);

// 2) enumerate every button in the open detail panel + every asb media element (string matching only)
const detail = await txt("evaluate", { tabId: TAB, maxChars: 25000, expression: `(() => {
  const out = {};
  const btns = Array.from(document.querySelectorAll("button,[role='button'],a")).map((b,i) => {
    const lab = (b.getAttribute("aria-label")||b.getAttribute("title")||(b.textContent||"")).replace(/\\s+/g," ").trim();
    const r = b.getBoundingClientRect();
    return { i, lab: lab.slice(0,50), tag: b.tagName.toLowerCase(), href: (b.getAttribute("href")||"").slice(0,100), vis: r.width>2&&r.height>2, x: Math.round(r.x+r.width/2), y: Math.round(r.y+r.height/2) };
  });
  out.buttons = btns.filter(b => b.vis && b.lab).slice(-60);
  const media = Array.from(document.querySelectorAll("img")).filter(i => ((i.currentSrc||i.src||"").indexOf("/asb/")) >= 0)
    .map(i => ({ src:(i.currentSrc||i.src||""), w:i.naturalWidth, h:i.naturalHeight }));
  out.asbImgs = media.map(m => ({ src:m.src.slice(0,120), w:m.w, h:m.h }));
  out.asbFullUrls = media.map(m => m.src);
  const vids = Array.from(document.querySelectorAll("video")).map(v => ({ src:(v.currentSrc||v.src||""), w:v.videoWidth, h:v.videoHeight }));
  out.asbVideos = vids.map(v => ({ src:v.src.slice(0,120), w:v.w, h:v.h }));
  return out;
})()` });
console.log("DETAIL:", detail);
relay.close();
