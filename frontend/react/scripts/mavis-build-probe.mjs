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
const browser = await chromium.launch({ executablePath: findChromium(), headless: false });
const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });
const consoleMsgs = [];
const apiCalls = [];
page.on("console", (m) => { if (m.type() === "error" || m.type() === "warning") consoleMsgs.push(m.type() + ": " + m.text().slice(0, 200)); });
page.on("pageerror", (e) => consoleMsgs.push("pageerror: " + String(e).slice(0, 200)));
page.on("response", async (r) => {
  if (!r.url().includes("workers.dev")) return;
  let body = "";
  try { body = (await r.text()).slice(0, 300); } catch {}
  apiCalls.push(r.status() + " " + r.url().replace(/^.*workers\.dev/, "") + " :: " + body);
});
await page.goto(BASE + "/#/nfl", { waitUntil: "domcontentloaded", timeout: 90000 });
await page.waitForTimeout(14000);
const before = await page.evaluate(() => ({
  buildBtn: [...document.querySelectorAll("button")].map(b => (b.textContent||"").trim()).filter(t => /Build|Building/.test(t)),
  panelText: (document.querySelector("article")?.parentElement?.innerText || "").slice(0, 300),
}));
console.log("BEFORE CLICK: " + JSON.stringify(before, null, 2));
await page.getByRole("button", { name: /Build portfolio|Building/ }).first().click();
await page.waitForTimeout(25000);
const after = await page.evaluate(() => ({
  buildBtn: [...document.querySelectorAll("button")].map(b => (b.textContent||"").trim()).filter(t => /Build|Building/.test(t)),
  articles: document.querySelectorAll("article").length,
  stats: [...document.querySelectorAll("div")].filter(d => /Lineups built|Average projection|error/i.test(d.textContent||"") && d.children.length === 0).map(d => d.textContent.trim()).slice(0, 10),
  bodySnippet: document.body.innerText.slice(0, 100),
  errBox: (document.querySelector(".text-danger")?.textContent || "").slice(0, 300),
}));
console.log("AFTER CLICK: " + JSON.stringify(after, null, 2));
console.log("API CALLS (" + apiCalls.length + "):\n" + apiCalls.slice(0, 5).join("\n---\n"));
console.log("CONSOLE (" + consoleMsgs.length + "):\n" + consoleMsgs.slice(0, 6).join("\n"));
await page.screenshot({ path: "C:/Users/D/mavis-outlier/dev/live-after-build.png" });
await browser.close();
