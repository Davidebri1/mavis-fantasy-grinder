import fs from 'node:fs';
import path from 'node:path';
const src = 'C:\\Users\\D\\AppData\\Local\\Google\\Chrome\\User Data\\Profile 6';
const dst = 'C:\\Users\\D\\mavis-outlier\\mavis-chrome-alias\\scratch\\Default';
const skip = new Set(['Cache','Code Cache','GPUCache','Service Worker','CacheStorage','Sessions','DawnGraphiteCache','DawnWebGPUCache','GrShaderCache','ShaderCache','GCM Store']);
fs.mkdirSync(dst, { recursive: true });
const t0 = Date.now();
await fs.promises.cp(src, dst, {
  recursive: true,
  filter: (s) => {
    const rel = path.relative(src, s);
    if (!rel) return true;
    const top = rel.split(path.sep)[0];
    return !skip.has(top);
  }
});
fs.copyFileSync('C:\\Users\\D\\AppData\\Local\\Google\\Chrome\\User Data\\Local State', 'C:\\Users\\D\\mavis-outlier\\mavis-chrome-alias\\scratch\\Local State');
console.log('copied in ms', Date.now() - t0);
