import { spawn } from 'node:child_process';
import { writeFile, mkdir, readFile } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { pixelStats, asciiMap, textContrast } from './pixels.mjs';

const URL_ARG = process.argv[2];
const OUT = path.resolve(process.argv[3] || 'shots');
const PORT = Number(process.argv[4] || 9333);
const LABEL = process.argv[5] || '';

const CHROME = [
  'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
  path.join(process.env.LOCALAPPDATA || '', 'Google', 'Chrome', 'Application', 'chrome.exe')
].find((p) => p && existsSync(p));
if (!CHROME) throw new Error('chrome not found');

const profile = path.join(os.tmpdir(), 'dreamtop-cdp-profile');
await mkdir(profile, { recursive: true });
await mkdir(OUT, { recursive: true });

const child = spawn(CHROME, [
  '--headless=new', '--remote-debugging-port=' + PORT, '--user-data-dir=' + profile,
  '--no-first-run', '--no-default-browser-check', '--disable-gpu', '--hide-scrollbars',
  '--force-color-profile=srgb', '--window-size=1440,900', 'about:blank'
], { stdio: 'ignore' });

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function browserWs(){
  for (let i = 0; i < 60; i++){
    try {
      const j = await (await fetch('http://127.0.0.1:' + PORT + '/json/version')).json();
      if (j.webSocketDebuggerUrl) return j.webSocketDebuggerUrl;
    } catch {}
    await sleep(300);
  }
  throw new Error('no debug endpoint');
}

const ws = new WebSocket(await browserWs());
await new Promise((res, rej) => { ws.onopen = res; ws.onerror = () => rej(new Error('ws fail')); });

let id = 0;
const pending = new Map();
const events = [];
ws.onmessage = (ev) => {
  const m = JSON.parse(ev.data);
  if (m.id && pending.has(m.id)){
    const { resolve, reject } = pending.get(m.id);
    pending.delete(m.id);
    if (m.error) reject(new Error(m.method + ' ' + JSON.stringify(m.error)));
    else resolve(m.result);
  } else if (m.method) events.push(m);
};
function send(method, params, sessionId){
  const mid = ++id;
  const payload = { id: mid, method, params: params || {} };
  if (sessionId) payload.sessionId = sessionId;
  return new Promise((resolve, reject) => {
    pending.set(mid, { resolve, reject });
    ws.send(JSON.stringify(payload));
    setTimeout(() => { if (pending.has(mid)){ pending.delete(mid); reject(new Error('timeout ' + method)); } }, 60000);
  });
}

const { targetId } = await send('Target.createTarget', { url: 'about:blank' });
const { sessionId } = await send('Target.attachToTarget', { targetId, flatten: true });
await send('Page.enable', {}, sessionId);
await send('Runtime.enable', {}, sessionId);
await send('Log.enable', {}, sessionId);

async function evaluate(expression){
  const r = await send('Runtime.evaluate', { expression, returnByValue: true, awaitPromise: true }, sessionId);
  if (r.exceptionDetails) throw new Error('page error: ' + JSON.stringify(r.exceptionDetails).slice(0, 300));
  return r.result.value;
}

const GEOMETRY = "(() => { const q = (s) => document.querySelector(s); const textW = (s) => { const el = q(s); if (!el || !el.firstChild) return null; const r = document.createRange(); r.selectNodeContents(el); return Math.round(r.getBoundingClientRect().width); }; const box = (s) => { const el = q(s); if (!el) return null; const r = el.getBoundingClientRect(); const cs = getComputedStyle(el); return { sel: s, x: Math.round(r.x), y: Math.round(r.y + window.scrollY), vx: Math.round(r.x), vy: Math.round(r.y), w: Math.round(r.width), h: Math.round(r.height), font: cs.fontFamily.split(',')[0].replace(/'/g,''), size: cs.fontSize, weight: cs.fontWeight, style: cs.fontStyle, color: cs.color, track: cs.letterSpacing, opacity: cs.opacity }; }; return { viewport: window.innerWidth + 'x' + window.innerHeight, scrollWidth: document.documentElement.scrollWidth, overflowX: document.documentElement.scrollWidth > window.innerWidth, scrollHeight: document.documentElement.scrollHeight, texts: Array.prototype.map.call(document.querySelectorAll('.mark,.status,.voice,.creed,.contact'), function(el){ var r = el.getBoundingClientRect(); var cs = getComputedStyle(el); return { sel: el.className.split(' ')[0], vx: Math.round(r.x), vy: Math.round(r.y), w: Math.round(r.width), h: Math.round(r.height), size: cs.fontSize, color: cs.color }; }), marks: ['.mark','.status','.voice','.creed','.contact','.hint','.frame__col'].map(box).filter(Boolean), textW: { mark: textW('.mark'), status: textW('.status'), voice: textW('.voice'), contact: textW('.contact') } }; })()";

async function shoot(name, metrics, opts){
  opts = opts || {};
  await send('Emulation.setDeviceMetricsOverride', {
    width: metrics.width, height: metrics.height, deviceScaleFactor: metrics.dsf,
    mobile: !!metrics.mobile, screenWidth: metrics.width, screenHeight: metrics.height
  }, sessionId);
  await send('Page.navigate', { url: URL_ARG }, sessionId);
  await sleep(2600);
  if (opts.scrollTo){
    await evaluate("(() => { const el = document.querySelector('" + opts.scrollTo + "'); if (el) el.scrollIntoView({block:'center', behavior:'instant'}); return window.scrollY; })()");
    await sleep(1400);
  }
  const geom = await evaluate(GEOMETRY);
  let params = { format: 'png', captureBeyondViewport: !!opts.full };
  if (opts.full){
    const m = await send('Page.getLayoutMetrics', {}, sessionId);
    const size = m.cssContentSize || m.contentSize;
    params.clip = { x: 0, y: 0, width: size.width, height: size.height, scale: 1 };
  }
  const shot = await send('Page.captureScreenshot', params, sessionId);
  const png = Buffer.from(shot.data, 'base64');
  const file = path.join(OUT, name);
  await writeFile(file, png);
  const stats = pixelStats(png);
  const contrast = {};
  for (const t of (geom.texts || [])){
    if (t.w < 4 || t.h < 4) continue;
    if (t.vy + t.h < 0 || t.vy > metrics.height || t.vx + t.w < 0 || t.vx > metrics.width) continue;
    const c = textContrast(png, { x: t.vx, y: t.vy, w: t.w, h: t.h }, metrics.dsf);
    if (c) contrast[t.sel + '@' + t.size] = Object.assign({ size: t.size, color: t.color }, c);
  }
  const map = asciiMap(png, opts.asciiCols || 88);
  await writeFile(path.join(OUT, name.replace(/\.png$/, '.ascii.txt')), map, 'utf8');
  return { file: path.basename(file), viewport: metrics, stats, contrast, geometry: geom };
}

const results = [];
results.push(await shoot('mobile-405.png', { width: 405, height: 844, dsf: 2, mobile: true }, { asciiCols: 60 }));
results.push(await shoot('desktop-1440.png', { width: 1440, height: 900, dsf: 1 }, { asciiCols: 100 }));
results.push(await shoot('mobile-405-voice.png', { width: 405, height: 844, dsf: 2, mobile: true }, { scrollTo: 'main > section:nth-of-type(4)', asciiCols: 60 }));
results.push(await shoot('desktop-1440-voice.png', { width: 1440, height: 900, dsf: 1 }, { scrollTo: 'main > section:nth-of-type(4)', asciiCols: 100 }));
results.push(await shoot('mobile-405-close.png', { width: 405, height: 844, dsf: 2, mobile: true }, { scrollTo: '.act--close', asciiCols: 60 }));
results.push(await shoot('desktop-1440-close.png', { width: 1440, height: 900, dsf: 1 }, { scrollTo: '.act--close', asciiCols: 100 }));

const consoleIssues = events
  .filter((e) => e.method === 'Runtime.exceptionThrown' || e.method === 'Log.entryAdded' ||
    (e.method === 'Runtime.consoleAPICalled' && ['error','warning','assert'].includes(e.params.type)))
  .map((e) => ({ method: e.method, detail: JSON.stringify(e.params).slice(0, 300) }));

const out = { label: LABEL, url: URL_ARG, shots: results, consoleIssues };
await writeFile(path.join(OUT, 'verification.json'), JSON.stringify(out, null, 2));
console.log(JSON.stringify(out, null, 2));
ws.close();
child.kill();
process.exit(0);
