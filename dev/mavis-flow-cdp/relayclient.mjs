// Client for the MiniMax Code Chrome extension bridge (named pipe -> local relay).
// Protocol (from relay.mjs): newline-JSON over the pipe.
//   -> {"type":"auth","token":"<token from run/browser.json>"}
//   -> {"type":"call","id":"<id>","tool":"<tool>","args":{}}
//   <- {"id":"<id>","ok":true,"result":{"text":"..."}}
import net from "node:net";
import fs from "node:fs";
import path from "node:path";

const BASE = process.env.LOCALAPPDATA + "\\mcode-browser";
const pipeId = fs.readFileSync(path.join(BASE, "run", "pipe-id"), "utf8").trim();
const token = JSON.parse(fs.readFileSync(path.join(BASE, "run", "browser.json"), "utf8")).token;
const PIPE = "\\\\.\\pipe\\mcode-browser-" + pipeId;

export function connectRelay() {
  const sock = net.connect(PIPE);
  const pending = new Map();
  let buf = "";
  sock.on("data", (c) => {
    buf += c.toString("utf8");
    for (;;) {
      const i = buf.indexOf("\n");
      if (i < 0) break;
      const line = buf.slice(0, i).trim();
      buf = buf.slice(i + 1);
      if (!line) continue;
      let msg;
      try { msg = JSON.parse(line); } catch { continue; }
      if (msg.type === "auth-ok") { console.error("relay: auth-ok"); continue; }
      const p = pending.get(msg.id);
      if (!p) continue;
      pending.delete(msg.id);
      if (!msg.ok) p.reject(new Error(String(msg.error).slice(0, 500)));
      else p.resolve(msg.result);
    }
  });
  const call = (tool, args = {}) => new Promise((resolve, reject) => {
    const id = "c" + Math.random().toString(36).slice(2, 10);
    pending.set(id, { resolve, reject });
    sock.write(JSON.stringify({ type: "call", id, tool, args }) + "\n");
    setTimeout(() => { if (pending.has(id)) { pending.delete(id); reject(new Error("relay timeout: " + tool)); } }, 60000);
  });
  return {
    ready: new Promise((res) => {
      sock.on("connect", () => { sock.write(JSON.stringify({ type: "auth", token }) + "\n"); res(); });
    }),
    call,
    close: () => sock.end()
  };
}
