// Minimal MCP stdio client: launches chrome-devtools-mcp against an existing Chrome.
import { spawn } from "node:child_process";

export function mcpStdio(cmd, args, env = {}) {
  const child = spawn(cmd, args, {
    env: { ...process.env, ...env },
    stdio: ["pipe", "pipe", "pipe"],
    shell: true
  });
  let buf = "";
  const pending = new Map();
  let id = 0;
  let stderr = "";
  child.stderr.on("data", (c) => { stderr += c.toString(); });
  child.stdout.on("data", (chunk) => {
    buf += chunk.toString();
    for (;;) {
      const idx = buf.indexOf("\n");
      if (idx < 0) break;
      const line = buf.slice(0, idx).trim();
      buf = buf.slice(idx + 1);
      if (!line) continue;
      let msg;
      try { msg = JSON.parse(line); } catch { continue; }
      if (msg.id != null && pending.has(msg.id)) {
        const p = pending.get(msg.id);
        pending.delete(msg.id);
        if (msg.error) p.reject(new Error(msg.error.message + " :: " + JSON.stringify(msg.error).slice(0, 400)));
        else p.resolve(msg.result);
      }
    }
  });
  const call = (method, params = {}) => new Promise((resolve, reject) => {
    const mid = ++id;
    pending.set(mid, { resolve, reject });
    child.stdin.write(JSON.stringify({ jsonrpc: "2.0", id: mid, method, params }) + "\n");
    setTimeout(() => { if (pending.has(mid)) { pending.delete(mid); reject(new Error("MCP timeout: " + method)); } }, 90000);
  });
  const notify = (method, params = {}) => {
    child.stdin.write(JSON.stringify({ jsonrpc: "2.0", method, params }) + "\n");
  };
  const errText = () => stderr;
  return { child, call, notify, errText };
}

export async function connectTools(mcp) {
  const init = await mcp.call("initialize", {
    protocolVersion: "2024-11-05",
    capabilities: {},
    clientInfo: { name: "mavis", version: "1.0" }
  });
  mcp.notify("notifications/initialized", {});
  return init;
}
