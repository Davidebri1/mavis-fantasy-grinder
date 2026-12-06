import { readFile, writeFile, mkdir, rm, readdir, copyFile, stat } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const SRC = path.join(HERE, 'src');
const DIST = path.join(HERE, 'dist');

/* ---------------------------------------------------------------------------
   SINGLE SOURCE OF TRUTH.
   Change the domain in this one object, rebuild, and every reference
   (mailto link, visible address, canonical url, og:url) follows.
--------------------------------------------------------------------------- */
const CONFIG = {
  DOMAIN: 'dreamtop.dpdns.org',
  EMAIL_LOCAL: 'davidebri',
};
CONFIG.EMAIL = CONFIG.EMAIL_LOCAL + '@' + CONFIG.DOMAIN;
CONFIG.CANONICAL = 'https://' + CONFIG.DOMAIN + '/';

/* ------------------------------ seeded star field ------------------------------ */
function mulberry32(a){
  return function(){
    a |= 0; a = (a + 0x6D2B79F5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function buildStars(){
  const rnd = mulberry32(20261206);
  const parts = [];
  let twinkle = 0;
  for (let i = 0; i < 178; i++){
    const x = (rnd() * 1440).toFixed(1);
    // bias upward: the sky is the open part of the frame
    const y = (Math.pow(rnd(), 1.7) * 660 + rnd() * 14).toFixed(1);
    const r = (0.35 + Math.pow(rnd(), 3) * 1.35).toFixed(2);
    const o = (0.22 + rnd() * 0.66).toFixed(2);
    if (twinkle < 13 && rnd() > 0.82){
      const delay = (rnd() * 6).toFixed(2);
      const dur = (5 + rnd() * 4).toFixed(2);
      parts.push('<circle class="tw" cx="' + x + '" cy="' + y + '" r="' + r + '" opacity="' + o + '" style="animation-delay:' + delay + 's;animation-duration:' + dur + 's"/>');
      twinkle++;
    } else {
      parts.push('<circle cx="' + x + '" cy="' + y + '" r="' + r + '" opacity="' + o + '"/>');
    }
  }
  return '<svg viewBox="0 0 1440 900" preserveAspectRatio="xMidYMid slice" focusable="false">' + parts.join('') + '</svg>';
}

/* ------------------------------ favicon.ico ------------------------------ */
function icoPixel(x, y){
  // returns [r,g,b,a] for a 32x32 top-down coordinate
  // summit: filled triangle
  const ax = 16, ay = 5.5, base = 24.5, half = 11.5;
  if (y >= ay && y <= base){
    const hw = half * ((y - ay) / (base - ay));
    if (Math.abs(x - ax) <= hw) return [237, 238, 246, 255];
  }
  // horizon light beneath the summit
  if (y >= 27.2 && y <= 29.0 && x >= 7 && x <= 25){
    return [232, 178, 122, 235];
  }
  return [0, 0, 0, 0];
}

function buildIco(){
  const S = 32, SS = 4;
  const pixels = Buffer.alloc(S * S * 4);
  for (let py = 0; py < S; py++){
    for (let px = 0; px < S; px++){
      let r = 0, g = 0, b = 0, a = 0;
      for (let sy = 0; sy < SS; sy++){
        for (let sx = 0; sx < SS; sx++){
          const c = icoPixel(px + (sx + 0.5) / SS, py + (sy + 0.5) / SS);
          const w = c[3] / 255;
          r += c[0] * w; g += c[1] * w; b += c[2] * w; a += c[3];
        }
      }
      const n = SS * SS;
      const alpha = a / n;
      const off = (py * S + px) * 4;
      pixels[off + 0] = alpha ? Math.round(r / (alpha / 255)) : 0; // B
      pixels[off + 1] = alpha ? Math.round(g / (alpha / 255)) : 0; // G
      pixels[off + 2] = alpha ? Math.round(b / (alpha / 255)) : 0; // R
      pixels[off + 3] = Math.round(alpha);
    }
  }
  // XOR bitmap: bottom-up rows, BGRA
  const xor = Buffer.alloc(S * S * 4);
  for (let y = 0; y < S; y++){
    const src = (S - 1 - y) * S * 4;
    pixels.copy(xor, y * S * 4, src, src + S * 4);
  }
  // AND mask: 1 = transparent
  const mask = Buffer.alloc(S * 4);
  for (let y = 0; y < S; y++){
    for (let x = 0; x < S; x++){
      const a = xor[((S - 1 - y) * S + x) * 4 + 3];
      if (a < 128) mask[y * 4 + (x >> 3)] |= (0x80 >> (x & 7));
    }
  }
  const info = Buffer.alloc(40);
  info.writeUInt32LE(40, 0); info.writeInt32LE(S, 4); info.writeInt32LE(S * 2, 8);
  info.writeUInt16LE(1, 12); info.writeUInt16LE(32, 14); info.writeUInt32LE(0, 16);
  info.writeUInt32LE(xor.length + mask.length, 20);
  const image = Buffer.concat([info, xor, mask]);

  const header = Buffer.alloc(6);
  header.writeUInt16LE(0, 0); header.writeUInt16LE(1, 2); header.writeUInt16LE(1, 4);
  const entry = Buffer.alloc(16);
  entry[0] = S; entry[1] = S; entry[2] = 0; entry[3] = 0;
  entry.writeUInt16LE(1, 4); entry.writeUInt16LE(32, 6);
  entry.writeUInt32LE(image.length, 8); entry.writeUInt32LE(22, 12);
  return Buffer.concat([header, entry, image]);
}

/* --------------------------------- build --------------------------------- */
async function copyDir(from, to){
  await mkdir(to, { recursive: true });
  const entries = await readdir(from, { withFileTypes: true });
  for (const e of entries){
    const src = path.join(from, e.name);
    const dst = path.join(to, e.name);
    if (e.isDirectory()) await copyDir(src, dst);
    else await copyFile(src, dst);
  }
}

const BUILD_ID = new Date().toISOString().slice(0, 10);

async function build(){
  const html = await readFile(path.join(SRC, 'index.html'), 'utf8');
  const css = await readFile(path.join(SRC, 'styles.css'), 'utf8');
  const js = await readFile(path.join(SRC, 'app.js'), 'utf8');

  const tokens = {
    '{{CSS}}': css,
    '{{JS}}': js,
    '{{STARS}}': buildStars(),
    '{{DOMAIN}}': CONFIG.DOMAIN,
    '{{EMAIL}}': CONFIG.EMAIL,
    '{{CANONICAL}}': CONFIG.CANONICAL,
    '{{BUILD_ID}}': BUILD_ID,
  };

  let out = html;
  for (const [k, v] of Object.entries(tokens)){
    out = out.split(k).join(v);
  }
  const leftovers = out.match(/\{\{[A-Z_]+\}\}/g);
  if (leftovers) throw new Error('unresolved tokens: ' + leftovers.join(', '));

  await rm(DIST, { recursive: true, force: true });
  await mkdir(DIST, { recursive: true });
  await writeFile(path.join(DIST, 'index.html'), out, 'utf8');

  await copyDir(path.join(SRC, 'assets'), path.join(DIST, 'assets'));
  await copyFile(path.join(SRC, 'favicon.svg'), path.join(DIST, 'favicon.svg'));
  await writeFile(path.join(DIST, 'favicon.ico'), buildIco());
  await writeFile(path.join(DIST, 'robots.txt'), 'User-agent: *\nAllow: /\n', 'utf8');

  // 404 — same environment, one line
  const mainStart = out.indexOf('<main>');
  const mainEnd = out.indexOf('</main>') + '</main>'.length;
  const nf = out.slice(0, mainStart)
    + '<main><section class="act"><div class="act__inner"><p class="voice reveal">Nothing here yet.</p></div></section></main>'
    + out.slice(mainEnd);
  await writeFile(path.join(DIST, '404.html'), nf, 'utf8');

  const stats = await stat(path.join(DIST, 'index.html'));
  console.log('built ' + path.join(DIST, 'index.html') + ' (' + stats.size + ' bytes)');
  console.log('domain: ' + CONFIG.DOMAIN + '  email: ' + CONFIG.EMAIL);
}

build().catch((e) => { console.error(e); process.exit(1); });
