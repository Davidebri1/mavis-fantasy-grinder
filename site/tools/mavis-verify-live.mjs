/* dreamtop - live check.
   Fetches the served HTML of the live page, scans it for any surviving slogan
   voice, and captures the live page at 405px (the only view that is used).

   usage: node site/tools/verify-live.mjs [url] [outDir] [port]
*/
import { writeFile, mkdir } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import { spawn } from 'node:child_process';
import path from 'node:path';
import os from 'node:os';

const URL_ARG = process.argv[2] || 'https://dreamtop.cc.cd/';
const OUT = path.resolve(process.argv[3] || 'shots');
const PORT = Number(process.argv[4] || 9351);

/* the voice that must not survive anywhere in the served html */
const BANNED = [
  'The next thing is being built above the weather.',
  'It will not be a smaller copy of what you already use.',
  'Every part of it answers to one hand.',
  'It will be shown when it is ready to be seen.',
  'Something is being built here.',
  'It will be shown when it is ready.',
];

const CHROME = [
  'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
  path.join(process.env.LOCALAPPDATA || '', 'Google', 'Chrome', 'Application', 'chrome.exe'),
].find((p) => p && existsSync(p));
if (!CHROME) throw new Error('chrome not found');

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

/* ---------------------------- served html ---------------------------- */
const res = await fetch(URL_ARG, { headers: { 'cache-control': 'no-cache' } });
const html = await res.text();
const found = BANNED.filter((s) => html.includes(s));
const metas = html.match(/<meta[^>]*>/g) || [];
const descriptions = metas.filter((m) => /description/i.test(m));
const voiceTags = html.match(/class="[^"]*\bvoice\b[^"]*"/g) || [];
const paragraphs = html.match(/<p[^>]*>[\s\S]*?<\/p>/g) || [];
const sections = html.match(/<section[^>]*>/g) || [];
const headings = html.match(/<h1[^>]*>[\s\S]*?<\/h1>/g) || [];

const htmlReport = {
  url: URL_ARG,
  status: res.status,
  bytes: html.length,
  bannedFound: found,
  descriptions,
  voiceTags,
  sections,
  paragraphs,
  headings,
  bodyText: (html.match(/<body[^>]*>([\s\S]*)<\/body>/) || [, ''])[1]
    .replace(/<script[\s\S]*?<\/script>/g, '')
    .replace(/<style[\s\S]*?<\/style>/g, '')
    .replace(/<svg[\s\S]*?<\/svg>/g, '')
    .replace(/<[^>]+>/g, ' ')
    .replace(/\s+/g, ' ')
    .trim(),
};

/* ------------------------------ capture ------------------------------ */
const profile = path.join(os.tmpdir(), 'dreamtop-verify-profile');
await mkdir(profile, { recursive: true });
await mkdir(OUT, { recursive: true });

const child = spawn(CHROME, [
  '--headless=new', '--remote-debugging-port=' + PORT, '--user-data-dir=' + profile,
  '--no-first-run', '--no-default-browser-check', '--disable-gpu', '--hide-scrollbars',
  '--force-color-profile=srgb', '--window-size=1440,900', 'about:blank',
], { stdio: 'ignore' });

async function browserWs() {
  for (let i = 0; i < 60; i++) {
    try {
      const j = await (await fetch('http://127.0.0.1:' + PORT + '/json/version')).json();
      if (j.webSocketDebuggerUrl) return j.webSocketDebuggerUrl;
    } catch {}
    await sleep(300);
  }
  throw new Error('no debug endpoint');
}

const ws = new WebSocket(await browserWs());
await new Promise((res2, rej) => { ws.onopen = res2; ws.onerror = () => rej(new Error('ws fail')); });

let id = 0;
const pending = new Map();
const events = [];
ws.onmessage = (ev) => {
  const m = JSON.parse(ev.data);
  if (m.id && pending.has(m.id)) {
    const { resolve, reject } = pending.get(m.id);
    pending.delete(m.id);
    if (m.error) reject(new Error(m.method + ' ' + JSON.stringify(m.error)));
    else resolve(m.result);
  } else if (m.method) events.push(m);
};
function send(method, params, sessionId) {
  const mid = ++id;
  const payload = { id: mid, method, params: params || {} };
  if (sessionId) payload.sessionId = sessionId;
  return new Promise((resolve, reject) => {
    pending.set(mid, { resolve, reject });
    ws.send(JSON.stringify(payload));
    setTimeout(() => { if (pending.has(mid)) { pending.delete(mid); reject(new Error('timeout ' + method)); } }, 60000);
  });
}

const { targetId } = await send('Target.createTarget', { url: 'about:blank' });
const { sessionId } = await send('Target.attachToTarget', { targetId, flatten: true });
await send('Page.enable', {}, sessionId);
await send('Runtime.enable', {}, sessionId);
await send('Log.enable', {}, sessionId);

async function evaluate(expression) {
  const r = await send('Runtime.evaluate', { expression, returnByValue: true, awaitPromise: true }, sessionId);
  if (r.exceptionDetails) throw new Error('page error: ' + JSON.stringify(r.exceptionDetails).slice(0, 300));
  return r.result.value;
}

const DOM_PROBE = "(() => ({ viewport: window.innerWidth + 'x' + window.innerHeight, scrollHeight: document.documentElement.scrollHeight, text: (document.body.innerText || '').replace(/\\s+/g, ' ').trim(), mark: (function(){ var el = document.querySelector('.mark'); if(!el) return null; var r = el.getBoundingClientRect(); return { text: el.textContent, w: Math.round(r.width), h: Math.round(r.height), x: Math.round(r.x), y: Math.round(r.y) }; })(), sections: document.querySelectorAll('main > section').length, description: (document.querySelector('meta[name=description]')||{}).content || null, ogDescription: (document.querySelector('meta[property=\"og:description\"]')||{}).content || null, twitterDescription: (document.querySelector('meta[name=\"twitter:description\"]')||{}).content || null }))()";

async function shoot(name, metrics) {
  await send('Emulation.setDeviceMetricsOverride', {
    width: metrics.width, height: metrics.height, deviceScaleFactor: metrics.dsf,
    mobile: !!metrics.mobile, screenWidth: metrics.width, screenHeight: metrics.height,
  }, sessionId);
  await send('Page.navigate', { url: URL_ARG }, sessionId);
  await sleep(2600);
  const probe = await evaluate(DOM_PROBE);
  const shot = await send('Page.captureScreenshot', { format: 'png' }, sessionId);
  const file = path.join(OUT, name);
  await writeFile(file, Buffer.from(shot.data, 'base64'));
  return { file: path.basename(file), viewport: metrics, probe };
}

const shots = [];
shots.push(await shoot('live-mobile-405.png', { width: 405, height: 844, dsf: 2, mobile: true }));
shots.push(await shoot('live-desktop-1440.png', { width: 1440, height: 900, dsf: 1 }));

const consoleIssues = events
  .filter((e) => e.method === 'Runtime.exceptionThrown' || e.method === 'Log.entryAdded' ||
    (e.method === 'Runtime.consoleAPICalled' && ['error', 'warning', 'assert'].includes(e.params.type)))
  .map((e) => ({ method: e.method, detail: JSON.stringify(e.params).slice(0, 300) }));

const report = { label: 'live-verify', url: URL_ARG, html: htmlReport, shots, consoleIssues };
await writeFile(path.join(OUT, 'live-verification.json'), JSON.stringify(report, null, 2), 'utf8');
console.log(JSON.stringify(report, null, 2));

ws.close();
child.kill();
process.exit(found.length || consoleIssues.length ? 1 : 0);
