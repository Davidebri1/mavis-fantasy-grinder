// mavis-live-wallpaper-probe.mjs
// Isolated Playwright probe: opens a Collider build at phone width, watches the
// live-wallpaper <video> over time, and captures frames as evidence.
import { chromium } from 'file:///C:/Users/D/node_modules/playwright/index.mjs';
import fs from 'node:fs';
import path from 'node:path';

const url = process.argv[2];
const outDir = process.argv[3];
const seconds = Number(process.argv[4] || 90);
const shotEvery = Number(process.argv[5] || 10);
const useRealChrome = process.argv[6] === 'chrome';

fs.mkdirSync(outDir, { recursive: true });

const browser = await chromium.launch({
  headless: true,
  ...(useRealChrome ? { executablePath: 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe' } : {}),
  args: ['--autoplay-policy=no-user-gesture-required', '--disable-background-timer-throttling', '--disable-renderer-backgrounding'],
});
const ctx = await browser.newContext({
  viewport: { width: 405, height: 874 },
  deviceScaleFactor: 2,
  isMobile: true,
  hasTouch: true,
  userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.5 Mobile/15E148 Safari/604.1',
});
const page = await ctx.newPage();
const consoleErrors = [];
page.on('console', m => { if (m.type() === 'error') consoleErrors.push(m.text().slice(0, 200)); });
page.on('pageerror', e => consoleErrors.push('pageerror: ' + String(e).slice(0, 200)));

await page.goto(url, { waitUntil: 'domcontentloaded', timeout: 90000 });

const samples = [];
const shots = [];
const t0 = Date.now();
let shotIdx = 0;
while ((Date.now() - t0) / 1000 < seconds) {
  await page.waitForTimeout(500);
  const s = await page.evaluate(() => {
    const all = [...document.querySelectorAll('video')];
    const pv = all.filter(v => v.closest('flt-platform-view'));
    const f = v => ({
      paused: v.paused, ct: +v.currentTime.toFixed(2), rs: v.readyState,
      opacity: v.style.opacity, w: v.videoWidth, h: v.videoHeight,
      src: (v.currentSrc || v.src || '').slice(-46),
    });
    return { all: all.length, pv: pv.map(f), other: all.filter(v => !v.closest('flt-platform-view')).map(f) };
  });
  samples.push({ t: +((Date.now() - t0) / 1000).toFixed(1), ...s });
  const el = (Date.now() - t0) / 1000;
  if (shotIdx === 0 || el >= shotIdx * shotEvery) {
    const file = path.join(outDir, `frame-${String(shotIdx).padStart(2, '0')}-t${Math.round(el)}s.png`);
    await page.screenshot({ path: file });
    shots.push(file);
    shotIdx++;
  }
}
const summary = {
  url, seconds,
  videoCounts: [...new Set(samples.map(s => s.all))],
  pvStates: [...new Set(samples.map(s => s.pv.map(v => (v.paused ? 'P' : 'p') + 'r' + v.rs + 'o' + v.opacity + 'w' + v.w + 'x' + v.h).join(',')))],
  neverPlayed: samples.every(s => s.pv.length === 0),
  everPaused: samples.some(s => s.pv.some(v => v.paused)),
  ctTrace: samples.filter((_, i) => i % 10 === 0).map(s => s.t + 's:' + s.pv.map(v => (v.paused ? 'P' : 'p') + v.ct).join(',')),
  consoleErrors: consoleErrors.slice(0, 10),
  shots,
};
fs.writeFileSync(path.join(outDir, 'probe.json'), JSON.stringify(summary, null, 2));
console.log(JSON.stringify(summary, null, 2));
await browser.close();
