import { connectRelay } from "./relayclient.mjs";

const relay = connectRelay();
await relay.ready;
const tools = ["group_status", "version"];
for (const t of tools) {
  try {
    const r = await relay.call(t, { all: true });
    console.log("=== " + t + " ===");
    console.log(r.text ?? JSON.stringify(r).slice(0, 2000));
  } catch (e) {
    console.log("=== " + t + " ERROR: " + e.message);
  }
}
relay.close();
