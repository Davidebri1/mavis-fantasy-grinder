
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
// go to Uploads view, click the first image tile, inspect the detail panel
await txt("click", { tabId: TAB, ref: "e20", force: true });
await new Promise(r => setTimeout(r, 2500));
const probe = await txt("evaluate", { tabId: TAB, maxChars: 20000, expression: `(() => {
  const out = {};
  const tiles = Array.from(document.querySelectorAll("flow-image-tile"));
  out.imageTiles = tiles.length;
  const t = tiles[0];
  if (t) {
    const btn = t.querySelector(".footer-left");
    out.firstImage = btn ? (btn.getAttribute("aria-label")||"").trim() : null;
    const imgs = Array.from(t.querySelectorAll("img")).map(i => ({ src: (i.currentSrc||i.src||"").slice(0,120), w: i.naturalWidth, h: i.naturalHeight }));
    out.tileImgs = imgs;
    const data = {};
    for (const el of [t, t.parentElement, btn].filter(Boolean)) {
      for (const a of el.attributes||[]) if (a.name.startsWith("data-")||a.name==="id") data[a.name] = String(a.value).slice(0,140);
    }
    out.tileData = data;
    // open it
    (btn || t).click();
  }
  return out;
})()` });
console.log("PRE:", probe);
await new Promise(r => setTimeout(r, 4000));
const detail = await txt("evaluate", { tabId: TAB, maxChars: 25000, expression: `(() => {
  const out = {};
  const buttons = Array.from(document.querySelectorAll("button,a[href],[role='button']")).map(b => {
    const lab = (b.getAttribute("aria-label")||b.getAttribute("title")||(b.textContent||"")).replace(/\\s+/g," ").trim();
    const href = b.getAttribute("href")||"";
    const dl = b.getAttribute("download")||"";
    const r = b.getBoundingClientRect();
    return { lab: lab.slice(0,60), href: href.slice(0,140), dl, vis: r.width>2 && r.height>2 };
  }).filter(b => b.vis);
  out.buttons = buttons.filter(b => /download|save|export|original|full|\.mp4|\.png|\.jpg/i.test(b.lab + " " + b.href + " " + b.dl)).slice(0, 30);
  out.allButtonLabels = buttons.map(b=>b.lab).filter(Boolean).slice(0, 70);
  const imgs = Array.from(document.querySelectorAll("img")).filter(i => (i.currentSrc||i.src||"").includes("/asb/")).map(i => ({ src:(i.currentSrc||i.src||"").slice(0,130), w:i.naturalWidth, h:i.naturalHeight, cls:(i.className||"").toString().slice(0,50) }));
  out.asbImgs = imgs.slice(0, 20);
  const vids = Array.from(document.querySelectorAll("video")).map(v => ({ src:(v.currentSrc||v.src||"").slice(0,130), w:v.videoWidth, h:v.videoHeight }));
  out.videos = vids.slice(0, 10);
  const links = Array.from(document.querySelectorAll("a[href]")).map(a=>a.href).filter(h=>/asb|download|\/dl\//i.test(h)).slice(0,20);
  out.links = links;
  out.bodyHasDownload = /download/i.test(document.body.innerText||"");
  return out;
})()` });
console.log("DETAIL:", detail);
relay.close();
