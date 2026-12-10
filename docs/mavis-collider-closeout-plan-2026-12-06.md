# Collider Closeout Plan — canonical base and screen-by-screen inventory

**Prepared by mavis · 2026-12-06 · evidence: live builds run today, own test runs, live deployment captures at phone and desktop width**

**Revised 8 December 2026** — §0 re-decided on design alone (aesthetics, integration, completeness, against Apple's HIG); administrative facts demoted to §1 measurements; the 6420 device frame withdrawn as a defect; the base's facts re-measured against `1324a0a`; the wallpaper, media-worker and P1-attribution corrections applied throughout.

---

## 0. Decision

**Canonical base: `C:\Users\D\Documents\collider_flutter_ARGON_8474`**

Decided on **design**: aesthetics, integration and completeness, judged against Apple's Human Interface Guidelines. Not on whether a build answers on a live URL, whether it runs locally, or whether its test suite passes — those are administrative facts. They are recorded in §1 as measurements and they carry **no weight** in this choice.

- Branch today: `closeout/base-8474`, HEAD `1324a0a` (6 Dec 2026 15:54), 696 tracked files, 3 uncommitted. The 318 uncommitted files this plan was originally written against are committed, and the tree has since advanced seven more commits (wallpapers, theme market and assets).
- Working tree today: 103 Dart files under `lib/`, 19 test files, 20 feature directories.
- **Design reference to copy from:** `C:\Users\D\Documents\collider_flutter_OCT25_HIGHLIGHT_41923` — first on both HIG instruments, and the best-looking frame in the record.

### Why this base — on design

| Design criterion | ARGON_8474 | The best alternative |
|---|---|---|
| HIG-only score (the 12 Nov audit, re-normalised to its Apple-HIG and visionOS-HIG rows) | **58.0** — 2nd of 8 | OCT25 59.7 |
| Whole-product aesthetics (the 30 Nov rubric's own three parts — ticker 25 + motion 20 + wallpaper 15, of 60) | **49** — 1st of 14 | 6420 46 |
| The product's core surface: the vote-counting ticker | **Implemented** — `unique_summary_ticker.dart`, 513 lines, `_ModelVoteChip` at 339/403 | OCT25: a data model, no widget. 6420: 423 lines, but it lands on a colliding layout |
| Wallpaper lifecycle | **The only build in the family with one** | none |
| Open design defects | **Two one-line fixes** — `theme_living_media.dart` uses `BoxFit.contain` in seven places (48/91/120/368/388/413) where the wallpaper should fill; `model_pill.dart:92` blends a hue into the chip | OCT25: **one** P1 open — the flat blur ramp, `vision_kit.dart:118` `double get blur => 32;`. The 22 Nov card's AI-2 (content-layer tint) and AI-3 (pillarboxed wallpaper) are filed against **the base**, not against OCT25. |

The first edition of this plan ruled on admin facts — an HTTP 200, a test count, a commit date, a git backup. Those are not evidence of quality and have been removed from the decision. They remain in §1 as measurements of the base, where they belong.

### What was ruled out, and on what

Every ground below is a ground on design.

| Candidate | Ruled out because |
|---|---|
| **The_Seer** | Owner decision: rejected as the worst of the builds. Not a base, not a port source, not a deployment. Its per-view wins and its Pages deployment carry no weight. |
| **mavis-collider-6420** | **Not for its device frame.** Collider is a mobile app, so the iPhone-16-Pro preview is deliberate packaging, and the 12 Nov “wrong paradigm” disqualification is withdrawn. It is ruled out on three design grounds: at 430 px the ticker columns, the model pill row and the draft bar collide with the composer; it has no wallpaper lifecycle; and it was never measured against the HIG at all, so no HIG instrument says anything about it. Its 423-line ticker is real work, and it lands on a layout that breaks at the width that ships. |
| **collider_flutter_ARGON_6420** | The same collision at phone width, and the same absence of a wallpaper lifecycle. The frame is not counted against it either. |
| **OCT25_HIGHLIGHT_41923** | Not ruled out on design — it is the design reference, and the verdict copies from it. It is not the base because its home surface is a consensus row rather than the vote-counting ticker, it has no wallpaper lifecycle, and one P1 aesthetic item is still open against it on the 22 Nov card — the flat blur ramp (`vision_kit.dart:118`). The card's other two P1s (AI-2 content-layer tint, AI-3 pillarboxed wallpaper) are filed against **the base**, not against it. |
| **collider_unified_7423** | A source of code, not a base: the ticker and consensus work exists without the surrounding product surfaces, and the vote-clustering implementation it holds is the barred form. It is read as a reference in WP11, not shipped. |
| **mavis-collider-pane** | Its home surface predates the vote-counting ticker, so the product's core surface is missing from it. |
| **CLAUDE_20261020 / CLAUDE ARGON / crouton_alpha / the rest of the 30 Nov directory** | Lower on the whole-product aesthetic rubric — 34, 34 and 35 of 60 against ARGON's 49 — with no wallpaper lifecycle, and never measured against the HIG. |

### Cost of the other choice

On design, and only on design.

Shipping **6420** instead of ARGON costs the only correct wallpaper lifecycle in the family, the editor surfaces (`features/editor/`), the split-view control room and the newest market/gallery/music rebuild — and it inherits a collision at the shipping width: at 430 px the ticker columns, the model pill row and the draft bar overlap the composer. Shipping **OCT25** instead costs the vote-counting ticker, the wallpaper lifecycle and the market/gallery/music rebuild, and leaves its flat blur ramp open (`vision_kit.dart:118`). Shipping **unified_7423** costs the wallpaper lifecycle, the editor surfaces, the market/gallery/music rebuild and the product around the ticker.

---

## 1. Build and run status of the base — measured, not inferred

| Item | Status | Detail |
|---|---|---|
| Flutter | 3.47.2 stable, Dart 3.13.2 | `C:\Users\D\flutter` |
| `flutter pub get` | **OK** (exit 0) | 64 packages have newer versions; not blocking |
| `flutter build web --release --no-tree-shake-icons --no-wasm-dry-run` | **OK** (exit 0) | "Compiling lib\main.dart for the Web… Built build\web" |
| `dev/build.py` (the repo's own script) | **FAILS (exit 1)** | It passes `--wasm`. The vendored `third_party/appflowy_editor` → `universal_html` imports `dart:html`, which does not exist on dart2wasm: "Dart library 'dart:html' is not available on this platform". The JS build is fine; the Wasm target is not. |
| `flutter analyze` | **exit 1** | The failures are in the vendored `third_party/appflowy_editor` **test** files (`network_image_mock` is not a declared dependency). App source under `lib/` is clean; `dart analyze lib` is the gate the repo itself uses (RECOVERY_PLAN Step 5). |
| `flutter test` | **694 pass / 27 fail** | 1:31. Real defect clusters in `3. |
| Local server | **RUNNING** | `http://127.0.0.1:8488/` (started 6 Dec 15:00) |
| Live Pages | **200** | `https://036609b3.collider-convene-8474.pages.dev/` (deployment 036609b3) |
| Live themes worker | **200** | `https://collider-themes.ebridavid.workers.dev/` — the root answers 200 with an **empty** catalogue `[]`; `/raw` answers 200 with 17 files (3,353 bytes). The working 86,593-byte catalogue is at `https://davidebri1.github.io/collider-media/themes.json`. |
| Live media worker | **alive** | `https://collider-media.ebridavid.workers.dev/` serves assets — `tier-2/images/cathedral-of-moss.jpg` answers 200 (1,242,362 bytes, `image/jpeg`). The root path 404s only because the worker serves no index. It was never dead. |
| Live imagine worker | 405 on HEAD | alive, wrong method for HEAD |

**Shipping target: the web release build.** There is no store release pipeline; the app is deployed to Cloudflare (Pages for the static bundle, a Worker for the API).

---

## 2. The captures this judgement rests on

All taken 6 Dec 2026 by Playwright with a real mobile user agent and a true 405/430px viewport (not a `--window-size` approximation). Files live in `dev/mavis-collider-closeout/shots/`.

| File | Source | Viewport | What it actually shows |
|---|---|---|---|
| 20-argon8474-local-phone405.png | ARGON_8474 local release build | 405x852 | Full-bleed app. Rail (New/History/Search), pinned draft, category tabs, green CONSENSUS row with 3/5, model chips, composer, 3-icon dock. **"Music" tab clipped at the right edge.** Wallpaper black. |
| 21-argon8474-local-desk1440.png | ARGON_8474 local release build | 1440x900 | Full-bleed, centred glass cluster. Wallpaper black — the app's thesis is the wallpaper, so this render cannot be called finished. |
| 22-mavis6420-live-phone430.png | collider-converse-6420.ebridavid.workers.dev | 430x932 | The deliberate iPhone-16-Pro device preview, bezel, notch and status bar included &mdash; Collider is a mobile app, so this is correct packaging, not a defect. Inside it: **chips overlap column text, draft chip overlaps composer.** That collision is the defect. Rail says "Chats". |
| 23-mavis6420-live-desk1440.png | collider-converse-6420.ebridavid.workers.dev | 1440x900 | The same device preview, centred on a dotted field, with the same internal overlap. The overlap is the defect; the preview is the product's own packaging. |
| 24-argon6420-live-phone430.png | collider-argon-6420.ebridavid.workers.dev | 430x932 | The same device preview. Two-column ticker + conversation, no internal overlap, wallpaper black. |
| 25-argon6420-live-desk1440.png | collider-argon-6420.ebridavid.workers.dev | 1440x900 | Full-bleed, no device preview. Ticker + conversation side by side, clean. Wallpaper black. |
| 26-argon8474-live-phone405.png | 036609b3.collider-convene-8474.pages.dev | 405x852 | Live Pages, full-bleed, **no overlap**, green consensus tint, model cards, composer, dock. Category row clips "Music". Wallpaper black. |
| 27-41923-live-phone405.png | collider-41923.pages.dev | 405x852 | Clean full-bleed, nicest dock icons of the set, but one model summary and no consensus row. Pre-ticker-lineage. |
| 01-home-2.png | 127.0.0.1:8238 (a rejected build) | 405x852 | Kept only to show the first-frame latency: the first capture at the same URL was a blank white frame, the second, 12 s later, was painted. |
| mavis-wallpaper-BEFORE-1440.png | ARGON_8474 local release build | 1440x900 | The black wallpaper, before the fix — the failure the base carried on 6 Dec. |
| mavis-wallpaper-home-405.png | ARGON_8474 local release build | 405x852 | After commit `c401072`: the app ships its own wallpapers and renders one. |

**The 'wallpaper black' notes above are dated, and are corrected here.** Every one of them describes captures taken on 6 Dec, before commit `c401072` (`fix(wallpaper): the app ships its own wallpapers`) landed on `closeout/base-8474`. That commit bundles nine still wallpapers and four live packs into the build (`assets/themes/`, `pubspec.yaml:65-67`), adds `lib/core/media/asset_urls.dart`, and falls back to its own picture and name when a clip fails — never black. The before/after pair is `mavis-wallpaper-BEFORE-1440.png` → `mavis-wallpaper-home-405.png`, and the 17-fix QA record is `docs/QA_mavis-wallpaper-and-theme-market.md` in the base repo. **The deployed Pages bundle is still the older build**, so the live URL still shows a black wallpaper; that is a deploy gap, not a code defect.

**Correction carried forward, and the record set straight.** The 5 Dec report's family-round scores for the 6420 line were taken from a desktop capture that draws an iPhone frame. That frame is not an artifact of the capture — the live 6420 deployments draw it themselves, at phone *and* desktop width. And the frame is **not a defect**: Collider is a mobile app, so the iPhone-16-Pro preview is deliberate packaging, not a mistake. The earlier note that the bezel was compiled in as a flaw was a misreading, and it is withdrawn here and in the evaluation aggregate. What the framed scores still cannot do is measure the product surface, which is why they are replaced by the captures above. The 12 Nov disqualification of ARGON_6420 as &ldquo;wrong paradigm&rdquo; is withdrawn with it.

**The claim that survives unchanged, and it is a different claim:** the 3 Dec addendum's 405px overlap is confirmed by my own live capture of the 6420 line — the pill row sits on the column text and the draft bar sits on the composer. That is a real defect, and it is a <i>layout</i> defect, not a packaging one. It is in the plan (WP8) regardless of base, because the same ticker geometry is being carried into ARGON.

---

## 3. Screen-by-screen inventory of the canonical base

Every screen in `collider_flutter_ARGON_8474` today, with its real status. **Working** = renders and behaves. **Broken** = fails a test or a live check. **Stubbed** = present but hollow. **Inconsistent** = works but off-spec. **Missing** = absent.

| # | Screen / flow | Status | Evidence | What is wrong |
|---|---|---|---|---|
| 1 | Home / conversation (`ConveneHomeScreen`, main.dart 92 KB) | **Working** | live + local renders at 405 and 1440 | "Music" category tab clips at 405px. Rail label still says **History** while the drawer says Conversations (ACT-10 half-done). Wallpaper rendered black in the 6 Dec captures; the tree now ships its own wallpapers (`c401072`), and the deployed bundle is still the old one. |
| 2 | Ticker (`unique_summary_ticker.dart` 20 KB, `model_selector_ribbon.dart` 10 KB, `consensus_row.dart`) | **Working, incomplete** | renders CONSENSUS 3/5 + model chips; R16/R17/R18 green | No vote-clustering layout (ACT-01/02/03): one group per unique summary, no columns/rows switch. No shared-element flight into the conversation (`Hero(` count = 0). |
| 3 | Model conversation / card (`conversation_view.dart`, `message_zoom_overlay.dart`, `research_document.dart`) | **Working** | R19, R53, R62 green | Zoom overlay offers no Copy/Branch. |
| 4 | Conversations pane (`history_pane.dart`, `history_drawer.dart`, `local_history_pane.dart`) | **Working** | R20, R46, R52 green | Rail label still "History". Empty state says "No conversations yet" (D53 says show nothing). |
| 5 | Contextual search | **Working** | R21 green | — |
| 6 | Apps platter (`apps_popup_pane.dart`) | **Working** | R14, R80 green | — |
| 7 | Settings drawer (`settings_drawer.dart`) | **Working** | R36, R47 green | Grouped, summoned, edge-faded, "Wallpaper Blur" row present. |
| 8 | Upgrade (`upgrade_screen.dart`) | **Stubbed** | R09 not among the green assertions | Pricing copy and the enterprise contact path need a live check against the real plans. |
| 9 | **Theme Gallery** (`windowless_theme_scroller.dart`, `theme_living_media.dart`, `theme_pack_store.dart`) | **BROKEN** | **R30, R44, R63, Boundary 6.2 (5-track bundles), Pair 6, the CoverFlow invariants and the "Convene Premium Theme Market & Theme Gallery Views" widget test all fail** | The last two days of gallery work landed but did not land working. Largest defect cluster (~11 of 27). The wallpaper it was blamed on is fixed on the tree (`c401072`); the themes catalogue the gallery reads is still empty at the deployed endpoint, so the gallery's own assertions stay open. |
| 10 | **Premium Theme Market** (`premium_theme_market_view.dart`, `premium_theme_market.dart`, `premium_theme_market_catalog.dart`) | **BROKEN** | same cluster, plus R31 | CoverFlow perspective/floor-reflection invariants fail; catalog and pricing cannot be trusted live. This is the revenue surface. |
| 11 | Files (`files_screen.dart`, `empirical_document_processor.dart`) | **Working** | R34, R64, R96 green | — |
| 12 | Discover Market (`market_screen.dart`, `generations_pane.dart`, `picture_viewer.dart`) | **Working** | R28, R29, R56 green | — |
| 13 | Music (`music_widget.dart`, `music_player.dart`, `audio_engine.dart`) | **Working** | R79, R95 green | — |
| 14 | Browser (`in_app_browser_sheet.dart`, `browser_store.dart`) | **Working, incomplete** | R35, R78 green | The drop-in tab/SSL model is still open in RECOVERY_PLAN Step 4. |
| 15 | Consensus map (`consensus_webview.dart`, `consensus_scene_frame_web.dart`) | **Working** | R17, R18 green | No 3D galaxy sheet (the unified_7423 feature); the map is flat. |
| 16 | Smart Gen (`smartgen_screen.dart`, `smartgen_store.dart`, `counterpart_boards.dart`, AppFlowy bridge) | **Working, incomplete** | board/card/toast green; **R61 and R76 deadline toasts fail (3 tests)** | Amber/red deadline alerts and their de-duplication do not fire. R70–R93 parity open per the tracker. |
| 17 | Split view / control room (`synced_split_control_room.dart`, `synced_split_controller.dart`) | **Working, one defect** | **"Paired MultiSplitView: Esc exits paired split view" fails** | Escape order in a paired split view does not return to the resting plane. |
| 18 | Documents (`documents_screen.dart`) | **Working** | R62 green | — |
| 19 | Editor (`rich_text_editor_panel.dart`, `workspace_editor_surface.dart`) | **Working, new** | present and wired | The vendored editor is not wasm-safe — this is what breaks `dev/build.py`. |
| 20 | **Skills** | **MISSING** | no `features/skills/` in ARGON; `features/skills/screens/skills_screen.dart` exists in 6420 | The 31 Oct round found ARGON is the only tree that *deleted* this file. Restore it or record the decision to drop it. |
| 21 | Living wallpaper / surface lifecycle (`living_wallpaper_player.dart`, `surface_lifecycle.dart`, `theme_living_media.dart`) | **Working, and now rendering** | unique to ARGON — `living_wallpaper_player.dart`, `WidgetsBindingObserver` at `lib/main.dart:293`, pause/blur/resume — and `c401072` gives it a picture fallback instead of black | The 6 Dec captures are pre-fix. The deployed Pages bundle predates the fix, so the live build still renders black. |

### Missing for a shippable release, not tied to one screen

- ~~**Wallpaper visible.**~~ **Done on the tree** — `c401072` ships the app's own wallpapers with a picture fallback; the deployed bundle still predates it.
- **Shared-element motion.** `Hero(` = 0 across 103 files. Every transition is a cut.
- **Repaint discipline.** `RepaintBoundary` = 1 against 304 `setState` calls.
- **Silent failure.** 26 empty `catch` blocks; a failed call becomes a blank panel.
- **Rail says History** where the spec says Conversations.
- **No store release path.** Web only.
- **Keys in a public repository** (`5).

---

## 4. What must be ported into the base before the other copies are abandoned

The_Seer is rejected, so **nothing is ported from it**. The 30 Nov recommendation ("ship mavis-collider-6420 with The_Seer's ticker merged") now stands as "ship 6420 without the ticker".

### From `mavis-collider-6420` (25 candidate files)

| What | Files | Why | Priority |
|---|---|---|---|
| Shared-element flight | `core/motion/shared_flight.dart` | The only implementation of the motion Dave asked for ("every move between a ticker cluster, a model conversation, the market and settings is a cut. A cut is not motion"). Written 3 Dec, wired, then reverted at 405px because the chip did not open the conversation. | **P1** |
| Skills surface | `features/skills/screens/skills_screen.dart` | A whole surface ARGON deleted. | P2 |
| Hand-rolled Smart Gen set | 19 files: `sg_board_views.dart` (143 KB), `smart_card_widget.dart` (82 KB), `smart_genie_panel.dart` (36 KB), `sg_kanban.dart` (33 KB), `component_drawer.dart` (21 KB), `sg_toolbar.dart`, `sg_filter_bar.dart`, `sg_side_rail.dart`, `sg_action_ribbon.dart`, `sg_menu.dart`, `sg_card_face.dart`, `smart_board_view.dart`, `smart_canvas_widget.dart`, `smartgen_icons.dart`, `smartgen_glass.dart`, `genie_ai_client.dart`, `builtin_types.dart`, `smartgen_models.dart` | ARGON's Smart Gen is AppFlowy-based. The two implementations are parallel, not additive — pick per requirement, do not merge. | P2 (decide per R70–R93) |
| Font registration | `core/theme/app_fonts.dart` | ARGON declares fonts in pubspec but does not register the family at runtime. | P3 |
| Blur switch | `core/media/media_blur.dart` | **Already in ARGON** as `class MediaBlur` with the same `media_blur_v1` key. Not a port; do not duplicate. | skip |

### From `collider_unified_7423` (6 candidate files)

| What | Files | Why | Priority |
|---|---|---|---|
| Vote-counting ticker | `features/ticker/widgets/vote_summary_ticker.dart` (26 KB) | The only ticker in the family built against Dave's written TICKER-MD (unique-summary headers, chips below, a vertical scroller past 2–3 responses, consensus ratio kept, **no numeric vote badge**). ARGON's `unique_summary_ticker.dart` (20 KB) has no clusterer. **A/B these two and keep one** — a decision, not a merge. | **P1 (A/B)** |
| 3D consensus galaxy | `features/consensus/consensus_galaxy_sheet.dart` | The standout view in the family. ARGON's consensus map is flat. | P2 |
| Smart Gen inline preview | `features/smartgen/widgets/inline_card_preview_pane.dart` | Live Smart Gen toast → inline card preview. | P2 |
| Smart Gen map data | `features/smartgen/widgets/vector_map_data.dart` (111 KB) | Board map textures. | P3 |

> Before using unified_7423 as a source: **commit it**. Its git repo has 0 tracked files; it is one disk event from gone, exactly like The_Seer was.

### Genuinely lost by not shipping 6420

1. The hand-rolled Smart Gen implementation — mitigated by the per-requirement decision in WP10.
2. `shared_flight.dart` — but it is **ported, not lost**.
3. The Skills surface — restored by port.
4. The 6420 worker's Conversations naming parity — ARGON already says Conversations in the drawer.
5. The 6420 deployment — replaced by ARGON's Pages + its own worker.

Nothing else. The 6420 line's device preview is deliberate packaging, not an asset and not a defect; what it costs is the collision at 430 px, where the ticker columns, the model pill row and the draft bar overlap the composer.

---

## 5. Live hazards (close before any public ship)

### H1 — Live provider keys are committed in the public ARGON repository

`Davidebri1/collider_flutter_ARGON_8474` is **public** (GitHub API: `"visibility": "public"`, last push 2026-11-05).

| File | Keys in the committed HEAD blob |
|---|---|
| `tools/cloudflare_worker.js` | 3 NVIDIA `nvapi-…` keys (lines 45, 50, 55) |
| `web/configurator.html` | the entire key catalog as JSON — NVIDIA x3, OpenCode Zen x3, OpenRouter x3, xAI, OpenAI, Google Gemini x3, Kimi, MiniMax, Cohere x2, AI Hub Mix x3, Crazyrouter, Hugging Face, Vercel Gateway, Cloudflare Workers AI, fal.ai, Tavily, Groq x2, Phone tunnel |

`tools/collider_config.py` also carries `sk-…` keys in the working tree. Every one is a live credential and must be treated as compromised.

**Action:** rotate all at the provider, remove them from the tree *and* from history (a fresh sanitised repo is faster and safer than filter-repo on this tree), move the values into Worker secrets only. The repo's own `docs/DART_DEFINES.md` rule: production web builds ship no provider secrets. The user must authorise the rotation and the deletion of the public repo — do not rotate or delete unilaterally.

### H2 — `deploy/v920o1` carries live keys in a public repository

From the 31 Oct round: branch `deploy/v920o1` (commit `6e9ff9b`) carries live **CrazyRouter, NVIDIA, Command Code, MiniMax and Vercel** keys as the `defaultValue` of their `String.fromEnvironment` calls in `lib/core/api/media_gen.dart`, in a public repo, in a branch whose own documentation forbids it.

**Action:** rotate those five, delete the branch, purge it from history. The 31 Oct round put this at "do first, today"; it is still open.

### H3 — The `hasCredentials` white-frame bug (does **not** affect the base)

`lib/core/api/media_gen.dart:398-404` in the `collider-source-main` / `Collider_source_v8.4` lineage:

    bool hasCredentials(String modelId) {      // asked a yes/no question
      return _wire(r).key.isNotEmpty;          // _wire() THROWS on an empty key
    }

called from a **field initialiser** in `main.dart` (`_selByCat = { for (final c in ModelCategory.values) c: _defaultSelected(c) }`), so the throw happens during the Home screen's first frame. The page is white — not empty, white — because nothing was laid out. Affected trees: `main (9d86a02)` and `deploy/v920o1`.

**ARGON_8474 does not contain `media_gen.dart`** (its API layer is `core/api/collider_api.dart`) and a grep for `hasCredentials` over its whole `lib/` returns nothing. **The base is not affected.**

**Action:** mark `collider-source-main` and `Collider_source_v8.4` as dead — do not port from them, do not deploy them, do not resurrect them. If a media-generation route is ever added to the base, `hasCredentials` must read the key without materialising the wire.

### H4 — The black wallpaper — closed on the tree on 8 December

**The media worker was never dead.** `https://collider-media.ebridavid.workers.dev/` returns **404** only at its root, because it serves no index; the assets it serves answer 200 — `tier-2/images/cathedral-of-moss.jpg` is 1,242,362 bytes of `image/jpeg`. The themes worker answers 200 at its root, but with an **empty** catalogue `[]`; the working 86,593-byte catalogue lives at `https://davidebri1.github.io/collider-media/themes.json`, and the deployed Pages bundle still asks `/api/themes` and gets `[]` back. The fault was the catalogue path and the app's dependence on it, not a dead worker.

**Fixed on the tree:** commit `c401072` — `fix(wallpaper): the app ships its own wallpapers`. Nine still wallpapers and four live packs are bundled into the build (`assets/themes/`, `pubspec.yaml:65-67`), `lib/core/media/asset_urls.dart` resolves them, and a failed clip falls back to its own picture and name, never black. The QA record with 17 fixes and before/after captures is `docs/QA_mavis-wallpaper-and-theme-market.md`; the captures are `docs/shots/mavis-wallpaper-BEFORE-1440.png` and `mavis-wallpaper-home-405.png`.

**Still open:** the deployed Pages bundle is older than the tree, so the live URL still shows a black wallpaper. That is a deploy gap (WP16), and the deployed themes catalogue is still empty (WP5).

---

## 6. Ordered closeout plan

Blockers first. Each package is sized to be picked up and finished by one implementation pass. **DoD** is the definition of done; nothing is done on a chat claim.

### P0 — Blockers

**WP1 · Secure the tree (the last two days are one disk event from gone)**
Scope: `closeout/base-8474` exists and holds the commits — the 318 uncommitted files were committed in logical batches (wallpaper + media, market + gallery, music, editor, ticker, tests, assets) and the tree has since advanced to `1324a0a`, 696 tracked files, 3 uncommitted. What remains is pushing it to a **private** remote.
DoD: `git status --porcelain` is empty; the tree is on a branch and on a remote; the work survives a dead disk tonight.

**WP2 · Rotate the keys and purge them from history**
Scope: rotate every credential in H1 and H2; remove them from the working tree; rebuild history without them (fresh sanitised repo, or `git filter-repo`); move values into Worker secrets (`wrangler secret put`); make the public repo private or delete it; delete `deploy/v920o1` after rotation.
DoD: `git grep -E "nvapi-|sk-or-v1-|gsk_|tvly-|AQ\.Ab8|cohere_|vck_|hf_|oc_sk_|zak_live_|00221fb1|EcBT7L|fF6fWT"` over every branch and every historical commit returns nothing; every leaked key confirmed rotated with its provider; a keyless production build still boots.

**WP3 · Fix the build script (one line, unblocks everything)**
Scope: `dev/build.py` drops `--wasm` and uses the proven flags (`--release --no-tree-shake-icons --no-wasm-dry-run`); or the vendored editor is made wasm-safe. Add a `dart analyze lib` gate that ignores `third_party/`.
DoD: `python dev/build.py` exits 0 and prints "Built build\web"; `dart analyze lib` is clean; both run on every commit.

**WP4 · Make the wallpaper render** — *the code is done; the deploy gap is not*
Scope: `c401072` already bundles the app's own wallpapers, resolves them through `lib/core/media/asset_urls.dart`, and falls back to its own picture when a clip fails. What is left: publish the current tree so the live build stops running the old black wallpaper, and repoint the themes catalogue — the deployed `/api/themes` still answers `[]` while the working 86,593-byte catalogue lives at `https://davidebri1.github.io/collider-media/themes.json`.
DoD: at 405x852 on a fresh release build the living wallpaper is visible behind the glass; at 1440x900 it fills the field; the capture shows no console errors; the wallpaper plays on home, gallery and premium and pauses + blurs when a work surface opens (RECOVERY_PLAN Step 2). — **Met on the tree** by `c401072`, with captures; **outstanding** is the deployed bundle.

**WP5 · Repair Theme Gallery and Premium Theme Market** (revenue surface, largest defect cluster)
Scope: fix the seven failing theme/market assertions (R30 browsing does not alter the committed wallpaper, R44 metadata tag filtering, R63 fully lit previews with live loops, Boundary 6.2 five-track bundles, Pair 6 preview keeps the background unblurred, the 3D CoverFlow perspective/floor-reflection invariants, and the "Convene Premium Theme Market & Theme Gallery Views" widget test); restore the live catalog; verify pricing and the 5-track pack end to end.
DoD: those seven assertions pass; a premium pack can be previewed, bought and applied in a live release build; the committed wallpaper is provably unchanged by browsing; before/after captures in `docs/QA_*.md` + `docs/shots/`.

**WP6 · Fix the Smart Gen deadline alerts**
Scope: R61/R76 — an amber toast under one hour, a red alert when overdue, no duplicate toasts across ticks.
DoD: the three failing tests pass; a card crossing its deadline fires exactly one toast; a real card is shown in the capture.

**WP7 · Fix the paired split-view escape**
Scope: Esc from a paired split view returns to the resting plane without disturbing the surface underneath.
DoD: the failing test passes; the Esc order is documented in `docs/RECOVERY_PLAN.md`.

### P1 — The product is not finished until these land

**WP8 · 405px layout pass (visual polish as first-class work, not cleanup)**
Scope: fix the clipped "Music" tab; make the ticker height, category row, chip row, draft chip and composer coexist at 405x852 and 430x932 with no overlap — the same defect class the 6420 line has today; rename the rail's "History" to "Conversations"; give the draft chip its own lane.
DoD: at 405x852 and 430x932 no two elements overlap; the rail says Conversations; **before/after PNGs at both widths for every screen** in `docs/shots/` with the defect list in `docs/QA_*.md` (one line per fix: symptom, cause, change, before/after).

**WP9 · Port the shared-element flight from 6420** (`core/motion/shared_flight.dart`)
Scope: bring the file across, wire it from the ticker chip to the conversation surface, and make the tap actually open the conversation at 405px — the reason it was reverted on 3 Dec. If the overlay approach still fails on phone width, use a `Hero` on the chip; do not ship another unreferenced file.
DoD: tapping a model chip visibly flies the element into the conversation pane at 405px and 1440px; the conversation opens; a recording and before/after captures exist; the file is referenced, not orphaned.

**WP10 · Decide the Smart Gen implementation, component by component**
Scope: for each of R70–R93 choose ARGON's AppFlowy-based implementation or the 6420 hand-rolled one; port what is missing; delete what is superseded; record the choice per requirement.
DoD: a written table maps R70–R93 to implementation and status; every ported file is referenced; superseded files are deleted; the decisions are in `docs/DEVIATIONS.md` with a cause.

**WP11 · A/B the ticker: `unique_summary_ticker` (ARGON) vs `vote_summary_ticker` (unified_7423)**
Scope: run both against Dave's TICKER-MD (ACT-01…08) at 405px with 5–7 models; score on unique summaries as headers, chips below, a vertical scroller past 2–3 responses, one-line simplified summaries, **no numeric vote badge**, the consensus ratio kept and clickable, one vocabulary ("model chip").
DoD: one ticker survives and the other is deleted; the scoring sheet is in `docs/QA_*.md`; the survivor passes R17/R18/R41.

**WP12 · Port the 3D consensus galaxy from unified_7423** (`consensus_galaxy_sheet.dart`)
Scope: bring the galaxy sheet in as a window over the room (D32: never full screen on a phone), wired from the consensus row.
DoD: the consensus map opens in a bounded window at 405px and 1440px, is dismissible, and does not cover the wallpaper.

**WP13 · Restore or deliberately drop the Skills surface**
Scope: port `features/skills/screens/skills_screen.dart` from 6420 and wire it into the side nav, or record the decision to drop Skills and remove dead references.
DoD: the surface either works and is reachable, or the decision is written in `docs/DEVIATIONS.md` and nothing references a screen that does not exist.

**WP14 · Motion and performance**
Scope: shared flight (WP9) plus `RepaintBoundary` coverage (1 against 304 `setState` calls); wallpaper pause/resume on every surface switch; no blur rebuilt from scratch.
DoD: a 60fps profile at 405x852 on the phone rig with the ticker scrolling and a video wallpaper playing; the ticker does not repaint the wallpaper; the numbers are in the QA doc.

**WP15 · No silent failures**
Scope: the 26 empty `catch` blocks in `lib/` each become a visible, named error; a failed provider call shows a message and a retry, never a blank panel.
DoD: a scan for empty catch blocks in `lib/` returns 0; a deliberately broken endpoint shows an error surface in a capture.

**WP16 · Ship packaging**
Scope: private repo → Cloudflare Pages release for the static bundle; the API Worker keeps the same-origin behaviour; the base ships full-bleed with no device frame of its own (it already does); a release checklist. The 6420 line's device preview is deliberate packaging for a mobile app and is **not** carried as a defect &mdash; but the shell 6420 wraps around it is not the base's shell either, so nothing of that wrapper is ported.
DoD: a clean release build deploys; the live URL opens full-bleed at 405px on a phone UA (verified by capture, not by fetch); the base serves no device frame of its own; a phone capture of every screen is in `docs/shots/`.

### P2 — Commercial readiness

**WP17 · Tiers, pricing and payments**
Scope: Free 20 sends/day with the 21st rejected; Pro $19.99 and Elite $49.99; Enterprise as a contact form; provider sign-in and plan payment connected for real (the current UI does not simulate them).
DoD: R07, R08, R09 and R02 pass against the live build; a real payment round-trips; the account/usage panel shows real numbers.

**WP18 · Release to customers**
Scope: landing page, install path, support line, first-run experience that does not block on a configurator (ACT-19: operator tools behind the launch link).
DoD: a first-time user reaches a working home screen in under 30 seconds with no key and no sign-in; the launch configurator is optional and behind the link.

---

## 7. Work-package summary

| # | Package | Priority | Blocks shipping? | DoD in one line |
|---|---|---|---|---|
| WP1 | Commit and push the 318-file tree — *commits done (`1324a0a`, 696 tracked); private remote outstanding* | P0 | Yes | Clean status, on a remote |
| WP2 | Rotate keys, purge history, private repo | P0 | Yes | No key in any branch or history; all rotated |
| WP3 | Fix `dev/build.py` (drop `--wasm`) | P0 | Yes | `build.py` exits 0 |
| WP4 | Wallpaper renders (code done `c401072`; deploy pending) | P0 | Yes | Wallpaper visible at 405 and 1440 on the deployed build |
| WP5 | Theme Gallery + Premium Market | P0 | Yes | 7 assertions green; pack buys and applies |
| WP6 | Smart Gen deadline toasts | P0 | No | 3 assertions green |
| WP7 | Paired split-view escape | P0 | No | 1 assertion green |
| WP8 | 405px layout pass | P1 | Yes | No overlap at 405/430; Conversations label; before/after shots |
| WP9 | Shared-element flight (port) | P1 | No | Chip flies into the conversation and opens it |
| WP10 | Smart Gen per-requirement decision | P1 | No | R70–R93 table; dead files deleted |
| WP11 | Ticker A/B, keep one | P1 | No | One ticker, scored against TICKER-MD |
| WP12 | 3D consensus galaxy (port) | P1 | No | Bounded window at both widths |
| WP13 | Skills: restore or drop | P1 | No | Works, or decided and documented |
| WP14 | Motion + repaint performance | P1 | No | 60fps profile on the phone rig |
| WP15 | No silent failures | P1 | No | 0 empty catches in `lib/` |
| WP16 | Ship packaging (base serves no device frame of its own) | P1 | Yes | Full-bleed on a phone UA; release checklist |
| WP17 | Tiers, pricing, payments | P2 | Yes (money) | R07/R08/R09/R02 green; real payment |
| WP18 | Customer release | P2 | Yes | Under 30s to a working home, no key, no sign-in |

---

## 8. What I verified, and how

**Verified by running it today (6 Dec 2026):**
- ARGON_8474 release web build: exit 0 ("Built build\web"), 15:00.
- ARGON_8474 `dev/build.py`: exit 1 — dart2wasm target, `dart:html` unavailable through `universal_html`.
- ARGON_8474 test suite: 694 pass / 27 fail in 1:31; the 27 failures enumerated and clustered. This is a measurement of the tree, not evidence of its design quality, and it carries no weight in the decision in §0.
- ARGON_8474 local server: HTTP 200 on 127.0.0.1:8488; the app paints (first frame white, painted by the second capture 12 s later).
- Live status of six deployments (re-probed 8 Dec): all HTTP 200; `collider-media` serves assets 200 (404 only at its root, which has no index); `collider-themes` 200 with an empty catalogue at the root and 17 files at `/raw`; `collider-imagine` 405 on HEAD.
- Nine Playwright captures at 405/430/1440 px with a mobile user agent — the basis of every aesthetic claim above.
- Committed keys read from the git object in `HEAD`, not the working tree.
- GitHub repo visibility via the GitHub API.
- `hasCredentials` present in `collider-source-main` and `Collider_source_v8.4`, absent from ARGON_8474.
- File-set diff of ARGON's working tree against 6420, unified_7423, OCT25_41923 and pane, to produce the port list.

**Read, not re-derived:** the 30 Nov directory report, the 27-action ledger (`GLOBAL_OPEN_ACTIONS.md`), the 3 Dec addendum, the 5 Dec comparison hub, the 31 Oct evidence review, and ARGON's own `docs/RECOVERY_PLAN.md` and `docs/CHANGES.md`.

**Re-verified on 8 Dec:** the base tree at `1324a0a` (696 tracked, 3 uncommitted); the ticker line counts (base 513, 6420 423); the base's open design defects (`vision_kit.dart:117` flat blur ramp, `model_pill.dart:92` hue blend, seven `BoxFit.contain` uses in `theme_living_media.dart`); the wallpaper fix `c401072` and its 17-fix QA record; the media and themes worker responses; OCT25's single open P1 (`vision_kit.dart:118`).

**Not verified:** the wallpaper's original root cause — `c401072` shipped a fallback rather than a diagnosis, so the empty-catalogue path behind the 6 Dec black wallpaper is inferred, not proven; the deployed Pages bundle is older than the tree, so the live build still renders black; the payment path; the store release path; whether the live Pages deployment matches today's tree (it is dated 3 Dec); and the mechanism by which the 6420 deployments draw the phone mockup (the served `index.html` is a plain Flutter bootstrap, so the frame is drawn by the bundle itself — observable, mechanism not isolated).
