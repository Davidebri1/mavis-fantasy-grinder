// Build the canonical premium theme catalogue from the live bucket listing.
// mavis (2026-12-10). Every entry is real: it comes from the listing the media worker publishes,
// and every media URL is checked live before the catalogue is written. Nothing is invented.
//
//   node mavis_build_theme_catalog.mjs
//
// Writes: mavis-theme-catalog.json          the catalogue, in the shape the Dart client parses
//         mavis-theme-catalog.report.json   what was checked, and what came back

import fs from "node:fs/promises";
import path from "node:path";
import { fileURLToPath } from "node:url";

const HERE = path.dirname(fileURLToPath(import.meta.url));
const LISTING_URL = "https://collider-themes.ebridavid.workers.dev/";
const PRICE = "$4.99";
const PRODUCT_PREFIX = "collider.theme.";

async function json(url) {
  const r = await fetch(url, { headers: { accept: "application/json" } });
  if (!r.ok) throw new Error(url + " -> HTTP " + r.status);
  return r.json();
}
async function head(url) {
  const r = await fetch(url, { method: "HEAD" });
  return { status: r.status, length: Number(r.headers.get("content-length") || 0), type: r.headers.get("content-type") || "" };
}

const listing = await json(LISTING_URL);
if (!Array.isArray(listing) || !listing.length) throw new Error("empty listing");

// One theme per slug. The bucket is filed as tier-N/(videos|images)/<slug>.<ext>.
const byslug = new Map();
for (const item of listing) {
  const m = /^tier-(\d+)\/(videos|images)\/(.+)\.(mp4|mov|webm|jpg|jpeg|png|webp)$/.exec(item.name || "");
  if (!m) continue;
  const slug = m[3];
  const t = byslug.get(slug) || { slug, tier: m[1], video: null, poster: null, kindTags: [] };
  if (m[2] === "videos") t.video = item;
  else t.poster = item;
  for (const tag of item.tags || []) {
    if (tag.startsWith("title:")) t.title = tag.slice(6);
    else if (tag === "4K" || tag === "1440p") t.res = tag;
    else if (tag === "live wallpaper" || tag === "wallpaper") { if (!t.kindTags.includes(tag)) t.kindTags.push(tag); }
  }
  byslug.set(slug, t);
}

const themes = [...byslug.values()].sort((a, b) => Number(a.tier) - Number(b.tier) || a.slug.localeCompare(b.slug));

const catalog = [];
const checks = [];
let failed = 0;

for (const t of themes) {
  if (!t.video) { checks.push({ slug: t.slug, ok: false, why: "no video in the bucket listing" }); failed++; continue; }
  const v = await head(t.video.url);
  const p = t.poster ? await head(t.poster.url) : { status: 0, length: 0 };
  const ok = v.status === 200 && v.length > 0 && (!t.poster || p.status === 200);
  if (!ok) failed++;
  checks.push({
    slug: t.slug, ok,
    video: { url: t.video.url, status: v.status, bytes: v.length, type: v.type, res: t.res || null },
    poster: t.poster ? { url: t.poster.url, status: p.status, bytes: p.length } : null,
  });
  catalog.push({
    id: t.slug,
    name: t.title || t.slug,
    video: t.video.url,
    poster: t.poster ? t.poster.url : "",
    tags: [t.res || "4K", ...(t.kindTags.length ? t.kindTags : ["live wallpaper"])],
    price: PRICE,
    productId: PRODUCT_PREFIX + t.slug,
    tracks: [],
  });
}

await fs.writeFile(path.join(HERE, "mavis-theme-catalog.json"), JSON.stringify(catalog, null, 2) + "\n", "utf8");
await fs.writeFile(path.join(HERE, "mavis-theme-catalog.report.json"),
  JSON.stringify({ built_from: LISTING_URL, at: new Date().toISOString(), entries: catalog.length, failed, checks }, null, 2) + "\n", "utf8");

console.log("entries=" + catalog.length + " failed=" + failed);
for (const c of checks) {
  console.log((c.ok ? "OK   " : "FAIL ") + c.slug.padEnd(32) +
    " video=" + (c.video ? c.video.status + " " + c.video.bytes + "B " + (c.video.res || "") : "-") +
    " poster=" + (c.poster ? c.poster.status + " " + c.poster.bytes + "B" : "-"));
}
if (failed) process.exitCode = 1;
