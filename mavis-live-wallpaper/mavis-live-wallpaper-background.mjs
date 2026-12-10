// mavis-live-wallpaper-background.mjs
// Opens the app in one tab, opens a second tab (the app tab goes hidden), then
// brings the app back. Watches the live-wallpaper <video> across the trip.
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
const ctx = await browser.newContext({ viewport: { width: 405, height: 874 }, deviceScaleFactor: 2, isMobile: true, hasTouch: true });
const page = await ctx.newPage();
const log = [];
const mark = async (tag) => {
  const s = await page.evaluate(() => {
    const pv = [...document.querySelectorAll('flt-platform-view video')];
    const f = v => (v.paused ? 'P' : 'p') + 'ct' + v.currentTime.toFixed(2) + 'rs' + v.readyState + 'op' + v.style.opacity;
    return { hidden: document.hidden, vis: document.visibilityState, pv: pv.map(f) };
  });
  log.push({ tag, ...s });
};

await page.goto(base + '/?live=1', { waitUntil: 'domcontentloaded', timeout: 90000 });
await page.waitForTimeout(14000);
await mark('A visible, playing');
await page.screenshot({ path: path.join(outDir, 'a-before-hidden.png') });

// second tab -> the app tab becomes hidden
const other = await ctx.newPage();
await other.goto('about:blank');
await other.bringToFront();
await page.waitForTimeout(1000);
await mark('B hidden');
await page.waitForTimeout(8000);
await mark('C hidden 8s');
await page.screenshot({ path: path.join(outDir, 'b-hidden.png') });

// back to the app
await page.bringToFront();
await page.waitForTimeout(1500);
await mark('D back');
await page.waitForTimeout(8000);
await mark('E back 8s');
await page.screenshot({ path: path.join(outDir, 'c-back.png') });
await page.waitForTimeout(8000);
await mark('F back 16s');
await page.screenshot({ path: path.join(outDir, 'd-back-late.png') });

console.log(JSON.stringify(log, null, 1));
await browser.close();
