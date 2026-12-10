import { mcpStdio, connectTools } from "./mcpclient.mjs";

const mode = process.argv[2] || "--autoConnect";
const args = ["-y", "chrome-devtools-mcp@1.8.0", "--no-usage-statistics"];
if (mode === "--autoConnect") args.push("--autoConnect");
if (mode === "--browserUrl") args.push("--browserUrl", "http://127.0.0.1:9222");

const mcp = mcpStdio("npx", args);
try {
  const init = await connectTools(mcp);
  console.log("INIT OK:", JSON.stringify(init).slice(0, 400));
  const tools = await mcp.call("tools/list", {});
  console.log("TOOLS:", (tools.tools || []).map((t) => t.name).join(", ").slice(0, 900));
  const pages = await mcp.call("tools/call", { name: "list_pages", arguments: {} });
  console.log("PAGES:", JSON.stringify(pages).slice(0, 2000));
} catch (e) {
  console.log("ERROR:", e.message);
  console.log("STDERR:", mcp.errText().slice(0, 2500));
} finally {
  mcp.child.kill();
}
