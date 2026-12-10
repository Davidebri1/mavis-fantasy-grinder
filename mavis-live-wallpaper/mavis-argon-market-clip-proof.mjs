// mavis-argon-market-clip-proof.mjs
// The Premium Market's focused card clip is a NativeVideoSurface (a raw
// <video> platform view). This does what the browser does - takes playback
// away - and watches whether the app brings the clip back by itself.
import { chromium } from 'file:///C:/Users/D/node_modules/playwright/index.mjs';
import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';

const url = process.argv[2], outDir = process.argv[3];
fs.mkdirSync(outDir, { recursive: true });
const browser = await chromium.launch({ headless: true, executablePath: 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe', args: ['--autoplay-policy=no-user-gesture-required'] });
const ctx = await browser.newContext({ viewport: { width: 405, height: 874 }, deviceScaleFactor: 2, isMobile: true, hasTouch: true });
const page = await ctx.newPage();
await page.goto(url + '/?drawer=premium', { waitUntil: 'domcontentloaded', timeout: 90000 });

const read = () => page.evaluate(() => {
  const pv = [...document.querySelectorAll('flt-platform-view video')];
  return pv.map(v => ({ paused: v.paused, ct: +v.currentTime.toFixed(2), rs: v.readyState, src: (v.currentSrc || v.src || '').slice(-34) }));
});
for (let i = 0; i < 80; i++) { await page.waitForTimeout(500); const s = await read(); if (s.some(v => !v.paused && v.rs >= 2)) break; }

const before = await read();
// the browser takes playback away from every clip
await page.evaluate(() => { document.querySelectorAll('flt-platform-view video').forEach(v => v.pause()); });
await page.waitForTimeout(1500);
const at1 = await read();
await page.waitForTimeout(6000);
const at7 = await read();
await page.waitForTimeout(6000);
const at13 = await read();
const clip = { x: 0, y: 0, width: 405, height: 300 };
const shots = [];
for (let i = 0; i < 4; i++) {
  await page.waitForTimeout(2000);
  const f = path.join(outDir, 'argon-clip-' + i + '.png');
  await page.screenshot({ path: f, clip });
  shots.push({ file: path.basename(f), md5: crypto.createHash('md5').update(fs.readFileSync(f)).digest('hex') });
}
console.log(JSON.stringify({ before, at1, at7, at13, distinctFrames: new Set(shots.map(s => s.md5)).size, shots }, null, 1));
await browser.close();
