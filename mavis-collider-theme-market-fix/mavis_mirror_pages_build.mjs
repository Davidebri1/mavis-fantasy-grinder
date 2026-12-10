// Mirror a live Cloudflare Pages build into a local folder, file for file.
// mavis (2026-12-10). The deployed builds for six of the nine Collider builds exist only on the CDN,
// so redeploying one means putting its own bytes back. This copies every file the build serves:
// the shell, the Dart program, the asset manifest, the fonts and the canvaskit runtime.
//
//   node mavis_mirror_pages_build.mjs https://collider-build-glm533.pages.dev <outDir>

import fs from "node:fs/promises";
import path from "node:path";
import crypto from "node:crypto";

const base = process.argv[2];
const outDir = process.argv[3];
if (!base || !outDir) { console.error("usage: node mavis_mirror_pages_build.mjs <baseUrl> <outDir>"); process.exit(2); }
const origin = base.replace(/\/+$/, "");

async function tryGet(pathname) {
  const r = await fetch(origin + pathname, { redirect: "follow" });
  if (!r.ok) return null;
  const buf = Buffer.from(await r.arrayBuffer());
  return { buf, type: r.headers.get("content-type") || "" };
}
async function save(pathname, buf) {
  // "/" is the shell itself; it is stored as index.html so the folder stays a folder.
  const rel = pathname === "/" ? "index.html" : pathname.replace(/^\/+/, "");
  const dest = path.join(outDir, rel);
  await fs.mkdir(path.dirname(dest), { recursive: true });
  await fs.writeFile(dest, buf);
}
const manifest = {};
const seen = new Set();
async function grab(pathname) {
  if (seen.has(pathname)) return;
  seen.add(pathname);
  const got = await tryGet(pathname);
  if (!got) return;
  await save(pathname, got.buf);
  manifest[pathname] = { bytes: got.buf.length, sha256: crypto.createHash("sha256").update(got.buf).digest("hex").slice(0, 16) };
}

for (const p of ["/", "/index.html", "/flutter_bootstrap.js", "/flutter.js", "/main.dart.js",
                 "/manifest.json", "/favicon.png", "/flutter_service_worker.js", "/version.json",
                 "/assets/NOTICES.Z", "/assets/AssetManifest.bin.json", "/assets/FontManifest.json",
                 "/assets/AssetManifest.json"]) await grab(p);
for (const p of ["/icons/Icon-192.png", "/icons/Icon-512.png", "/icons/Icon-maskable-192.png", "/icons/Icon-maskable-512.png"]) await grab(p);
for (const p of ["/canvaskit/canvaskit.js", "/canvaskit/canvaskit.wasm", "/canvaskit/canvaskit.js.map",
                 "/canvaskit/chromium/canvaskit.js", "/canvaskit/chromium/canvaskit.wasm"]) await grab(p);

const man = await tryGet("/assets/AssetManifest.bin.json");
if (man) {
  let text = "";
  try { text = Buffer.from(JSON.parse(man.buf.toString("utf8")), "base64").toString("latin1"); }
  catch { text = man.buf.toString("latin1"); }
  const paths = new Set(text.match(/(?:assets|packages)\/[A-Za-z0-9._@/-]+/g) || []);
  for (const rel of paths) await grab("/assets/" + rel);
}
const fm = await tryGet("/assets/FontManifest.json");
if (fm) {
  try {
    const list = JSON.parse(fm.buf.toString("utf8"));
    for (const fam of list) for (const f of fam.fonts || []) if (f.asset) await grab("/assets/" + f.asset);
  } catch {}
}
await fs.writeFile(path.join(path.dirname(outDir), path.basename(outDir) + "-mirror-manifest.json"),
  JSON.stringify({ origin, at: new Date().toISOString(), files: manifest }, null, 2));
const total = Object.values(manifest).reduce((a, b) => a + b.bytes, 0);
console.log("mirrored " + Object.keys(manifest).length + " files, " + (total / 1048576).toFixed(1) + " MB -> " + outDir);
