# Collider ownership map — what has been contributed, where it lives, and what is left

**Prepared by mavis · 2026-12-09 · every path below was checked on this machine today**
**Companion to PRD rev 6: C:\Users\D\Documents\Collider-PRD 6.xlsx**
**Nothing was pushed, deployed, deleted or changed in the product code while producing this map.**
**Corrected 2026-12-10, after the two merges into `closeout/base-8474` (`cf6492f` and `70cb4c3`). The suite numbers, the merged status of the worktrees and the list of what is left are updated to the measured state. Evidence: `C:\Users\D\Documents\collider_flutter_ARGON_8474\docs\QA_mavis-worktree-review-and-merges.md`.**

---

## 0. The short answer

Yes — real value has been contributed, and most of it is safe.

- **The bulk of it is in one folder, committed and merged:** C:\Users\D\Documents\collider_flutter_ARGON_8474, branch `closeout/base-8474`, now at commit `15c58bd`. 65 commits, 738 tracked files. Compared with the pre-closeout `main`, that is **468 files changed, 73,490 lines added**. Every commit in this repository falls inside the last two months.
- **The December closeout and the test launcher are now merged into that base** — `f32e8f5` and `60d47f8`, merged as `cf6492f` and `70cb4c3` on 2026-12-09, with no conflicts. The merged base measures **719 pass / 2 fail / 0 hung**. The two commits on top of the merges, `0153e5a` and `15c58bd`, are QA records and phone captures; neither touches app code, so that number still stands.
- **One finished piece is still outside the base:** the phone device tester (`1827436`), reviewed and deliberately not merged. It is test tooling, so it touches no app code.
- **The live website still shows none of it.** The deployed bundle is older than every one of these fixes, so a user opening the app today sees a black wallpaper and the old behaviour.

So: the work is real, the work is now merged and safe, and **the gap is a rebuild and a redeploy, not more building.**

---

## 1. What is already in the canonical base (merged, committed, safe)

Canonical base: **C:\Users\D\Documents\collider_flutter_ARGON_8474**, branch `closeout/base-8474` @ `15c58bd` (the two merges landed on `70cb4c3`; the commits after them are QA records and phone captures).
Status: 738 tracked files, 65 commits, 3 modified files not yet committed (see §3).

| # | What was built | What a user actually gets | The commit that carries it |
|---|---|---|---|
| 1 | The app shell | The home surface, the left navigation rail, the conversations pane, the Files surface and the consensus frame exist as working screens, not placeholders | `f275110` |
| 2 | The vote-counting ticker | One group per unique model summary, model chips underneath, a pinned CONSENSUS row showing how many models agree | `c52a9e8` |
| 3 | The living wallpaper | The wallpaper plays on home, gallery and the market, and pauses and blurs when a work surface opens over it | `bf0fd21`, `1d63180` |
| 4 | Theme Gallery and Premium Theme Market | The two wallpaper surfaces in the apps platter exist: a gallery scroller and a market with a catalogue, a store and a view | `e743038`, `4b3974a`, `9edd663` |
| 5 | The app ships its own wallpapers | Nine still wallpapers and four live packs travel inside the build, and a failed clip falls back to its own picture instead of going black | `c401072`, `097cd4c` |
| 6 | The market works | Packs file under categories you can edit, and the market is never empty | `4870ee9`, `3b282a6` |
| 7 | A build that actually ships | `python dev/build.py` produces the shipping web bundle with the edge runtime and the hosting headers, and it refuses to ship if the app code has analysis errors | `6f29d2e`, `a118213` |
| 8 | A test suite that tells the truth | The suite was rewritten against the current app. At `1324a0a` it ran **715 passing, 6 failing, 0 hung**; after the two merges it runs **719 passing, 2 failing, 0 hung**. The two that remain read the main checkout's stale 6 December `build/web` and pass on a fresh build | `ae7153c`, `172b9ef`, `6af120c`, `1324a0a`, `cf6492f`, `70cb4c3` |
| 9 | Editor, Music, split view, Smart Gen | A rich text editor with markdown answers, an audio engine and music surface, a paired split control room, and a threshold-aware Smart Gen store | `eb7b542`, `9d6f4c0`, `43c0d34`, `b48fa9e` |
| 10 | The glass and the look | Translucent visionOS glass, centred Settings, a unified apps drawer, a live/free/music rail, edge fades, 3D OS app icons, and all nine screens polished for a phone in portrait | `5d8e078`, `44a6e7b`, `795dcf2`, `459e486` |
| 11 | The product name | The package is renamed to **Convene** | `0f7f299` |
| 12 | The operator tools | A launch configurator form, a local server and an app runner, plus the app shell assets, manifest and hosting headers | `656d7a2`, `aaa7e1b` |
| 13 | The evidence | Ten QA records with their own before/after screenshots, and the probes and capture scripts that produced them | `1b7dd8f`, `a7ca37a`, `0153e5a` |
| 14 | Thinking, research modes, Upgrade, visible failures, motion | The composer gained a Thinking chip with four levels defaulting to High for every model; Internet, Research and Deep Research each return their own output; Upgrade does a real purchase and a real restore; a failed call shows a named error with a retry instead of a blank panel; surfaces hand off with a real spring flight; Instrument Sans and Cormorant Garamond are bundled so the app works with no font CDN; the phone-width header and the Smart Gen controls no longer run off the edge | `f32e8f5`, merged as `cf6492f` |
| 15 | One command to open the app on a screen | A launcher lists every target the machine can really run and says why the others are blocked, opens any screen directly by name, sets the phone viewport, and reports the console errors and a screenshot; the app reads a screen name from the URL or from `--dart-define=COLLIDER_SCREEN=` through one shared helper | `60d47f8`, merged as `70cb4c3` |

Full history is readable with `git log --oneline closeout/base-8474` in that folder.

---

## 2. The four worktrees you named

### 2.1 `.worktrees\feat-auto-20261207-ced20dda` — **finished, verified, MERGED on 2026-12-09 as `cf6492f`**

- **Full path:** `C:\Users\D\Documents\collider_flutter_ARGON_8474\.worktrees\feat-auto-20261207-ced20dda`
- **Branch:** `feat/auto-20261207-ced20dda` at commit `f32e8f5` (2026-12-09). Merged into `closeout/base-8474` as `cf6492f`, a merge commit with no conflicts. The branch still points at `f32e8f5`, and that commit is now fully contained in the base.
- **Working tree:** clean.
- **Size:** 60 files changed, 4,862 lines added.
- **Contains:** thinking levels per model defaulting to High; Internet, Research and Deep Research each with their own output; a real purchase-and-restore upgrade path; the Smart Gen deadline toasts; the split-view Escape fix; a failure bus so a failed call shows a named error and a retry instead of a blank panel; a real spring flight between surfaces; Instrument Sans and Cormorant Garamond bundled so the app works with no font CDN; the phone-width header and Smart Gen controls that no longer run off the edge; and the last `skills` string removed from the app.
- **Test result:** 721 pass / 0 fail / 0 hung **in its own worktree**. On the base at `1324a0a` the same measurement run gave 715 pass / 6 fail / 0 hung. After the merge the base measures 719 pass / 2 fail / 0 hung. No test removed or skipped.
- **Evidence written down:** `docs/QA_mavis-collider-closeout-2026-12-09.md` (12 KB) and `docs/mavis-collider-closeout-report.html` (19 KB), with phone screenshots beside them.
- **What it changed when it was merged:** the product gained a reasoning control, three visibly different research outputs, a working Upgrade surface, no silent failures, motion between surfaces, and fonts that work offline. It also fixed the deadline alerts and the split-view Escape, and it removed the last `skills` string from the app.
- **What the merge did *not* change:** the deployed website. A rebuild and a redeploy are still needed.

### 2.2 `.worktrees\feat-device-tester` — **finished, NOT merged**

- **Full path:** `C:\Users\D\Documents\collider_flutter_ARGON_8474\.worktrees\feat-device-tester`
- **Branch:** `feat/device-tester` at commit `b3f55f6` (2026-12-10), on top of `1827436` (2026-12-09). Two commits ahead of the base, two behind.
- **Working tree:** clean. The slot list that was being edited during the merge review has since been committed as `b3f55f6`, which labels the collider-source main slot and adds both 41923 trees.
- **Size:** 6 files, 854 lines — 5 files at `1827436`, plus the slot list at `b3f55f6`.
- **Contains:** one command that serves any Flutter project or built web output inside a phone-sized view (sizes 360–430, rotate), shows the console and runtime errors as they happen, lets you jump straight to a screen by URL, and saves a screenshot. It binds to 127.0.0.1 only and reads no credential file.
- **Evidence:** `docs/mavis-device-tester.md` in that worktree. Verified on ARGON_6420 at 405x874 with 0 errors and on collider-source main at 375x667.
- **What merging it changes:** nothing in the product. It is test tooling — it adds a `tools/` folder and touches no app code. It is the harness every phone-width acceptance check should be run through.
- **Status after the merge round:** still unmerged, and now free to merge. It was left alone during the review because that same task was editing its slot list; that edit is now committed, so the branch is clean. It overlaps the launcher's purpose but is the more capable of the two: it tests any Flutter build, not only this app.

### 2.3 `.worktrees\feat-test-launcher` — **committed on 2026-12-09 as `60d47f8`, merged as `70cb4c3`**

This one was the risky one: its work sat uncommitted in the working tree and existed nowhere else.

- **Full path:** `C:\Users\D\Documents\collider_flutter_ARGON_8474\.worktrees\feat-test-launcher`
- **Branch:** `feat/test-launcher` at `60d47f8` (2026-12-09), merged into `closeout/base-8474` as `70cb4c3`. The work was committed on its own branch first, because it could not be merged as it stood, and that commit is now fully contained in the base.
- **What was committed:** two modified app files and three new files:
  - `lib/main.dart` — a new `_openSurfaceByName` helper so the app can open a named screen directly, from `?drawer=market` on the web and from `--dart-define=COLLIDER_SCREEN=market` on a device.
  - `lib/features/theme/theme_living_media.dart` — a fix for a `setState` called while the tree is still building, which is what made the wallpaper throw on some screens.
  - `tools/mavis_test_launcher.cmd`, `tools/mavis_test_launcher.ps1` (27 KB) and `docs/mavis-test-launcher.md`.
- **Why it matters:** this is the more complete of the two launchers. It lists every target this machine can really run and says why the others are blocked (no Visual Studio C++ toolchain, no Android SDK, no iOS simulator on Windows, no device over USB), launches any screen directly by name, sets the phone viewport, reports console problems and Flutter errors, and saves a shot and a log each run.
- **What the merge changed:** the app gained a named entry point for every screen — a small, real product change — and the wallpaper stopped throwing during build. Both sides of the two files touched by both branches merged cleanly, and the merged result was checked to hold both changes.

### 2.4 `.worktrees\wp4-wp5` — **already in the base; nothing was merged for it**

- **Full path:** `C:\Users\D\Documents\collider_flutter_ARGON_8474\.worktrees\wp4-wp5`
- **Branch:** `closeout/wp4-wp5` at `1324a0a` — the commit the base stood at before the merges, with the same tree. Clean working tree.
- **Contains:** nothing unique. The work packages 4 and 5 it was opened for (the wallpaper and the theme market) were committed into the base history on 2026-12-06 as `c401072`, `4870ee9`, `3b282a6` and `1324a0a`.
- **What the merge round did with it:** nothing, and correctly so. At review time the branch and the base pointed at the same commit and the same tree, so `git diff closeout/base-8474 closeout/wp4-wp5` was empty and there was nothing left to merge. The base has since moved on to `15c58bd`; the branch still holds nothing the base does not already have.

---

## 3. Uncommitted work in the base folder itself

`C:\Users\D\Documents\collider_flutter_ARGON_8474`, branch `closeout/base-8474`. Three modified files:

| File | What the change does | For a user |
|---|---|---|
| `tools/cloudflare_worker.js` | The wallpaper store's catalogue is read fresh on every request instead of being cached, and if the store cannot be read the app says so instead of answering with an empty list | The theme market stops showing an empty shelf and shows the error that caused it |
| `tools/collider_config.py` | Renames the two operator workers from "Quorum" to "Convene" | Nothing visible; the operator console matches the product name |
| `web/configurator.html` | The operator console title and its text move from "Quorum" to "Convene" | Nothing visible; same reason |

This is real work that is not committed. It is the D22 decision in PRD rev 6 and it is the fix for the empty market.

Several untracked folders and files also appeared in the base while this map was being written and corrected: `dev/mavis-market-poster-restore/`, `dev/mavis_make_comparison_sheet.py`, `dev/mavis_publish_market_posters.ps1`, `dev/mavis_restore_market_posters.py`, `docs/QA_mavis-market-poster-resolution.md`, `docs/QA_mavis-pc-stutter-and-display.md` and `docs/shots/mavis-market-posters-before-after.png`. They were produced by other tasks that were running at the time — the market poster work and the PC stutter work — not by this map. They are byproducts and the repository does not track them. The device-tester capture folder that was among them, `docs/shots/mavis-device-tester-2026-12-09/`, has since been committed by that task.

---

## 4. The other branches that hold unmerged work

None of these is named in your list, but they are real and they are worth naming.

| Branch and where it lives | Commits ahead | Files | Merged? | What it is | What merging it would change |
|---|---|---|---|---|---|
| `feature/glm533flash-closeout` @ `720c581` — worktree `C:\Users\D\.local\share\opencode\worktree\c105e5fa0c05ccd77deee8aee0db82f35cd05998\glm533flash-closeout` (2 uncommitted files) | 39 | 1,166 | **No** | A parallel full app line: the GLM-5.3-Flash model, a Smart Gen drop-in that embeds the Memex app shell, the rule that the wallpaper keeps playing behind every surface, the GPU-burn fix (a hidden browser tab no longer keeps the wallpaper encoder running), motion rules taken from the HIG specification you named, standardised model nameplates, and its own deployment at `collider-closeout-glm533.ebridavid.workers.dev` | **It cannot be merged.** 1,166 files differ; it is a different product line. Two things are worth hand-porting: the GPU-burn fix and the wallpaper-keeps-playing rule. |
| `feature/ambient-chat-card-v2` @ `0cafe48` — pushed to `origin`, no local worktree | 13 | 547 | **No** | The ticker response tape and focused conversation card, the launch configurator, the configured roster deciding who answers, and commit `216b909`: the live wallpaper is captured at native resolution with a 2K ceiling instead of being silently downscaled, the frame rate is never silently rewritten, and the Cupertino icon font is bundled so the rail and dock icons stop rendering as empty boxes | Do not merge the branch: the ticker layout it carries is the one that collides at 405 px. Hand-port `216b909` — it is the rule that your image quality is never reduced. |
| `rename/pane` @ `1299672` — worktree `C:\Users\D\Documents\mavis-collider-pane` (2 uncommitted files) | 9 | 142 | **No** | Renames Collider to **Pane** across the source | It would give the product a second name. The base is already **Convene**. Not adopted; keep it as a branch. Recorded as CF-08 in PRD rev 6. |
| `glm8474-fixes` @ `ccfb247` — worktree under `C:\Users\D\AppData\Local\Temp\opencode\argon-8474-glm` (prunable) | 5 | 17 | **No** | Instrument Sans as the app's typeface, three exits on the tray, real dock glyphs, no glowing dots, ticker motion, and search falling back to free DuckDuckGo when the paid search plan runs out | 17 files of visual cleanup. The font change collides with the bundled-font work in `f32e8f5`, so take it as a decision, not a merge. |
| `session-41924-argon-high` @ `191a2e0` — worktree `C:\Users\D\Documents\collider_source_builds\flash41923` (37 uncommitted files) | 3 | 13 | **No** | 3D OS squircle icons, visionOS settings and account, clearly separated selected and unselected ticker models, a standalone Cloudflare fallback | Mostly already in the base. Low value now. |
| `review/oct25-41923-snapshot-2026-12-03` @ `b091be6` — worktree `C:\Users\D\Documents\.mavis-review\oct25-41923` | 4 | 184 | **No** | A review snapshot of the design reference tree, kept for comparison | Nothing. It is a snapshot, not work. |
| `port/argon-37418`, `session-37418-rollback-backup`, `session-37418-dac1394`, `session-37418-mobile-refined`, `session-37418-restored-fixed`, `port/flash-41923`, `session-8922-gemini-flash` | 1–2 each | small | **No** | The October portrait-polish lineage | The value already reached the base through `795dcf2`, `459e486` and `44a6e7b`. They are history, not pending work. |
| `origin/main` @ `597f4b8` | 6 | 24 | **No** | The November line: the two consensus agents running on your own Consensus Agent document, the composer's tuck arrow removed, the ticker summary never resting empty | Do not merge. Commit `e94d020` makes the composer permanent, which is the rule PRD rev 6 replaced with R98's contextual visibility. |

---

## 5. The other trees on the machine — reference, not product

| Folder | Tracked files | Dirty | What it is | Verdict |
|---|---|---|---|---|
| `C:\Users\D\Documents\collider_unified_7423` | **0** | 14 | Holds the only copy of the vote-counting ticker built to your written ticker specification, and the only copy of the 3D consensus galaxy | **Rescue this first.** Its git repository tracks nothing, so the work exists on disk only and is one disk event from gone. Copy the files out and commit them before anything is built on them. |
| `C:\Users\D\Documents\The_Seer` | 491 | 0 | The rejected build | Rejected by your decision. Nothing is ported from it. It carries your ticker specification document, which is worth copying to the base. |
| `C:\Users\D\Documents\collider_flutter_OCT25_HIGHLIGHT_41923` | 415 | 47 | The design reference to copy from | Reference only. |
| `C:\Users\D\Documents\mavis-collider-6420` | 392 | 4 | The line whose ticker collides at 430 px | Reference only. Holds the Skills screen that is cancelled, and the hand-rolled Smart Gen set. |
| `C:\Users\D\Documents\collider_flutter_ARGON_6420` | 391 | 14 | The same lineage, older snapshot | Reference only. |
| `C:\Users\D\Documents\mavis-collider-pane` | 457 | 2 | The Pane rename | Branch only. |
| `C:\Users\D\Documents\collider_crouton_alpha` | 443 | 0 | Another parallel line | Reference only. |
| `C:\Users\D\mavis-flutter-app-cloud-workspace-2026-12-07` | not a git repository | — | The cloud Mavis build retrieved on 2026-12-07 with all 35 uncommitted changes | A separate lineage. Never evaluated against the base. Decide what happens to it. |

---

## 6. What is left, in the order a user notices it

| # | What the user sees | Why it is still there | Where the fix already is |
|---|---|---|---|
| 1 | **A black wallpaper, on every screen, on first open** | The deployed bundle at `https://036609b3.collider-convene-8474.pages.dev` is older than the fix that ships wallpapers inside the app, and older still than the merges | `c401072` is in the base. It needs a rebuild and a redeploy |
| 2 | **Controls on top of each other at phone width** — the ticker, the model chip row, the draft chip and the composer overlap; the "Music" tab is cut off; the rail says "History" instead of "Conversations" | The 405 px pass has not been done. The rail label is wrong in the base, and the merged December branch did not fix it | Not written yet. This is the 405 px layout pass |
| 3 | **An empty premium market** — the shelf shows nothing | The deployed themes catalogue answers an empty list, and the worker was caching and swallowing the failure | The live-read fix is still uncommitted in the base's `tools/cloudflare_worker.js`; the catalogue itself needs publishing |
| 4 | **A price that cannot be paid** — Upgrade is in the base with a real purchase and a real restore, but no payment provider is wired, so nothing can actually be bought | The entitlement store landed in the merge; the provider behind it does not exist yet | `cf6492f` — the entitlement store. The payment provider is still to be written |
| 5 | **The ticker does not count votes** — no clustering, no vertical scroller past 2–3 responses, and a chip does not fly into the conversation | The A/B between the two tickers has not been run | The candidate file exists only in `collider_unified_7423`, which tracks 0 files. Rescue it first |
| 6 | **The app repaints too much** — one repaint boundary against 304 rebuild calls, and the wallpaper can be rebuilt from scratch | Never measured or fixed | Not written yet |
| 7 | **The consensus map is flat** — the 3D galaxy is missing | The galaxy was never ported, and its only copy is untracked on disk | Rescue from `collider_unified_7423`, then port |
| 8 | **No first run without a key, no store release path, no account** | Only the web build exists; there is no store pipeline and no real sign-in | Not written yet |

**Closed by the merges on 2026-12-09** — these were on the list until the merge and are now in the base: the reasoning control that lets a model think harder, the three visibly different research outputs, the named error with a Retry in place of a blank panel, the Smart Gen deadline alert, the paired split view's Escape, the spring motion between surfaces, the phone-width header and the Smart Gen controls that ran off the edge, and the last `skills` reference. All of it carried by `f32e8f5` and merged as `cf6492f`.

### Risks to the work itself (not things a user sees)

- The base folder's **65 commits exist on this disk only.** Nothing has been pushed to a remote.
- `collider_unified_7423` tracks **0 files**. Two of the product's best pieces — the ticker built to your spec and the 3D consensus galaxy — live there with no version control at all.
- The **three modified files in the base folder** are not in any commit. The launcher work is no longer at risk: it is committed on `feat/test-launcher` and merged as `70cb4c3`.
- Disk C: measured at about **3 GB free out of 508 GB**.

---

## 7. The next action — do this one first

**Rebuild and redeploy the merged base.** The merge is done: `cf6492f` and `70cb4c3` are in `closeout/base-8474`, and the base now measures 719 pass / 2 fail / 0 hung. What a user still cannot see is any of it.

Why this one:

1. It is the **only** action on this list that changes what a user sees. Everything else here is invisible until a build is published.
2. `python dev/build.py` in the main checkout also clears the **last two test failures**, because both of them read the stale 6 December `build/web` rather than any merged source.
3. The wallpaper the app now ships inside the build, the thinking levels, the three research outputs, the visible failures and the motion all become real at the same moment.
4. The deployed bundle at `https://036609b3.collider-convene-8474.pages.dev` is dated 2026-12-03, so it predates every one of these fixes.

Then, in order:

2. Commit the three modified files in the base folder (the live catalogue read and the Convene rename).
3. Rescue the two files out of `collider_unified_7423` and commit them into the base before anything is built on them.
4. The 405 px layout pass, with before-and-after phone captures at 405x852 and 430x932.
5. The ticker A/B, with the rescue done first.
6. Fold in `feat/device-tester` (`1827436`) once its slot list is free, so the phone acceptance checks have one harness.
7. Push the base to a private remote so the 65 commits are not one disk event from gone.

---

## 8. How this map was checked

- Every branch in the base repository was tested with `git merge-base --is-ancestor` against `closeout/base-8474`; ahead and behind counts come from `git rev-list --count`.
- Every worktree was listed with `git worktree list` and then checked individually with `git status --porcelain` and `git diff --stat`.
- The four worktrees you named were opened and their diffs read, not just their names.
- The eight sibling trees were measured for tracked file count, dirty state, branch and HEAD commit.
- The tracked-file counts and the commits quoted in PRD rev 6 come from the same commands.
- The 27-item action ledger this map and PRD rev 6 are built on is at `C:\Users\D\Documents\collider aggregated projects eval\ledger\GLOBAL_OPEN_ACTIONS.md`; its two sources are `C:\Users\D\Documents\VOTE_COUNTING_TICKER_CONCEPT.md` and `C:\Users\D\.minimax\memory\user.md`.
- **Nothing was pushed, deployed or deleted, and no product code was changed while producing this map.** The base repository's own status is unchanged by this map: the same three modified files. The untracked files listed in section 3 were written by other tasks that were running at the time, not by this map.
- **Corrected 2026-12-10** against the merge round's own record, `docs/QA_mavis-worktree-review-and-merges.md` in the base: the two merge commits, the clean merge of both sides of `lib/main.dart` and `lib/features/theme/theme_living_media.dart`, the 715/6/0 base run, the 721/0/0 auto-branch run, the 719/2/0 merged run, and the finding that the two remaining failures read the main checkout's stale 6 December `build/web`.
