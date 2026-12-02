// CDP client for the already-logged-in Chrome (Profile 6) on 127.0.0.1:9222.
// This Chrome has the HTTP discovery endpoints disabled, so we read
// DevToolsActivePort and open the browser WebSocket directly.
import fs from "fs";

const HOST = "127.0.0.1";

export function devToolsEndpoint() {
  const base = process.env.LOCALAPPDATA + "\\Google\\Chrome\\User Data\\DevToolsActivePort";
  const raw = fs.readFileSync(base, "utf8").split(/\r?\n/).filter(Boolean);
  return { port: Number(raw[0]), path: raw[1] };
}

export async function connect() {
  const ep = devToolsEndpoint();
  const url = "ws://" + HOST + ":" + ep.port + ep.path;
  const ws = new WebSocket(url);
  await new Promise((resolve, reject) => {
    ws.addEventListener("open", () => resolve(), { once: true });
    ws.addEventListener("error", () => reject(new Error("ws error")), { once: true });
    setTimeout(() => reject(new Error("ws open timeout")), 15000);
  });

  let id = 0;
  const pending = new Map();
  const listeners = new Map();

  ws.addEventListener("message", (ev) => {
    let msg;
    try { msg = JSON.parse(ev.data); } catch { return; }
    if (msg.id != null && pending.has(msg.id)) {
      const p = pending.get(msg.id);
      pending.delete(msg.id);
      if (msg.error) p.reject(new Error(msg.error.message + " :: " + JSON.stringify(msg.error).slice(0, 400)));
      else p.resolve(msg.result);
    } else if (msg.method) {
      const key = (msg.sessionId || "") + ":" + msg.method;
      (listeners.get(key) || []).forEach((fn) => fn(msg.params, msg.sessionId));
    }
  });

  const send = (method, params = {}, sessionId) => new Promise((resolve, reject) => {
    const mid = ++id;
    pending.set(mid, { resolve, reject });
    const payload = { id: mid, method, params };
    if (sessionId) payload.sessionId = sessionId;
    ws.send(JSON.stringify(payload));
    setTimeout(() => {
      if (pending.has(mid)) { pending.delete(mid); reject(new Error("CDP timeout: " + method)); }
    }, 120000);
  });

  const on = (key, fn) => {
    const arr = listeners.get(key) || [];
    arr.push(fn);
    listeners.set(key, arr);
  };

  return { send, on, close: () => ws.close() };
}

// Attach to an existing page target and return a session-bound helper.
export async function attachPage(cdp, urlMatch) {
  const { targetInfos } = await cdp.send("Target.getTargets");
  const pages = targetInfos.filter((t) => t.type === "page");
  let target = pages.find((t) => urlMatch && t.url.includes(urlMatch)) || pages[0];
  if (!target) throw new Error("no page targets found");
  const { sessionId } = await cdp.send("Target.attachToTarget", { targetId: target.targetId, flatten: true });
  const call = (method, params) => cdp.send(method, params, sessionId);
  const evaluate = async (expression, awaitPromise = true) => {
    const r = await call("Runtime.evaluate", { expression, awaitPromise, returnByValue: true, userGesture: true });
    if (r.exceptionDetails) throw new Error("JS error: " + JSON.stringify(r.exceptionDetails).slice(0, 500));
    return r.result ? r.result.value : undefined;
  };
  return { sessionId, target, call, evaluate };
}
