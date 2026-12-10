/**
 * Delivery evidence: the live app on the deployed site.
 *
 * Runs headed (DraftKings refuses headless clients), waits for the live
 * DraftKings slate, and captures the screens that matter: the live slate
 * with the real pool and real DraftKings prices, the stack panel with a
 * stack in force, and the portfolio the optimizer built around that stack.
 * It also reports what each sport shows on screen.
 *
 * Usage: node scripts/mavis-live-shots.mjs [url] [outDir]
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

const BASE = process.argv[2] ?? "https://outlier-dfs-optimizer.pages.dev";
const DIR = process.argv[3] ?? "C:/Users/D/mavis-outlier/docs/shots";

const browser = await chromium.launch({ executablePath: findChromium(), headless: false });
const ctx = await browser.newContext({ viewport: { width: 1600, height: 1000 } });
const page = await ctx.newPage();
const errors = [];
page.on("console", (m) => { if (m.type() === "error") errors.push(m.text().slice(0, 160)); });
page.on("pageerror", (e) => errors.push("pageerror: " + String(e).slice(0, 160)));

const PROBE = () => {
  const visible = (el) => el.offsetParent !== null;
  const lines = document.body.innerText.split("\n").map((l) => l.trim()).filter(Boolean);
  const rows = [...document.querySelectorAll("tbody tr")].filter(visible);
  return {
    statusLines: lines.filter((l) => /Live DraftKings slate|Live from ESPN|unavailable|No live slate|Pulling the live|Waiting for the slate/.test(l)),
    visibleRows: rows.length,
    firstRows: rows.slice(0, 6).map((r) => r.innerText.split("\t").map((c) => c.trim()).filter(Boolean).slice(0, 5).join(" | ")),
    claimsSample: /sample roster|bundled sample|older draftkings slate/i.test(document.body.innerText),
  };
};

// ── The live slate and the pool with real DraftKings prices ───────────
await page.goto(BASE + "/#/nfl", { waitUntil: "domcontentloaded", timeout: 90000 });
await page
  .waitForFunction(() => /Live DraftKings slate/.test(document.body.innerText), null, { timeout: 120000 })
  .catch(() => console.error("!! live slate never appeared"));
await page.getByRole("tab", { name: "Player pool" }).click();
await page.waitForTimeout(3000);

const pool = await page.evaluate(PROBE);
console.log("NFL STATUS  : " + pool.statusLines.join(" || "));
console.log("NFL POOL    : " + pool.visibleRows + " visible rows");
console.log("NFL SAMPLE  : " + pool.claimsSample);
console.log("NFL TOP ROWS:\n  " + pool.firstRows.join("\n  "));
await page.screenshot({ path: DIR + "/mavis-outlier-live-slate.png" });

// ── A stack in force ──────────────────────────────────────────────────
await page.getByRole("tab", { name: "Stacks" }).click();
await page.waitForTimeout(2500);
const useButtons = page.locator('button[aria-label^="Use stack"]');
const stackLabel = (await useButtons.first().getAttribute("aria-label")) ?? "";
await useButtons.first().click();
await page.waitForTimeout(30000);
await page.screenshot({ path: DIR + "/mavis-outlier-stack-in-force.png" });
console.log("STACK USED  : " + stackLabel.replace("Use stack ", ""));

// ── The portfolio built around it ─────────────────────────────────────
await page.getByRole("tab", { name: /Lineups/i }).click();
await page.waitForTimeout(4000);
await page.screenshot({ path: DIR + "/mavis-outlier-lineups.png" });
const built = await page.evaluate(() => {
  const text = document.body.innerText;
  return {
    stat: text.split("\n").find((l) => /Lineups built|Average projection/.test(l)) ?? "",
    visibleCards: [...document.querySelectorAll("article")].filter((a) => a.offsetParent !== null).length,
  };
});
console.log("PORTFOLIO   : " + built.stat + " — " + built.visibleCards + " lineup cards");

// ── Every sport, as it really stands ──────────────────────────────────
for (const sport of ["nba", "mma", "golf"]) {
  await page.goto(BASE + "/#/" + sport, { waitUntil: "domcontentloaded", timeout: 90000 });
  await page.waitForTimeout(15000);
  await page.getByRole("tab", { name: "Player pool" }).click();
  await page.waitForTimeout(2000);
  const info = await page.evaluate(PROBE);
  console.log(sport.toUpperCase() + " STATUS : " + info.statusLines.join(" || "));
  console.log(sport.toUpperCase() + " ROWS   : " + info.visibleRows + "  claims-sample=" + info.claimsSample);
  await page.screenshot({ path: DIR + "/mavis-outlier-" + sport + "-live.png" });
}

console.log("CONSOLE ERR : " + errors.length + (errors.length ? " -> " + errors.slice(0, 3).join(" | ") : ""));
await browser.close();
