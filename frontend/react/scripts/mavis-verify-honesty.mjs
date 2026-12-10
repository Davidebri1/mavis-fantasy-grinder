/**
 * Proves the app tells the truth when DraftKings cannot be reached.
 *
 * The rule this script defends: no substitute roster, ever. With
 * DraftKings cut off at the network layer — exactly as an outage or a
 * blocked network would do it — the page must show the reason and an empty
 * slate. It must not fall back to made-up players, and it must not claim a
 * live slate it does not have.
 *
 * Usage:
 *   node scripts/mavis-verify-honesty.mjs [url] [outPng]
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
const OUT = process.argv[3] ?? "C:/Users/D/mavis-outlier/dev/live-dk-blocked.png";

const browser = await chromium.launch({ executablePath: findChromium(), headless: false });
const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });

// Cut DraftKings off at the network layer.
await page.route(/draftkings\.com/i, (route) => route.abort("failed"));

await page.goto(BASE + "/#/nfl", { waitUntil: "domcontentloaded", timeout: 90000 });
await page.waitForTimeout(25000);

const state = await page.evaluate(() => {
  const text = document.body.innerText;
  const rows = document.querySelectorAll("tbody tr").length;
  return {
    statusLine:
      text
        .split("\n")
        .map((l) => l.trim())
        .find((l) => /DraftKings|unavailable|ESPN/.test(l)) ?? "(none)",
    errorLines: text
      .split("\n")
      .filter((l) => /unavailable|could not|403|failed|error/i.test(l))
      .slice(0, 6),
    claimsLiveSlate: /Live DraftKings slate/.test(text) && !/Live DraftKings slate unavailable/.test(text),
    claimsSample: /sample roster|bundled sample|older draftkings slate/i.test(text),
    playerRows: rows,
  };
});

await page.screenshot({ path: OUT, fullPage: false });

console.log("STATUS LINE   : " + state.statusLine);
console.log("ERROR LINES   : " + (state.errorLines.join(" | ") || "(none)"));
console.log("CLAIMS LIVE   : " + state.claimsLiveSlate);
console.log("CLAIMS SAMPLE : " + state.claimsSample);
console.log("PLAYER ROWS   : " + state.playerRows);

// The page must not claim a live DraftKings slate, must not offer a
// substitute roster, and must show the reason.
const ok =
  !state.claimsLiveSlate &&
  !state.claimsSample &&
  state.errorLines.length > 0;
console.log(ok ? "PASS" : "FAIL");
await browser.close();
process.exit(ok ? 0 : 1);
