// mavis-live-wallpaper-frames.mjs
// Captures the wallpaper region only (top of the screen, no UI) over time,
// AFTER the browser takes playback away, so the frames show whether the
// wallpaper is moving or frozen.
//   node mavis-live-wallpaper-frames.mjs <url> <outDir> <label>
import { chromium } from 'file:///C:/Users/D/node_modules/playwright/index.mjs';
import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';

const url = process.argv[2], outDir = process.argv[3], label = process.argv[4];
fs.mkdirSync(outDir, { recursive: true });
const browser = await chromium.launch({ headless: true, executablePath: 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe', args: ['--autoplay-policy=no-user-gesture-required'] });
const ctx = await browser.newContext({ viewport: { width: 405, height: 874 }, deviceScaleFactor: 2, isMobile: true, hasTouch: true });
const page = await ctx.newPage();
await page.goto(url + '/?live=1', { waitUntil: 'domcontentloaded', timeout: 90000 });
const read = () => page.evaluate(() => { const v = document.querySelector('flt-platform-view video'); return v ? { paused: v.paused, ct: +v.currentTime.toFixed(2), w: v.videoWidth, h: v.videoHeight } : null; });
for (let i = 0; i < 120; i++) { await page.waitForTimeout(500); const s = await read(); if (s && !s.paused && s.ct > 0.3) break; }

// The wallpaper region: the top of the screen, above the ticker. No UI there.
const clip = { x: 0, y: 0, width: 405, height: 300 };

const running = [];
for (let i = 0; i < 4; i++) {
  await page.waitForTimeout(2500);
  const file = path.join(outDir, label + '-running-' + i + '.png');
  await page.screenshot({ path: file, clip });
  running.push({ file: path.basename(file), md5: crypto.createHash('md5').update(fs.readFileSync(file)).digest('hex'), state: await read() });
}

// the browser takes playback away, exactly as a hidden tab does
await page.evaluate(() => { const v = document.querySelector('flt-platform-view video'); if (v) v.pause(); });
await page.waitForTimeout(1500);

const after = [];
for (let i = 0; i < 5; i++) {
  await page.waitForTimeout(2000);
  const file = path.join(outDir, label + '-afterpause-' + i + '.png');
  await page.screenshot({ path: file, clip });
  after.push({ file: path.basename(file), md5: crypto.createHash('md5').update(fs.readFileSync(file)).digest('hex'), state: await read() });
}
const uniq = (a) => new Set(a.map(f => f.md5)).size;
const summary = {
  label, url, clip,
  whilePlaying: running, afterBrowserPause: after,
  distinctWhilePlaying: uniq(running), distinctAfterPause: uniq(after),
  verdict: uniq(after) === 1 ? 'FROZEN after the browser paused it' : 'STILL MOVING after the browser paused it (' + uniq(after) + ' distinct frames)',
};
fs.writeFileSync(path.join(outDir, label + '-frames.json'), JSON.stringify(summary, null, 2));
console.log(JSON.stringify(summary, null, 1));
await browser.close();
