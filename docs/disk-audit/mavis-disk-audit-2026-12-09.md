# mavis-disk-audit-2026-12-09

**C: disk inventory, measurement only.** Nothing was deleted, moved, renamed or reconfigured.
Method: `robocopy /L /S /BYTES /XJ` size enumeration (native, junction-safe) run over the whole
C: tree, then a second pass over the same paths with a workspace-safe destination to re-verify.
Scripts kept as evidence: `docs/disk-audit/scan*.ps1`.

Measured at: 2026-12-09 23:18–23:52 EST
Machine: Windows 11 build 26300 x64, shell PowerShell 5.1

---

## 0. The drive right now

| Drive | Total | Used | Free | Note |
|---|---|---|---|---|
| **C:** | 475.98 GiB | **473.83 GiB** | **2.15 GiB** | the problem drive |
| F: | 119.23 GiB | 93.66 GiB | 25.56 GiB | external (JMicron) |
| H: | 15.00 GiB | 12.27 GiB | 2.73 GiB | Google Drive stream |
| P: | 15.00 GiB | 12.31 GiB | 2.69 GiB | Google Drive stream |

Free space moved 2.87 → 2.15 GiB during the audit. That is **not** the audit scripts (≈30 KB total);
it is concurrent machine traffic from other sessions plus `AppData\Local\Temp` growing 1.9 → 2.3 GiB.

---

## 1. Ranked inventory — what is using C:

Sizes are GiB (1024³). "What it is" says what the thing actually is.

| # | Full path | Size | What it actually is |
|---|---|---|---|
| 1 | `C:\Program Files (x86)\Diablo IV` | **162.6** | Blizzard game install. One game = 34% of the entire disk. |
| 2 | `C:\Users\D\.gemini\antigravity` | 19.4 | Antigravity IDE conversation DBs (one `.db` file is 947 MB) + browser profile 1.8 GiB. |
| 3 | `C:\Users\D\AppData\Local\uv\cache` | 30.9 | `uv` Python package cache: archive-v0 17.8 + builds-v0 12.9. Pure re-downloadable cache. |
| 4 | `C:\Users\D\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\vm_bundles` | 9.1 | Claude Code VM disk images (`rootfs.vhdx` 7.3 GiB + `.zst` 1.2 GiB). Re-downloadable. |
| 5 | `C:\Users\D\AppData\Local\Google` | 11.4 | Chrome User Data 6.5 (caches 3.6), DriveFS 2.0, Gemini 1.1, AndroidStudio 0.8, Cloud SDK 0.7. |
| 6 | `C:\Users\D\.local\share\opencode` | 7.5 | opencode scratch `worktree` 6.4 + `snapshot` 0.7. Agent scratch, regenerable. |
| 7 | `C:\Users\D\.unsloth` | 7.7 | ML model weights (Unsloth). Re-downloadable. |
| 8 | `C:\Users\D\AppData\Local\Programs` | 8.4 | Installed apps (VS Code family, tool binaries). |
| 9 | `C:\Users\D\AppData\Local\Microsoft` | 4.6 | VS Code / Edge / WinAppSDK components. |
| 10 | `C:\Users\D\.lmstudio` | 6.2 | LM Studio: Bonsai-27B GGUF 3.6 + mmproj 0.87 + CUDA dll 0.53. |
| 11 | `C:\Users\D\Downloads` | 7.9 | Almost entirely raw `.mp4` wallpaper source (already published to R2). |
| 12 | `C:\Users\D\.minimax` | 7.4 | App state: v2 sessions 2.3 + sqlite 1.2 + assets 0.6; scratch 2.1 (repos 1.7, refs 0.24, shots 0.06). |
| 13 | `C:\Users\D\AppData\Roaming` | 11.6 | Per-app roaming data: Code 2.0, npm 1.8, OpenChamber 1.0, kimi 1.0, @hilo 0.8, Antigravity 0.7, Kiro 0.7, MiniMax Agent 0.6. |
| 14 | `C:\Users\D\Documents` | 62.5 | All project trees. See §2. 69 Collider-family trees alone = 38.3. |
| 15 | `C:\Users\D\.collider-bg-pipeline` | 3.5 | `collider-media` git repo; its `.git/objects/pack` alone is 1.4 GiB. |
| 16 | `C:\Users\D\Pictures` | 3.2 | `Assets for Collider BG` 2.5 (background media) + `Screenshots` 0.22. |
| 17 | `C:\Users\D\AppData\Local\.dartServer` | 2.0 | Dart analysis-server cache. |
| 18 | `C:\Users\D\AppData\Local\Temp` | 2.0 | Temp. Grew to 2.3 GiB during the audit — live leak. |
| 19 | `C:\Users\D\AppData\Local\Packages` | 2.7 | Store apps (UWP). |
| 20 | `C:\Users\D\AppData\Local\hermes` | 2.9 | Hermes tool runtime. |
| 21 | `C:\Users\D\AppData\Local\Pub` | 1.4 | Dart/Flutter pub cache (shared, legitimate). |
| 22 | `C:\Users\D\AppData\Local\npm-cache` | 1.3 | npm download cache. Re-downloadable. |
| 23 | `C:\Users\D\AppData\Local\CapCut` | 1.5 | CapCut app data/cache. |
| 24 | `C:\Users\D\AppData\Local\Figma` + `Roaming\Figma` | 1.3 | Figma desktop cache. |
| 25 | `C:\Users\D\AppData\Local\JetBrains` | 0.8 | JetBrains IDE caches. |
| 26 | `C:\Users\D\Movies` | 3.1 | `Hub\Projects` — Figma `.fig` files (one 412 MB). |
| 27 | `C:\Users\D\Desktop` | 2.4 | `collidermergedx3-zencoder` 0.87, `Minimax Design Projects` 0.61, `MiniMax Code Setup 3.1.4.exe` 0.55. |
| 28 | `C:\Users\D\flutter` | 2.3 | Flutter SDK itself. Legitimate. |
| 29 | `C:\Users\D\Google Drive Streaming` | 3.2 | Google DriveFS local mirror of My Drive. |
| 30 | `C:\Users\D\.config\openchamber\speech-models` | 0.6 | ONNX speech model 0.62 GB. |
| 31 | `C:\Users\D\.kiro` | 1.1 | Kiro IDE data. |
| 32 | `C:\Users\D\.cognee-plugin` | 0.94 | Plugin assets. |
| 33 | `C:\Users\D\.agent-browser` | 0.83 | Headless browser profiles. |
| 34 | `C:\Users\D\mavis-outlier` | 0.66 | This workspace: backend 0.17, frontend 0.06, docs 0.08, .git 0.06, chrome-alias 0.19. Healthy. |
| 35 | `C:\Users\D\.codex` | 0.6 | Codex CLI state. |
| 36 | `C:\Users\D\.vscode` | 0.47 | VS Code extensions + state. |
| 37 | `C:\Users\D\node_modules` | 0.42 | Stray root-level node_modules. |
| 38 | `C:\$Recycle.Bin` | 2.6 | Deleted-but-not-purged files. |
| 39 | `C:\Windows` | 33.7 | OS. |
| 40 | `C:\Program Files` | 9.9 | Apps. |
| 41 | `C:\ProgramData` | 3.1 | Machine-wide app data. |
| 42 | `C:\pagefile.sys` | 16.0 | Virtual memory file. |

Other drives: `F:\Downloads` 51.4 GiB, `F:\opencode_db_backup_full.db` 20.1 GiB (+5.7 GiB of other
opencode DB backups = **25.8 GiB of tool backups on F:**), `F:\$RECYCLE.BIN` 2.6 GiB,
`P:\My Drive` 9.7 GiB, `H:\My Drive` 1.4 GiB.

---

## 2. The Collider trees — 69 copies of the same app

Under `C:\Users\D\Documents` alone, 69 Collider-family directories total **38.3 GiB**:

| Tree | Size | Tree | Size |
|---|---|---|---|
| collider aggregated projects eval | 4.7 | collider_flutter_raycast | 1.1 |
| collider_flutter_ARGON_8474 | 4.8 | collider_crouton_alpha_scratch | 1.1 |
| collider_flutter_CLAUDE ARGON | 2.4 | collider_flutter_ARGON_6420 | 1.1 |
| collider_source_builds | 2.0 | Collider_source_v8.4 | 1.0 |
| collider_crouton_alpha | 1.9 | glm533flash-collider | 1.0 |
| Collider Figma Consolidated | 1.6 | collider_flutter_FLASH_5180 | 0.9 |
| collider_flutter_CLAUDE_20261020 | 1.5 | collider-unified-build | 0.9 |
| The_Seer | 1.3 | collider_unified_7423 | 0.9 |
| 01_Active_Projects | 2.6 | collidermergedx3-glm | 0.9 |
| | | collider-vos-layout2 | 0.8 |

Artifact classes across all of Documents:

| Class | Count | Size | Regenerate with |
|---|---|---|---|
| `node_modules` | 424 dirs | 6.6 | `npm ci` |
| `build/` (all) | 556 dirs | 6.3 | `flutter build web` |
| `build/web` (deployable) | 51 dirs | **2.2** | — this is the site, 50 MB each |
| `.dart_tool` | 53 dirs | 4.8 | `flutter pub get` |
| `build/test_cache` | 13 dirs | 1.7 | `flutter test` |
| `.worktrees` | 1 tree | 1.9 | `git worktree add` |

---

## 3. Your question 1 — how much does a Collider web build actually need?

**A Collider web build is ~50 MB.** 51 measured `build/web` outputs: median **47.1 MiB**, max 76.0 MiB,
min 0.0, 3,660 files total across all of them. That folder — 50 MB of static text + canvaskit wasm —
is the entire website. It uploads to Cloudflare Pages and the build is disposable.

Here is where the other 4.7 GiB of one tree went (measured on `collider_flutter_ARGON_8474`):

| Component | Size | Verdict | How to get it back |
|---|---|---|---|
| `.worktrees` | 1.9 | disposable | `git worktree add` |
| `.dart_tool` | 0.76 | disposable | `flutter pub get` (seconds) |
| `dev/` | 0.59 | mostly disposable | `npm ci` + rebuilt binaries |
| `.git` | **0.53** | **the source of truth — KEEP** | 743 tracked files, 4 packs |
| `build/` minus `web` | 0.36 | disposable | test_cache 0.26, web_profile 0.08 |
| `assets` + `data` + `docs` | 0.18 | keep (product media) | — |
| `lib` + `web` + `pubspec` | ~0.01 | **the actual source — KEEP** | — |
| **tree total** | **4.8** | of which **0.06 = real source, 0.57 = deployable site** | |

So of a 4.8 GiB Collider tree: **0.57 GiB is worth keeping** (0.53 git history + 0.04 source/media),
**0.06 GiB is the website**, and **4.2 GiB is build scratch and duplicated checkouts.**

The reason "a web build needs so much space" is that it does not — **51 separate 50 MB builds were
kept on disk** (2.2 GiB), each inside a tree that also kept its own `.dart_tool`, `node_modules`,
`build/test_cache` and up to four `.worktrees` clones of itself.

### Answer in one line
A Collider web build needs **50 MB**. The other **473.7 GiB** on this disk is a video game (162.6),
tool caches (59.7), duplicate project trees (38.3), regenerable build scratch (18.8), AI model weights
(13.9), raw video masters already in R2 (7.9), and app state.

---

## 4. Your question 2 — what a professional web-hosting setup actually stores

| Layer | Where it lives professionally | On the dev machine? |
|---|---|---|
| Source code | git repo, text only | **Yes** — one tree, one `.git` (0.5 GiB) |
| Branches / variants | branches in that repo | Yes, in `.git`, not as folders |
| Dependencies | installed by CI (`npm ci`, `flutter pub get`) | **No** — never kept |
| Build output | built in CI, uploaded, discarded | **No** — never kept |
| Static site | Cloudflare Pages CDN | Uploaded, 50 MB, then deleted locally |
| Media (wallpapers, backgrounds) | object storage (R2) behind the collider-media Worker | **No** — already done |
| Caches | self-cleaning, outside git | Ephemeral only |
| Working copies | **one** tree | **one**, not 69 |

Total on a professional dev box for a project of this size: **~0.6 GiB** (repo + source + media refs).
This box holds **38.3 GiB** of the same project plus 162.6 GiB of Diablo.

---

## 5. Reclaim plan — ranked by GiB freed

Nothing here has been executed. Each line is a proposal for Dave to approve.

### Tier 1 — safe now, zero content loss (caches and re-downloadable weights) ≈ **59.7 GiB**

| Path | Frees | Note |
|---|---|---|
| `C:\Users\D\AppData\Local\uv\cache` | 30.9 | `uv cache clean` |
| `C:\Users\D\.gemini\antigravity` + `antigravity-browser-profile` | 21.2 | conversation DBs; keep if you want history |
| `C:\Users\D\.unsloth` | 7.7 | model weights, re-download |
| `C:\Users\D\AppData\Local\Claude-Data\…\vm_bundles` | 9.1 | Claude VM, re-downloads on demand |
| `C:\Users\D\.local\share\opencode\worktree` + `snapshot` | 7.2 | agent scratch |
| `C:\Users\D\AppData\Local\Google\Chrome\User Data\*Cache*` | 3.6 | Chrome caches only; profile/cookies untouched |
| `C:\$Recycle.Bin` | 2.6 | empty recycle bin |
| `C:\Users\D\AppData\Local\.dartServer` | 2.0 | analysis server cache |
| `C:\Users\D\AppData\Local\Temp` | 2.0 | temp |
| `C:\Users\D\AppData\Local\npm-cache` + `C:\Users\D\npm-cache` | 1.5 | `npm cache clean --force` |
| `C:\Users\D\.lmstudio\models` | 6.2 | Bonsai-27B etc., re-download |
| `C:\Users\D\.config\openchamber\speech-models` | 0.6 | ONNX model |

### Tier 2 — build scratch and dependency trees, all regenerable ≈ **18.8 GiB**

| Path | Frees | Regenerate with |
|---|---|---|
| `node_modules` in all project trees | 6.6 (+0.4 at `C:\Users\D\node_modules`) | `npm ci` |
| `.dart_tool` (53 dirs) | 4.8 | `flutter pub get` |
| `build/` excluding `build/web` | 4.1 | `flutter build web` |
| `.worktrees` under ARGON_8474 | 1.9 | `git worktree add` |
| `C:\Users\D\.collider-bg-pipeline\collider-media\.git` pack | 1.4 | `git gc` or shallow clone |

### Tier 3 — the Collider duplicate forest ≈ **50.6 GiB**

| Path | Frees | Note |
|---|---|---|
| 68 of 69 Collider-family trees under `C:\Users\D\Documents` | 33.5 | keep ONE canonical tree; archive the rest |
| `C:\Users\D\Documents\Codex\2026-12-09\pets-plugin-work-pets-openai-curated-5` | 11.1 | one day's wallpaper run, mostly raw mp4 |
| `C:\Users\D\Documents\collider aggregated projects eval\mavis-flow-curate` | 3.0 | raw/out/loop-clean/loop-clean2 are 5 passes over the same ~10 videos; keep `loop-final` + `cyclic` |
| `C:\Users\D\Pictures\Assets for Collider BG` | 2.5 | background media → R2 (bucket already live) |
| `C:\Users\D\Documents\.mavis-review` | 0.5 | review snapshots |

### Tier 4 — raw media and tool backups on other drives ≈ **85 GiB (mostly F:)**

| Path | Frees | Note |
|---|---|---|
| `F:\Downloads` | 51.4 | mostly duplicated Collider exports + media; R2 already holds the published set |
| `F:\opencode_db_backup_full.db` | 20.1 | oldest full backup; superseded by the shrunk/compact ones |
| `F:\opencode_clean.db` + `final_shrunk` + `hyper_compact` | 5.7 | keep ONE, drop the rest |
| `F:\$RECYCLE.BIN` | 2.6 | purge |
| `C:\Users\D\Downloads` raw mp4 masters | 7.9 | already published to R2 `collider-themes` |
| `C:\Users\D\Movies\Hub\Projects` | 3.1 | Figma `.fig` sources |

### Tier 5 — the 162.6 GiB elephant (Dave's call only)

| Path | Frees | Note |
|---|---|---|
| `C:\Program Files (x86)\Diablo IV` | **162.6** | uninstall/reinstall elsewhere; F: has only 25.6 GiB free so it cannot be moved there |

### Projected outcome

| Scenario | C: free after |
|---|---|
| Now | **2.15 GiB** |
| Tier 1 only | ~61.9 GiB |
| Tier 1 + 2 | ~80.7 GiB |
| Tier 1 + 2 + 3 | ~131.3 GiB |
| Tiers 1–3 + Tier 5 | **~293.9 GiB** |

Target: **C: above 60 GiB free immediately** after Tier 1, which alone unblocks builds and stops the
stutter. Tier 3 is the one that requires a product decision (which single tree is canonical) and is
the piece that makes the "one unified codebase" closeout real.

---

## 6. What a Collider tree should look like going forward

| Layer | Today | Should be |
|---|---|---|
| Project copies on disk | 69 trees, 38.3 GiB | 1 tree, ~0.6 GiB |
| Build outputs kept | 51 `build/web` (2.2 GiB) | 0 — build → upload → delete |
| `node_modules` kept | 424 dirs (6.6 GiB) | 0 |
| `.dart_tool` kept | 53 dirs (4.8 GiB) | 0 |
| `build/test_cache` kept | 13 dirs (1.7 GiB) | 0 |
| `.worktrees` kept | 1.9 GiB | 0 |
| Media masters | 16.7 GiB of mp4 on C: | R2 only (already published) |

---

## 7. Verification and what was NOT done

**Done:** full recursive size enumeration of C:, C:\Users\D, AppData (Local/Roaming/LocalLow),
Documents, Downloads, Desktop, Pictures, Movies, `.minimax`, `.local`, `.gemini`, all 69 Collider
trees, all 51 `build/web` outputs (with file counts), F:/H:/P: roots, every file ≥5 GB and every
file ≥5 MB under Documents, plus a second independent pass re-measuring the 13 headline paths to
confirm the numbers matched.

**NOT done — deliberately:** nothing deleted, nothing moved, nothing renamed, no setting changed, no
registry touched, no service stopped, no cache cleared, no app uninstalled, no drive unmounted. The
only writes were this report and the measurement scripts inside `docs/disk-audit\`.

**Unverified / caveats:**
- Top-level `robocopy` byte totals run ~10 GiB above the filesystem-reported used space on
  `C:\Program Files (x86)` and `C:\Windows`; those two contain hard links and compressed
  install payloads that byte-sum double-counts. Treat them as upper bounds.
- `C:\Users\D\.mavis` (7.4 GiB) is the running app's own state — excluded from all reclaim
  proposals by policy, and it is why `.minimax` (7.4 GiB) is likewise treated as app state rather
  than scratch.
- `build/web` totals (2.2 GiB) sit inside the `build/` total (6.3 GiB); they are not additive.
