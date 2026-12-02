// Flow driver: talks to the MiniMax Code Chrome extension over the local relay pipe.
// Usage: node flow.mjs <tool> [argsJsonFile]
// Reads args from a file to avoid shell quoting problems on Windows.
import { connectRelay } from "./relayclient.mjs";
import fs from "node:fs";

const tool = process.argv[2];
const argFile = process.argv[3];
const args = argFile ? JSON.parse(fs.readFileSync(argFile, "utf8")) : {};

const relay = connectRelay();
await relay.ready;
try {
  const r = await relay.call(tool, args);
  process.stdout.write(r.text ?? JSON.stringify(r, null, 2));
} catch (e) {
  process.stdout.write("ERROR: " + e.message);
}
relay.close();
