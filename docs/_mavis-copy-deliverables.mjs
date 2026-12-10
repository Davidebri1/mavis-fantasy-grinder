
import fs from 'node:fs';
const S = 'C:/Users/D/.minimax/bunny/spaces/Agent-training-and-certification-d69c0293-72ea-442c-8527-19cb2d3a2edb/';
const D = 'C:/Users/D/mavis-outlier/docs/';
const pairs = [
  ['AGENT-ORGANISATION-REPORT.md', 'mavis-agent-organisation-report.md'],
  ['ROLES-TABLE.md', 'mavis-agent-roles-table.md'],
];
for (const [a, b] of pairs) {
  fs.writeFileSync(D + b, fs.readFileSync(S + a));
  console.log('copied', a, '->', D + b, fs.statSync(D + b).size, 'bytes');
}
