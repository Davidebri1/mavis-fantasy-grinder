/**
 * Headed verification of the live app.
 *
 * DraftKings answers real browsers and refuses headless and datacenter
 * clients, so every check of the live slate has to run in a headed browser
 * or it proves nothing.
 */
import { chromium } from "playwright";
import { existsSync, readdirSync } from "node:fs";
import path from "node:path";

function findChromium() {
  const base = path.join(process.env.USERPROFILE ?? "", "AppData", "Local", "ms-playwright");
  if (!existsSync(base)) return undefined;
  const found = [];
  for (const dir of readdirSync(base)) {
    if (!dir.startsWith("chromium-")) continue;
    const exe = path.join(base, dir, "chrome-win64", "chrome.exe");
    if (existsSync(exe)) found.push(exe);
  }
  found.sort();
  return found[found.length - 1];
}

const BASE = process.env.STRESS_BASE ?? "https://mavis-fantasy-grinder.pages.dev";
const OUT = process.env.STRESS_OUT ?? "logs/live-headed.png";
const WAIT = Number(process.env.STRESS_WAIT ?? 20000);

const browser = await chromium.launch({ executablePath: findChromium(), headless: false });
const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
const page = await ctx.newPage();
const consoleMsgs = [];
const dk = [];
const api = [];
page.on("console", (m) => { if (m.type() === "error" || m.type() === "warning") consoleMsgs.push(m.type() + ": " + m.text().slice(0, 180)); });
page.on("pageerror", (e) => consoleMsgs.push("pageerror: " + String(e).slice(0, 180)));
page.on("response", (r) => {
  const u = r.url();
  if (u.includes("draftkings")) dk.push(r.status() + " " + u.slice(0, 100));
  if (u.includes("workers.dev")) api.push(r.status() + " " + u.slice(0, 100));
});

await page.goto(BASE + "/#/nfl", { waitUntil: "domcontentloaded", timeout: 90000 });
await page.waitForTimeout(WAIT);

const state = await page.evaluate(() => {
  const text = document.body.innerText;
  const grab = (re) => { const m = text.match(re); return m ? m[0] : null; };
  return {
    title: document.title,
    hasSampleBanner: /sample|modelled|modeled|estimated|no draftkings|unavailable/i.test(text),
    bannerLines: text.split("\n").filter((l) => /sample|modelled|modeled|no draftkings|unavailable|error|could not/i.test(l)).slice(0, 8),
    built: grab(/\b(\d{1,4})\b\s*\n?\s*of \d+ requested/) || grab(/Lineups built\n(\d+)/),
    articles: document.querySelectorAll("article").length,
    hasStacksTab: [...document.querySelectorAll("button")].some((b) => (b.textContent || "").trim() === "Stacks"),
    firstLineupText: (document.querySelector("article")?.innerText || "").split("\n").slice(0, 8),
    playersRow: (document.querySelector("tbody tr")?.innerText || "").split("\n").slice(0, 8),
  };
});
console.log("=== STATE ===");
console.log(JSON.stringify(state, null, 2));
console.log("=== DK RESPONSES (" + dk.length + ") ===\n" + dk.slice(0, 6).join("\n"));
console.log("=== API RESPONSES (" + api.length + ") ===\n" + api.slice(0, 6).join("\n"));
console.log("=== CONSOLE (" + consoleMsgs.length + ") ===\n" + consoleMsgs.slice(0, 6).join("\n"));
await page.screenshot({ path: OUT });
await browser.close();
