// Run a sequence of relay tool calls in order and print labelled results.
// Usage: node flowseq.mjs <stepsJsonFile>
// stepsJsonFile: [{ "label": "...", "tool": "...", "args": {...} }]
// For evaluate steps, "exprFile" loads the expression from a file (avoids shell/JSON escaping).
import { connectRelay } from "./relayclient.mjs";
import fs from "node:fs";
import path from "node:path";

const steps = JSON.parse(fs.readFileSync(process.argv[2], "utf8"));
const relay = connectRelay();
await relay.ready;
for (const s of steps) {
  process.stdout.write("\n===== " + (s.label || s.tool) + " =====\n");
  const args = { ...(s.args || {}) };
  if (s.exprFile) {
    args.expression = fs.readFileSync(path.join(path.dirname(process.argv[2]), s.exprFile), "utf8");
  }
  try {
    const r = await relay.call(s.tool, args);
    process.stdout.write((r.text ?? JSON.stringify(r)) + "\n");
  } catch (e) {
    process.stdout.write("ERROR: " + e.message + "\n");
  }
}
relay.close();
