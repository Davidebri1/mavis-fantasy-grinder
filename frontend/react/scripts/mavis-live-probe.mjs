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
const browser = await chromium.launch({ executablePath: findChromium() });
const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
const page = await ctx.newPage();
const consoleMsgs = [];
const dkReqs = [];
const apiReqs = [];
page.on("console", (m) => { if (m.type() === "error" || m.type() === "warning") consoleMsgs.push(m.type() + ": " + m.text().slice(0, 160)); });
page.on("pageerror", (e) => consoleMsgs.push("pageerror: " + String(e).slice(0, 160)));
page.on("request", (r) => {
  const u = r.url();
  if (u.includes("draftkings")) dkReqs.push(r.method() + " " + u.slice(0, 110));
  if (u.includes("workers.dev")) apiReqs.push(r.method() + " " + u.slice(0, 110));
});
await page.goto(process.env.STRESS_BASE + "/#/nfl", { waitUntil: "domcontentloaded", timeout: 90000 });
await page.waitForTimeout(14000);
const text = await page.evaluate(() => document.body.innerText.slice(0, 1800));
const counts = await page.evaluate(() => ({
  articles: document.querySelectorAll("article").length,
  rows: document.querySelectorAll("tbody tr").length,
  players: document.querySelectorAll("[role='button']").length,
}));
console.log("=== BODY TEXT ===\n" + text);
console.log("=== COUNTS === " + JSON.stringify(counts));
console.log("=== DK REQUESTS (" + dkReqs.length + ") ===\n" + dkReqs.slice(0, 6).join("\n"));
console.log("=== API REQUESTS (" + apiReqs.length + ") ===\n" + apiReqs.slice(0, 6).join("\n"));
console.log("=== CONSOLE (" + consoleMsgs.length + ") ===\n" + consoleMsgs.slice(0, 8).join("\n"));
await browser.close();
