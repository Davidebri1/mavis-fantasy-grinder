(() => {
  const HASH = (s) => { let h = 2166136261; for (let i=0;i<s.length;i++){ h ^= s.charCodeAt(i); h = (h * 16777619) >>> 0; } return h.toString(16); };
  const rows = [];
  const scrollers = [];
  for (const el of document.querySelectorAll("div,main,section")) {
    if (el.scrollHeight > el.clientHeight + 120 && el.clientHeight > 200) scrollers.push(el);
  }
  const sc = scrollers.sort((a,b)=>b.clientHeight-a.clientHeight)[0] || null;
  const stableId = (t) => {
    const img = t.querySelector("img");
    const mid = img ? (img.getAttribute("data-media-id")||"") : "";
    if (mid) return "mid:" + mid;
    const src = img ? (img.getAttribute("src")||"") : "";
    const clean = src.split("?")[0].replace(/=s[0-9]+(-rw)?$/,"");
    const seg = clean.split("/").pop() || clean || "empty";
    return "src:" + seg;
  };
  const collect = () => {
    for (const t of document.querySelectorAll("flow-video-tile, flow-image-tile")) {
      const b = t.querySelector(".footer-left");
      const n = b ? (b.getAttribute("aria-label")||"").trim() : "";
      const h = HASH(stableId(t));
      const key = n + "|" + h;
      if (!rows.some(r=>r.k===key)) rows.push({k:key, l:n, h:h});
    }
  };
  return (async () => {
    collect();
    const dl = Date.now() + 90000; let st = 0;
    while (Date.now() < dl) {
      const b = rows.length;
      if (sc) {
        const s = Math.max(250, Math.floor(sc.clientHeight*0.7));
        sc.scrollTop = Math.min(sc.scrollTop + s, sc.scrollHeight);
        if (sc.scrollTop + sc.clientHeight >= sc.scrollHeight - 30) sc.scrollTop = 0;
      }
      await new Promise(function(r){ setTimeout(r,170); });
      collect();
      if (rows.length === b) st++; else st = 0;
      if (st > 14) break;
    }
    const counts = {};
    const out = rows.map(r => { counts[r.l] = (counts[r.l]||0)+1; return {l:r.l, h:r.h, o:counts[r.l]}; });
    return {n: out.length, lab: Object.keys(counts).length, rows: out};
  })();
})()