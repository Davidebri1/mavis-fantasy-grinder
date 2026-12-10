// Stage every build for redeploy: the catalogue goes in as a static api/themes file,
// and the two builds that run an advanced-mode worker get their patched worker.
// mavis (2026-12-10).
//
//   node mavis_prepare_deploy.mjs <mirrorsRoot> <catalogue json>

import fs from "node:fs/promises";
import path from "node:path";
import { execFileSync } from "node:child_process";

const [mirrorsRoot, catalogPath] = process.argv.slice(2);
const catalog = await fs.readFile(catalogPath, "utf8");
const HL_WORKER_SRC = "C:/Users/D/Documents/collider_flutter_OCT25_HIGHLIGHT_41923/web/_worker.js";

const BUILDS = [
  { dir: "argon-6420", project: "collider-build-argon-6420", worker: false },
  { dir: "highlight-4193", project: "collider-build-highlight-4193", worker: true },
  { dir: "claude-20261020", project: "collider-build-claude-20261020", worker: true },
  { dir: "glm533", project: "collider-build-glm533", worker: false },
  { dir: "mavis-cloud", project: "collider-build-mavis-cloud", worker: false },
  { dir: "mavis-6420", project: "collider-build-mavis-6420", worker: false },
  { dir: "crouton-alpha", project: "collider-build-crouton-alpha", worker: false },
  { dir: "source-main", project: "collider-build-source-main", worker: false },
  { dir: "unified-7423", project: "collider-build-unified-7423", worker: false },
];

for (const b of BUILDS) {
  const root = path.join(mirrorsRoot, b.dir);
  await fs.mkdir(path.join(root, "api"), { recursive: true });
  await fs.writeFile(path.join(root, "api", "themes"), catalog, "utf8");
  if (b.worker) {
    execFileSync("node", [path.join(path.dirname(catalogPath), "mavis_patch_pages_worker.mjs"), HL_WORKER_SRC, catalogPath, path.join(root, "_worker.js")], { stdio: "inherit" });
  }
  const files = await fs.readdir(root);
  console.log(b.project.padEnd(32) + " staged  files=" + files.length + "  api/themes=" + catalog.length + "B  worker=" + b.worker);
}
