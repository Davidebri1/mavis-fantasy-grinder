// Walk every Flow library view (rail entries) and enumerate the media tiles in each.
import { connectRelay } from "./relayclient.mjs";
import fs from "node:fs";

const tabId = Number(process.argv[2]);
const expr = fs.readFileSync(new URL("./expr-tiles.js", import.meta.url), "utf8");
const relay = connectRelay();
await relay.ready;

const txt = async (tool, args) => {
  const r = await relay.call(tool, args);
  return r.text ?? "";
};

// 1) Read the rail labels
const railRaw = await txt("evaluate", {
  tabId,
  maxChars: 8000,
  expression: `(() => {
    const nav = document.querySelector("[role='navigation']");
    if (!nav) return { rail: [] };
    const out = [];
    for (const el of nav.querySelectorAll("a,button,[role='button'],[role='listitem'],.mat-mdc-list-item,li")) {
      const t = (el.innerText || "").replace(/\s+/g, " ").trim();
      if (t && t.length < 90) out.push(t);
    }
    return { rail: Array.from(new Set(out)) };
  })()`
});
const rail = JSON.parse(railRaw).rail;
console.log("RAIL:", JSON.stringify(rail, null, 1));

// 2) For each rail entry, click it and enumerate tiles
const results = {};
for (const label of rail) {
  try {
    const loc = await txt("locate", { tabId, query: label, limit: 3 });
    const refMatch = loc.match(/\[(e\d+)\]/);
    if (!refMatch) { results[label] = "NO_REF"; continue; }
    await txt("click", { tabId, ref: refMatch[1], force: true });
    await new Promise((r) => setTimeout(r, 1200));
    const raw = await txt("evaluate", { tabId, maxChars: 20000, expression: expr });
    const parsed = JSON.parse(raw);
    results[label] = parsed;
    console.log("\n### " + label + " -> " + parsed.count + " tiles");
    for (const t of parsed.tiles) console.log("   " + t.k + "  " + t.n + "   [" + t.d + "]  " + JSON.stringify(t.a));
  } catch (e) {
    console.log("\n### " + label + " ERROR " + e.message);
    results[label] = "ERR " + e.message;
  }
}
fs.writeFileSync(new URL("./tiles.json", import.meta.url), JSON.stringify(results, null, 1));
relay.close();
