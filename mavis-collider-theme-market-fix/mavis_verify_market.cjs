// Open a build's premium market at phone width, take the picture, and prove what the
// network actually delivered: the catalogue, and the wallpaper files behind it.
// mavis (2026-12-10). The app draws on a canvas, so the picture is the proof; the network log
// is the evidence that the wallpapers came back, at their own size, and were not resized.
//
//   node mavis_verify_market.cjs <targets.json> <shotsDir> <logFile>

const fs = require("node:fs");
const path = require("node:path");
const { chromium } = require("playwright");

const EXE = "C:/Users/D/AppData/Local/ms-playwright/chromium-1234/chrome-win64/chrome.exe";
const [targetsPath, shotsDir, logFile] = process.argv.slice(2);
const targets = JSON.parse(fs.readFileSync(targetsPath, "utf8"));
fs.mkdirSync(shotsDir, { recursive: true });

(async () => {
  const browser = await chromium.launch({
    executablePath: EXE,
    args: ["--no-sandbox", "--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"],
  });
  const results = [];
  for (const t of targets) {
    const ctx = await browser.newContext({ viewport: { width: 405, height: 874 }, deviceScaleFactor: 2, isMobile: true, hasTouch: true });
    const page = await ctx.newPage();
    const net = { themes: null, media: [], failed: [], errors: [] };
    page.on("response", (r) => {
      const u = r.url();
      if (u.includes("/api/themes")) net.themes = { status: r.status(), type: r.headers()["content-type"] || "", bytes: Number(r.headers()["content-length"] || 0) };
      else if (u.includes("collider-media.ebridavid.workers.dev")) net.media.push({ url: u.replace(/^https:\/\/collider-media[^/]+/, ""), status: r.status(), type: r.headers()["content-type"] || "", bytes: Number(r.headers()["content-length"] || 0) });
    });
    page.on("requestfailed", (r) => net.failed.push(r.url() + " :: " + (r.failure() && r.failure().errorText)));
    page.on("pageerror", (e) => net.errors.push(String(e.message).slice(0, 200)));
    try {
      await page.goto(t.url + (t.query || "?drawer=premium"), { waitUntil: "domcontentloaded", timeout: 90000 });
      await page.waitForTimeout(t.wait || 20000);
    } catch (e) {
      net.errors.push("goto: " + String(e.message).slice(0, 160));
    }
    const shot = path.join(shotsDir, t.name + ".png");
    await page.screenshot({ path: shot });
    const mediaOk = net.media.filter((m) => m.status === 200 || m.status === 206);
    results.push({
      name: t.name, url: t.url, shot,
      themes: net.themes,
      mediaRequests: net.media.length, mediaOk: mediaOk.length,
      media: net.media.slice(0, 12),
      failed: net.failed.slice(0, 8), errors: net.errors.slice(0, 5),
    });
    console.log(t.name.padEnd(18) + " themes=" + JSON.stringify(net.themes) + "  media=" + net.media.length + " ok=" + mediaOk.length + "  failed=" + net.failed.length);
    await ctx.close();
  }
  await browser.close();
  fs.writeFileSync(logFile, JSON.stringify(results, null, 2));
})();
