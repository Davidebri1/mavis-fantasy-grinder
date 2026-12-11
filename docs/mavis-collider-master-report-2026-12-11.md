# mavis-collider-master-report - 2026-12-11

**Live page:** https://mavis-collider-master-report.pages.dev/
(Cloudflare Pages project `mavis-collider-master-report`, branch main, deployment 1e58a0b8)

**Recommendation:** `C:\Users\D\Documents\collider-source-Mimo` (upstream
`Davidebri1/collider-source.git`) is the master project - 86.0 / 100.
Its default branch `origin/main` is at `1ad6a2c` (2026-12-10 22:56), the newest work
of the day, and the live build `collider-build-source-main` was deployed from its
neighbour `902ed44` (22:54).

## Still missing on the master
- Home + Consensus voting redesign + settings popup (`beef011`) - not merged into any
  default branch on this machine; it sits on `feat/home-consensus-voting-20261210`
  and is deployed at https://collider-build-home-consensus-vote.pages.dev/
- memex drop-in - merged into this tree's own main branch
  (`origin/collider-source-mimo/main` @ `8cc4bc7`, 1097 files under `third_party/memex`),
  not yet into `origin/main`. The upstream's `main` has it (1098 files).

## The four numbers (from docs/mavis-git-closeout-table.csv + git history)
| number | what it counts | how it is reached |
|---|---|---|
| 90 | commits on 2026-12-10 | 70 ids in the sweep + final-commit logs, +18 named only in the table, +2 local-only = 88 + 2 |
| 70 | branches pushed and in sync | the 70 table rows whose state is "pushed, in sync with remote" |
| 10 | merges | union of 9 "merged" in the merge log and 9 "merged = yes" rows in the table = 10 distinct repo::branch pairs |
| 126 | pushed but not merged | 109 branch-vs-default conflicts + 17 "remote default not merged in" |

## Scope of this work
Read-only. No project was changed, nothing was merged, no Collider build was deployed.
The only thing published is this report (new Pages project).

Files: `mavis-collider-master-report/page/` (published) -
`index.html`, `app.js`, `data.js`, `branches.js`, `conflicts.js`, `shots/` (13 phone captures).
Raw 810x1560 PNG captures live in `mavis-collider-master-report/shots/` (untracked, 13 MB).
Verification screenshots: `mavis-collider-master-report/qa/`.
