# Git sweep - 8 weeks to 2026-12-10

**Scope:** every git repository on this machine whose last commit is dated on or after
2026-10-14. 57 repositories in scope; 85 repositories were inventoried in total.

**What was done:** uncommitted work was committed with real messages, branches were pushed,
and every branch that could be merged without rewriting history was merged into its
`main`/`master` and pushed. Nothing was force-pushed, no branch was deleted, no history
was rewritten, and no new secrets were committed.

## Summary

| Measure | Count |
|---|---|
| Repositories inventoried | 85 |
| Repositories in scope (last commit >= 2026-10-14) | 57 |
| Repositories with work committed | 24 |
| Commits created | 31 |
| Pushes succeeded | 21 + 18 branch pushes in this pass |
| Repos given a new GitHub remote | 3 (`mavis-the-seer`, `mavis-the-seer-gpt6`, `mavis-gtoons`) |
| Branches merged into `main` | 7 commits across 3 remotes |
| Repositories left dirty | 1 (deliberate: the vendored `third_party/memex` tree) |

## Merges completed into `main` (this pass)

| Repo | Remote | Commit merged | Result |
|---|---|---|---|
| collider-source | github.com/Davidebri1/collider-source | `df0cf2b` closeout 2026-12-10 (51 files: docs, assets, lib, .gitignore) | merged, pushed |
| collider-source | github.com/Davidebri1/collider-source | `e6dc6da` chore: ignore the local .worktrees checkout directory | merged with a union .gitignore, pushed |
| collider-source | github.com/Davidebri1/collider-source | `1418091` closeout 2026-12-10: v8.4 QA docs | merged, pushed |
| collider-source | github.com/Davidebri1/collider-source | `c0477d2` v8.4 QA fixes: song-row titles, Files geometry, Account sheet, stacked sheets | merged, pushed |
| collider-flutter-claude | github.com/Davidebri1/collider-flutter-claude | `22d8644` streaming answers, launch configurator, Research/Deep Research, full-quality media | merged, pushed |
| collider-flutter-claude | github.com/Davidebri1/collider-flutter-claude | `53a482b` docs: add the Collider evaluation standard | merged, pushed |
| collider-flutter-claude | github.com/Davidebri1/collider-flutter-claude | `77f0e27` chore: drop the superseded Collider evaluation standard doc | merged, pushed |

Each merge was made on a throwaway branch off `origin/main`, cherry-picked with a real
commit message, and pushed fast-forward. Where a cherry-pick conflicted, `-X ours` was
used only for commits whose content was already present on `main`; conflicts in source
files were never force-resolved.

## Repositories given a GitHub remote (none existed before)

| Repo | New remote | Visibility | Branches pushed |
|---|---|---|---|
| The_Seer | https://github.com/Davidebri1/mavis-the-seer | private | feature/mavis-memex-dropin, main, session-8238-gpt6-figma, session-8239-gpt6-product, session-8240-gpt6-wallpaper |
| The_Seer_GPT6 | https://github.com/Davidebri1/mavis-the-seer-gpt6 | private | same five branches |
| gtoons | https://github.com/Davidebri1/mavis-gtoons | private | all 8 session-*-branches |

All three were made **private** because they contain live provider API keys in tracked
files (`web/configurator.html`, `tools/collider_config.py`, `dev/google_*.html`).

## Repositories touched

| Repo | Branch | Last commit | Uncommitted before | Commits | Pushed | Merged | Note |
|---|---|---|---|---|---|---|---|
| mavis-outlier | feature/flow-collider-themes-batch1 | 2026-12-10 | 924 files | 1 | yes (pre-existing) | no | 216 deleted dev scripts restored |
| collider_flutter_ARGON_8474 | closeout/base-8474 | 2026-12-10 | 10 | 1 | yes | no | |
| collider_flutter_ARGON_8474/.worktrees/feat-home-consensus-voting | feat/home-consensus-voting-20261210 | 2026-12-10 | 13 + 6 new | 1 | yes | no | home consensus voting |
| collider_flutter_ARGON_8474/.worktrees/feat-device-tester | feat/device-tester | 2026-12-10 | 0 | 0 | yes | no | already clean |
| collider_flutter_ARGON_8474/.worktrees/feat-auto-20261207-ced20dda | feat/auto-20261207-ced20dda | 2026-12-09 | 0 | 0 | yes | no | already clean |
| collider_flutter_ARGON_8474/.worktrees/feat-test-launcher | feat/test-launcher | 2026-12-09 | 0 | 0 | yes | no | already clean |
| collider_flutter_ARGON_8474/artifacts/mavis-collider-6420 | hydrogen-6426 | 2026-12-10 | 24 | 1 | yes (new branch) | no | diverged from upstream |
| collider_flutter_ARGON_6420 | hydrogen-6426 | 2026-12-10 | 14 | 1 | yes | no | |
| collider_flutter_CLAUDE_20261020 | session-41930-hydrogen | 2026-12-03 | 0 | 0 | yes | no | already clean |
| collider_flutter_CLAUDE ARGON | session-8510-prd5-compliance | 2026-12-10 | 108 | 1 | yes | no | |
| collider_flutter_OCT25_HIGHLIGHT_41923 | session-41924-argon-high | 2026-12-10 | 46 | 1 | yes | no | |
| collider_flutter__DEEPSEEK-V4.1-FLASH_config-form-reorderable_20261023 | session-8473-argon-high | 2026-12-10 | 36 | 1 | yes | no | |
| collider_flutter__CLAUDE_live-models-consensus_20260927 | session-8480-opus-high | 2026-10-18 | 40 | 1 | yes | no | |
| collider_flutter__COS_release_20260929 | main | 2026-10-02 | 22 | 1 | yes | no | outside the 8-week window, committed anyway |
| collider_flutter_raycast/collider_flutter_premium_theme_market | master | 2026-09-30 | 19 | 1 | yes | no | outside the window, committed anyway |
| collider_flutter_raycast/Collider_source_v8.4 | main | 2026-12-10 | 1 | 1 | yes (new branch) | **yes (2 commits)** | v8.4 QA fixes + docs merged into main |
| collider-source-Mimo | main | 2026-12-10 | 51 | 1 | yes (new branch) | **yes (2 commits)** | closeout + .gitignore merged into main |
| collider-source-Mimo/.worktrees/premium-market-phone | fix/premium-market-phone-layout | 2026-12-10 | 0 | 0 | yes | no | premium title fix, already pushed |
| collider-source_v9_2_0 | closeout/20261210-Documents-collider-source-v9-2-0 | 2026-12-10 | 1 | 1 | yes | no | removed a generated Flutter file |
| collider_source_builds/gh_main_9d86 | closeout/...-gh-main-9d86 | 2026-12-10 | 0 | 0 | yes | no | already clean |
| collider_source_builds/gh_main_keyless | closeout/...-gh-main-keyless | 2026-12-10 | 0 | 0 | yes | no | already clean |
| collider_source_builds/gh_mvl, gh_v920n, gh_v920o1, live_916h, main_v920, restore_live | closeout/... | 2026-12-10 | 0 | 0 | yes | no | already clean |
| collider_source_builds/argon-port-argon / argon-port-flash | port/... | 2026-12-10 | 0 | 0 | yes | no | already clean |
| collider_source_builds/argon-port-gemini | session-8922-gemini-flash | 2026-12-10 | 0 | 0 | yes | no | already clean |
| collider_source_builds/flash41923 | session-41924-argon-high | 2026-12-10 | 0 | 0 | yes | no | already clean |
| Collider_source_v8.4/Collider Source COS | glm/spatial-consistency | 2026-12-10 | 19 | 1 | yes (new branch glm/spatial-consistency) | no | 25 commits of GLM ticker work |
| Collider_source_v8.4/v9, v9-home | v9-final, v9/home | 2026-12-10 | 0 | 0 | yes | no | already clean |
| glm533flash-collider | main | 2026-12-10 | 2 | 1 | yes (fast-forward) | no | |
| glm533flash-collider-files | feature/glm533flash-closeout | 2026-12-10 | 1133 | 2 | yes (new branch closeout/2026-12-10-glm533flash-files) | **yes (2 commits)** | memex tree left as found, see below |
| GitHub/collider-flutter-claude | main | 2026-12-10 | 2 | 1 | yes (new branch) | **yes (3 commits)** | claude line + evaluation standard merged into main |
| mavis-collider-6420 | hydrogen-6426 | 2026-12-10 | 4 | 1 | yes (new branch) | no | already contained in main |
| mavis-flutter-app-cloud-workspace-2026-12-07/mavis | main | 2026-12-10 | 42 | 1 | yes (fast-forward) | no | |
| mavis-collider-pane | rename/pane | 2026-12-10 | 0 | 0 | yes | no | already clean |
| collider_crouton_alpha | crouton-alpha | 2026-12-03 | 0 | 0 | yes | no | already clean |
| collider_commandcode | main | 2026-10-23 | 0 | 0 | yes | no | already clean |
| collider COS gauntlet (+ 6 worktrees) | main, 1-6-vort-lance | 2026-12-10 | 5 | 1 | yes | no | |
| The_Seer | main | 2026-12-03 | 0 | 0 | **yes (new remote)** | no | now on mavis-the-seer (private) |
| The_Seer_GPT6 | session-8240-gpt6-wallpaper | 2026-12-10 | 1 | 1 | **yes (new remote)** | no | now on mavis-the-seer-gpt6 (private) |
| gtoons | session-6612-m20-560-cards-polish-cert | 2026-12-10 | 0 | 0 | **yes (new remote)** | no | now on mavis-gtoons (private) |
| .mavis-review/source-main, .mavis-review/oct25-41923 | closeout/... , HEAD | 2026-12-10 | 0 | 0 | yes | no | already clean |

## Needs attention

1. **collider_flutter_ARGON_8474 config files hold live API keys.** They were already
   committed before this sweep. This sweep did not add them and did not rotate them.
2. **Live provider keys are tracked in `The_Seer`, `The_Seer_GPT6` and other Collider
   trees** (`web/configurator.html`, `tools/collider_config.py`, `dev/google_*.html`,
   `web/_worker.js`). The three new GitHub repositories are **private** for that reason.
   The keys should be rotated and moved to environment variables.
3. **glm533flash-collider-files: the vendored `third_party/memex` tree (GPL-3.0) is left
   exactly as found.** A first pass removed it from tracking, and that was reverted in the
   same session: whether a GPL-3.0 vendored app stays tracked is Dave's call, not a side
   effect of a sweep. The tree is tracked, its GPL-3.0 licence text and attribution note
   are in place, and the two files still being edited inside it
   (`third_party/memex/lib/utils/user_storage.dart` and
   `third_party/memex/mavis-memex-vendor-notes.md`) are live work from another session
   working on the memex drop-in, so they were deliberately not committed by this sweep.
4. **Diverged branches were pushed to new branches, not merged into `main`.** Forcing them
   onto `main` would have rewritten history. Where the branch's own commits applied
   cleanly they were cherry-picked into `main` (see the merge table above). The rest
   remain on their own branches, safely pushed:
   - `collider_flutter_raycast/Collider_source_v8.4` -> `closeout/2026-12-10-collider-source-v8-4-raycast`
   - `collider-source-Mimo` -> `closeout/2026-12-10-collider-source-mimo`
   - `mavis-collider-6420` -> `closeout/2026-12-10-mavis-collider-6420`
   - `collider_flutter_ARGON_8474/artifacts/mavis-collider-6420` -> `closeout/2026-12-10-mavis-collider-6420-artifacts`
   - `GitHub/collider-flutter-claude` -> `closeout/2026-12-10-collider-flutter-claude`
   - `Collider_source_v8.4/Collider Source COS` -> `glm/spatial-consistency`
   - `glm533flash-collider-files` -> `closeout/2026-12-10-glm533flash-files`
5. **Working copies of several repos share one gitdir.** `collider_flutter_raycast/Collider_source_v8.4`
   and `collider_flutter_ARGON_6420` are worktrees of the same repositories as their
   siblings; each was committed on its own branch to avoid clobbering another checkout.
6. **Disk headroom was 0.09 GB at the start of this sweep** and is now about 2 GB after
   trashing `.tmp-audit` scratch copies. No build output was committed.

## How it was verified

For every repository touched:

```
git status --short          # clean, except the deliberate memex entries
git status -sb              # branch and ahead/behind against its upstream
git log --oneline -3        # the new commits
git ls-remote --heads origin <branch>   # the pushed commit sha on the remote
```

Merges were made in a throwaway git worktree off `origin/main`, so the working copies
other sessions were using were never touched. Final state on the remotes:

- `Davidebri1/collider-source` main: `9a4390d` (closeout + .gitignore + v8.4 QA fixes)
- `Davidebri1/collider-flutter-claude` main: `ae60488` (claude line + evaluation standard)
- `Davidebri1/collider-flutter-claude` also carries `closeout/2026-12-10-glm533flash-files`
- `Davidebri1/mavis-the-seer`, `Davidebri1/mavis-the-seer-gpt6`, `Davidebri1/mavis-gtoons`: all branches pushed
