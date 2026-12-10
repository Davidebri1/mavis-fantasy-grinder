// mavis-live-wallpaper-resume-proof.mjs
// The proof: the browser takes playback away on its own (a hidden tab pauses a
// media element; an element moved in the document is reset). This script does
// exactly what the browser does, then watches whether the app brings the
// wallpaper back by itself.
//
//   node mavis-live-wallpaper-resume-proof.mjs <url> <outDir> <label>
import { chromium } from 'file:///C:/Users/D/node_modules/playwright/index.mjs';
import fs from 'node:fs';
import path from 'node:path';

const url = process.argv[2];
const outDir = process.argv[3];
const label = process.argv[4] || 'run';
fs.mkdirSync(outDir, { recursive: true });

const browser = await chromium.launch({
  headless: true,
  executablePath: 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
  args: ['--autoplay-policy=no-user-gesture-required'],
});
const ctx = await browser.newContext({ viewport: { width: 405, height: 874 }, deviceScaleFactor: 2, isMobile: true, hasTouch: true });
const page = await ctx.newPage();
const errs = [];
page.on('pageerror', e => errs.push('pageerror: ' + String(e).slice(0, 140)));

await page.goto(url + '/?live=1', { waitUntil: 'domcontentloaded', timeout: 90000 });

const read = () => page.evaluate(() => {
  const pv = [...document.querySelectorAll('flt-platform-view video')];
  const v = pv[0];
  return v ? { n: pv.length, paused: v.paused, ct: +v.currentTime.toFixed(2), rs: v.readyState, op: v.style.opacity } : { n: 0 };
});

// wait for the wallpaper to be running
let ready = null;
for (let i = 0; i < 120; i++) {
  await page.waitForTimeout(500);
  const s = await read();
  if (s.n && !s.paused && s.rs >= 2) { ready = s; break; }
}
const log = [{ step: '0 wallpaper running', ...ready }];
await page.screenshot({ path: path.join(outDir, label + '-1-running.png') });

// ---- A: the browser pauses the element (what a hidden tab does) -------------
await page.evaluate(() => { const v = document.querySelector('flt-platform-view video'); if (v) v.pause(); });
await page.waitForTimeout(300);
log.push({ step: 'A paused by the browser', ...(await read()) });
await page.waitForTimeout(4000);
const a4 = await read();
log.push({ step: 'A +4s', ...a4 });
await page.waitForTimeout(6000);
const a10 = await read();
log.push({ step: 'A +10s', ...a10 });
await page.screenshot({ path: path.join(outDir, label + '-2-after-browser-pause.png') });

const recoveredFromPause = !a4.paused && !a10.paused;

// ---- B: the element is reset (what a moved platform view does) -------------
await page.evaluate(() => {
  const v = document.querySelector('flt-platform-view video');
  if (!v) return;
  v.removeAttribute('src'); v.load();
  v.src = v.currentSrc || v.src;
  v.load();
});
await page.waitForTimeout(5000);
const b5 = await read();
log.push({ step: 'B +5s after reset', ...b5 });
await page.waitForTimeout(7000);
const b12 = await read();
log.push({ step: 'B +12s after reset', ...b12 });
await page.screenshot({ path: path.join(outDir, label + '-3-after-element-reset.png') });

const recoveredFromReset = !b12.paused;

// ---- C: does it keep playing, and does the picture keep moving? -----------
const frames = [];
for (let i = 0; i < 6; i++) {
  await page.waitForTimeout(3000);
  const s = await read();
  frames.push(s.t = (i * 3 + 3) + 's:' + (s.paused ? 'P' : 'p') + s.ct);
  if (i === 0 || i === 5) await page.screenshot({ path: path.join(outDir, label + '-4-playing-' + i + '.png') });
}

const summary = {
  label, url,
  recoveredFromPause, recoveredFromReset,
  frames, log, errs: errs.slice(0, 6),
};
fs.writeFileSync(path.join(outDir, label + '-summary.json'), JSON.stringify(summary, null, 2));
console.log(JSON.stringify(summary, null, 1));
await browser.close();
