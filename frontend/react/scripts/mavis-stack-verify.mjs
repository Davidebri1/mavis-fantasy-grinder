/**
 * End-to-end proof that stacks work on live data.
 *
 * DraftKings answers real browsers and refuses headless and datacenter
 * clients, so this runs headed: it loads the deployed site, lets the page
 * pull the live DraftKings slate itself, picks a stack from the panel, and
 * then checks the solver output against the rule that was asked for.
 *
 * The check is on the wire, not on the screen: the optimize request carries
 * the rule and the roster, the response carries the lineups, and every
 * lineup is counted against the rule here. If the stack is enforced server
 * side, every lineup holds the minimum and stays under the maximum.
 *
 * Usage:
 *   node scripts/mavis-stack-verify.mjs [url] [sport] [outPng]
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
const SPORT = process.argv[3] ?? "nfl";
const OUT = process.argv[4] ?? "C:/Users/D/mavis-outlier/dev/live-stack-verify.png";

const browser = await chromium.launch({ executablePath: findChromium(), headless: false });
const ctx = await browser.newContext({ viewport: { width: 1600, height: 1000 } });
const page = await ctx.newPage();

const consoleErrors = [];
const dkResponses = [];
const optimizeRequests = [];
const optimizeResponses = [];

page.on("console", (m) => {
  if (m.type() === "error") consoleErrors.push(m.text().slice(0, 200));
});
page.on("pageerror", (e) => consoleErrors.push("pageerror: " + String(e).slice(0, 200)));
page.on("response", (r) => {
  const u = r.url();
  if (u.includes("draftkings")) dkResponses.push(r.status() + " " + u.slice(0, 90));
});
page.on("request", (r) => {
  if (r.url().includes("/api/optimize/")) optimizeRequests.push(r.postData() ?? "");
});
page.on("response", async (r) => {
  if (!r.url().includes("/api/optimize/")) return;
  try {
    optimizeResponses.push({ status: r.status(), body: await r.json() });
  } catch {
    optimizeResponses.push({ status: r.status(), body: null });
  }
});

await page.goto(BASE + "/#/" + SPORT, { waitUntil: "domcontentloaded", timeout: 90000 });

// The slate has to arrive from DraftKings before any of this means anything.
await page
  .waitForFunction(() => /Live DraftKings slate/.test(document.body.innerText), null, { timeout: 120000 })
  .catch(() => console.error("!! the live DraftKings slate never appeared"));

const statusLine = await page.evaluate(() => {
  const lines = document.body.innerText.split("\n").map((l) => l.trim()).filter(Boolean);
  return (
    lines.find((l) => /Live DraftKings slate|unavailable|Live from ESPN/.test(l)) ??
    "(no status line)"
  );
});
console.log("STATUS LINE : " + statusLine);
console.log("DK REQUESTS : " + dkResponses.length + " -> " + dkResponses.slice(0, 4).join(" | "));

// The stacks panel.
await page.getByRole("tab", { name: "Stacks" }).click();
await page.waitForTimeout(2000);

const useButtons = page.locator('button[aria-label^="Use stack"]');
const stackCount = await useButtons.count();
console.log("STACK CARDS : " + stackCount);
if (stackCount === 0) {
  console.log("FAIL: no stacks were proposed from the live slate");
  await page.screenshot({ path: OUT });
  await browser.close();
  process.exit(1);
}

const stackName = (await useButtons.first().getAttribute("aria-label")) ?? "";
console.log("PICKING     : " + stackName.replace("Use stack ", ""));

// Picking a stack writes the rule and rebuilds straight away.
await useButtons.first().click();
await page.waitForTimeout(30000);

await page.screenshot({ path: OUT });

const req = optimizeRequests.length
  ? JSON.parse(optimizeRequests[optimizeRequests.length - 1])
  : null;
const res = optimizeResponses.length
  ? optimizeResponses[optimizeResponses.length - 1]
  : null;

const rules = req?.settings?.stack_rules ?? [];
console.log("RULE SENT   : " + JSON.stringify(rules));
console.log("OPTIMIZE    : status " + (res?.status ?? "none") + ", lineups " + (res?.body?.lineups?.length ?? 0));

const players = new Map((req?.players ?? []).map((p) => [p.id, p]));
const lineups = res?.body?.lineups ?? [];

let violations = 0;
const counts = [];
for (const rule of rules) {
  for (const lineup of lineups) {
    const inGroup = lineup.assignments.filter((a) => {
      const p = players.get(a.player_id);
      if (!p) return false;
      return rule.scope === "team" ? p.team === rule.id : p.correlation_group === rule.id;
    }).length;
    counts.push(inGroup);
    if (inGroup < rule.min || inGroup > rule.max) violations += 1;
  }
}

console.log("GROUP COUNTS: " + (counts.length ? counts.join(", ") : "(no lineups to check)"));
console.log("VIOLATIONS  : " + violations);
console.log("CONSOLE ERR : " + consoleErrors.length + (consoleErrors.length ? " -> " + consoleErrors.slice(0, 4).join(" | ") : ""));

const ok =
  rules.length > 0 &&
  lineups.length > 0 &&
  violations === 0 &&
  consoleErrors.length === 0;
console.log(ok ? "PASS" : "FAIL");
await browser.close();
process.exit(ok ? 0 : 1);
