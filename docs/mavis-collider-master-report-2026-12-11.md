# mavis-collider-master-report - 2026-12-11 (v2)

**Live page (same URL):** https://mavis-collider-master-report.pages.dev/
Cloudflare Pages project `mavis-collider-master-report`, production branch main.

## The answer (v2 - judged on the captures, not on administration)

**Master project:** repository `Davidebri1/collider-flutter-claude`, branch
`feat/home-consensus-voting-20261210` - score 68/100.
**Working copy on this machine:** `C:\Users\D\Documents\collider_flutter_ARGON_8474`

Why:
- The consensus voting UI, the comparison screen and the settings popup exist in **no other
  tree and on no other branch** on this machine: `lib/features/home/home_vote_columns.dart`,
  `lib/features/consensus/consensus_comparison_screen.dart`,
  `lib/features/settings/settings_popup.dart` are on that branch only.
- That branch is 66 commits ahead of the repository's default branch
  (`session-8473-argon-high` @ `d7358c8`). No default branch anywhere on this machine
  carries the voting UI.
- `collider_flutter_ARGON_8474` holds the branch locally, is clean (0 uncommitted files),
  is the most complete copy of the repository (143 lib files against 106-118 in the
  siblings), and its checked-out commit (`4923079`) is 7 commits from the voting branch.

Still to do on the master:
1. Merge `feat/home-consensus-voting-20261210` into `session-8473-argon-high`.
2. Fix the duplicated paragraph on the consensus card in that build.
3. Port the unified tree's consensus sheet + mode switch, and the labelled tab bar from the
   `glm533` build, into the master.

## The scoring rule (v2)

Four parts, 25 points each, read **only** from what is visible in the 405x780 capture:
design against Apple's Human Interface Guidelines, aesthetics, integration, completeness.
A live URL answering, a local run, a test count and commit recency carry **no points**.
Four projects have no deployed build, so they carry no capture and are not scored and not
penalised: `collider COS gauntlet`, `collider_commandcode`,
`collider_flutter__COS_release_20260929`, and the v8.5 trees `Collider` /
`Collider Proper` (no Flutter source).

Best screen: `collider_unified_7423` @ `feature/mavis-memex-dropin` - 80/100 - the only
capture with a mode switch (3/5-3D Map | Side-by-Side) and a Split rail. It has **no
remote**, so it is a local workspace and cannot be the shared master; treat it as the
design reference.

## The collider-source-Mimo folder - evidence, not a verdict

- remote: `https://github.com/Davidebri1/collider-source.git` - the same upstream the live
  build `collider-build-source-main` is deployed from (deployment made from `902ed44`,
  2026-12-10 22:54, an hour before this report).
- default branch: `origin/main` @ `1ad6a2c`, 2026-12-10 22:56.
- the folder is checked out on `feature/mavis-memex-dropin` @ `3a4aadd`
  (2026-12-10 11:54): **175 commits behind** origin/main, 8 ahead; clean; memex on disk;
  108 lib files.
- its own main branch: `origin/collider-source-mimo/main` @ `8cc4bc7` - a different branch
  from origin/main; carries the memex drop-in (1097 files under `third_party/memex`) and
  the restored Gemini OAuth source.
- In plain words: **a stale working copy of a live upstream**. The upstream is live and
  moving; this folder did not follow it.
- other local folders of the same repository: `collider-source_v9_2_0` (149 behind, 30
  uncommitted files), `.mavis-review/source-main` (22 behind / 1 ahead, 146 lib files,
  clean, but a review clone), the cloud-workspace clone
  `mavis-flutter-app-cloud-workspace-2026-12-07\mavis` (its own origin/main @ `b0301e6`,
  159 lib files, no memex), `collider-source-main` (no git at all, 85 lib files).
- on the screens: the collider-source project scores 53/100 - its build shows the market's
  model picker over a blurred wallscape, with no consensus surface on screen.

## Unchanged from v1

Table 2 (the 2026-12-10 ledger: 292 distinct commits, 259 branch records, 14 hosted builds)
and Table 3 (90 commits / 70 branches pushed / 10 merges / 126 not merged) are as published
on 2026-12-11 and were not touched in v2.

## Scope

Read-only against every Collider tree: nothing was changed, merged or deployed in any
Collider project. The only thing published is this report.

## Files

- `mavis-collider-master-report/page/` - the published page (index.html, app.js, data.js,
  branches.js, conflicts.js, shots/ = 13 phone captures at 405 px wide).
- `mavis-collider-master-report/shots/` - the raw 810x1560 PNG captures (untracked, 13 MB).
- `mavis-collider-master-report/qa/` - verification screenshots.
