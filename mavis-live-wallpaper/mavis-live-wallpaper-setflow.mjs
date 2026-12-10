// mavis-live-wallpaper-setflow.mjs
// Drives the real flow: open the Theme Gallery, pick a live theme, Set wallpaper,
// return home, and watch the live-wallpaper <video> the whole time.
import { chromium } from 'file:///C:/Users/D/node_modules/playwright/index.mjs';
import fs from 'node:fs';
import path from 'node:path';

const base = process.argv[2];
const outDir = process.argv[3];
fs.mkdirSync(outDir, { recursive: true });

const browser = await chromium.launch({
  headless: true,
  executablePath: 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
  args: ['--autoplay-policy=no-user-gesture-required'],
});
const ctx = await browser.newContext({
  viewport: { width: 405, height: 874 }, deviceScaleFactor: 2, isMobile: true, hasTouch: true,
});
const page = await ctx.newPage();
const errs = [];
page.on('pageerror', e => errs.push('pageerror: ' + String(e).slice(0, 160)));
page.on('console', m => { if (m.type() === 'error') errs.push(m.text().slice(0, 160)); });

const state = async (tag) => {
  const s = await page.evaluate(() => {
    const all = [...document.querySelectorAll('video')];
    const pv = all.filter(v => v.closest('flt-platform-view'));
    const f = v => (v.paused ? 'P' : 'p') + 'ct' + v.currentTime.toFixed(1) + 'rs' + v.readyState + 'op' + v.style.opacity + '|' + (v.currentSrc||v.src||'').slice(-30);
    return { all: all.length, pv: pv.map(f), other: all.filter(v => !v.closest('flt-platform-view')).map(f) };
  });
  return { tag, ...s };
};

const log = [];
const t0 = Date.now();
const mark = async (tag) => log.push({ t: +((Date.now()-t0)/1000).toFixed(1), ...(await state(tag)) });

await page.goto(base + '/?live=1', { waitUntil: 'domcontentloaded', timeout: 90000 });
await page.waitForTimeout(14000);
await mark('home-live');
await page.screenshot({ path: path.join(outDir, '01-home-live.png') });

// open the Theme Gallery
await page.goto(base + '/?live=1&drawer=themes', { waitUntil: 'domcontentloaded', timeout: 90000 });
await page.waitForTimeout(14000);
await mark('gallery');
await page.screenshot({ path: path.join(outDir, '02-gallery.png') });

// tap "Set wallpaper" (bottom-right white pill)
const box = await page.evaluate(() => {
  const c = document.querySelector('canvas');
  return c ? { w: c.clientWidth, h: c.clientHeight } : null;
});
// the Set pill sits under the preview window, right aligned
await page.touchscreen.tap(285, 640).catch(()=>{});
await page.waitForTimeout(2500);
await mark('after-set-tap');
await page.screenshot({ path: path.join(outDir, '03-after-set-tap.png') });

// back home
await page.goto(base + '/?live=1', { waitUntil: 'domcontentloaded', timeout: 90000 });
await page.waitForTimeout(12000);
await mark('home-again');
await page.screenshot({ path: path.join(outDir, '04-home-again.png') });

for (let i = 0; i < 8; i++) { await page.waitForTimeout(4000); await mark('home+' + (i*4+4) + 's'); }
await page.screenshot({ path: path.join(outDir, '05-home-late.png') });

console.log(JSON.stringify({ log, errs: errs.slice(0,8) }, null, 1));
await browser.close();
