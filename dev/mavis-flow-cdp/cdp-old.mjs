// Minimal CDP client for the already-logged-in Chrome (Profile 6) on 127.0.0.1:9222
import fs from "fs";
import net from "net";

const PORT = 9222;
const HOST = "127.0.0.1";

function readDevToolsPort() {
  const base = process.env.LOCALAPPDATA + "\\Google\\Chrome\\User Data\\DevToolsActivePort";
  const raw = fs.readFileSync(base, "utf8").split(/\r?\n/).filter(Boolean);
  return { port: parseInt(raw[0], 10), path: raw[1] };
}

export async function connect() {
  const { path } = readDevToolsPort();
  const url = "ws://" + HOST + ":" + PORT + path;
  const ws = new WebSocket(url);
  await new Promise((res, rej) => {
    ws.addEventListener("open", () => res(), { once: true });
    ws.addEventListener("error", (e) => rej(new Error("ws error: " + (e.message || "unknown"))), { once: true });
    setTimeout(() => rej(new Error("ws open timeout")), 15000);
  });
  let id = 0;
  const pending = new Map();
  const listeners = new Map();
  ws.addEventListener("message", (ev) => {
    const msg = JSON.parse(ev.data);
    if (msg.id && pending.has(msg.id)) {
      const { resolve, reject } = pending.get(msg.id);
      pending.delete(msg.id);
      if (msg.error) reject(new Error(msg.error.message + " :: " + JSON.stringify(msg.error).slice(0, 300)));
      else resolve(msg.result);
    } else if (msg.method) {
      const key = msg.sessionId ? msg.sessionId + ":" + msg.method : msg.method;
      const arr = listeners.get(key) || [];
      arr.forEach((fn) => fn(msg.params));
    }
  });
  const send = (method, params = {}, sessionId) => new Promise((resolve, reject) => {
    const mid = ++id;
    pending.set(mid, { resolve, reject });
    const payload = { id: mid, method, params };
    if (sessionId) payload.sessionId = sessionId;
    ws.send(JSON.stringify(payload));
    setTimeout(() => { if (pending.has(mid)) { pending.delete(mid); reject(new Error("CDP timeout: " + method)); } }, 60000);
  });
  return { send, on: (key, fn) => { const a = listeners.get(key) || []; a.push(fn); listeners.set(key, a); }, close: () => ws.close() };
}

if (import.meta.url === "file://" + process.argv[1].replace(/\\\\/g, "/")) {
  const c = await connect();
  const v = await c.send("Target.getTargets");
  console.log(JSON.stringify(v.targetInfos.map(t => ({ type: t.type, title: t.title, url: t.url.slice(0,110), targetId: t.targetId })), null, 2));
  c.close();
}
