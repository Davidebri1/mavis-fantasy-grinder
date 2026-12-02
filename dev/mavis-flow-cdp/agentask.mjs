// Send a work order to the Flow Agent and wait for it to finish.
import { connectRelay } from "./relayclient.mjs";
import fs from "node:fs";

const tabId = Number(process.argv[2]);
const promptFile = process.argv[3];
const waitSec = Number(process.argv[4] || 60);
const text = fs.readFileSync(promptFile, "utf8");

const relay = connectRelay();
await relay.ready;
const txt = async (tool, args) => {
  const r = await relay.call(tool, args);
  return r.text ?? "";
};

// 1) Open the agent panel
await txt("goto", { tabId, url: "https://flow.google.com/u/0/project/d2402eb2-b5dd-437f-b906-7fb64674421c" });
await new Promise((r) => setTimeout(r, 4000));
let loc = await txt("locate", { tabId, query: "Flow Agent", limit: 4 });
let ref = (loc.match(/\[(e\d+)\]/) || [])[1];
console.log("agent button ref:", ref, "|", loc.slice(0, 120).replace(/\n/g, " "));
if (ref) { await txt("click", { tabId, ref, force: true }); await new Promise((r) => setTimeout(r, 1500)); }

// 2) Locate the agent prompt field
loc = await txt("locate", { tabId, query: "Describe your goal", limit: 4 });
ref = (loc.match(/\[(e\d+)\]/) || [])[1];
console.log("prompt ref:", ref, "|", loc.slice(0, 160).replace(/\n/g, " "));
if (!ref) { console.log("NO PROMPT FIELD"); relay.close(); process.exit(1); }

// 3) Type the work order
await txt("type", { tabId, ref, text });
await new Promise((r) => setTimeout(r, 800));

// 4) Find the send button (now enabled) and click it
const snap = await txt("snapshot", { tabId, filter: "interactive", maxChars: 7000 });
console.log("--- SNAPSHOT TAIL ---");
console.log(snap.slice(-2500));
const sendCandidates = [...snap.matchAll(/\[(e\d+)\] button "([^"]{0,40})"[^\n]*/g)]
  .filter((m) => /send|arrow|submit|generate|run/i.test(m[2]))
  .map((m) => ({ ref: m[1], label: m[2] }));
console.log("SEND CANDIDATES:", JSON.stringify(sendCandidates));
if (sendCandidates.length) {
  await txt("click", { tabId, ref: sendCandidates[0].ref, force: true });
  console.log("clicked send:", sendCandidates[0].label);
} else {
  console.log("NO SEND BUTTON - falling back to Enter");
  await txt("press_key", { tabId, keys: "Enter" });
}

// 5) Wait for the agent to work
console.log("waiting", waitSec, "s ...");
await new Promise((r) => setTimeout(r, waitSec * 1000));
const final = await txt("evaluate", {
  tabId,
  maxChars: 30000,
  expression: `(() => {
    const body = (document.body.innerText || "");
    const rp = document.querySelector(".right-panel, [class*='right-panel'], [class*='agent'], [class*='chat']");
    return {
      url: location.href,
      len: body.length,
      panel: rp ? (rp.innerText || "").replace(/\\s+/g, " ").slice(0, 6000) : null,
      tail: body.replace(/\\s+/g, " ").slice(-6000)
    };
  })()`
});
console.log("--- AGENT OUTPUT ---");
console.log(final);
relay.close();
