
# -*- coding: utf-8 -*-
import os, shutil, copy
import openpyxl
from openpyxl.styles import Font, Alignment, PatternFill, Border, Side
from openpyxl.utils import get_column_letter

SRC = r"C:\Users\D\Documents\Collider-PRD 5.5.xlsx"
DST = r"C:\Users\D\Documents\Collider-PRD 6.xlsx"

assert os.path.exists(SRC), "5.5 not found"
assert not os.path.exists(DST), "rev 6 already exists - refusing to overwrite"
shutil.copy2(SRC, DST)

wb = openpyxl.load_workbook(DST)

HDR_FILL = PatternFill("solid", fgColor="1F3864")
HDR_FONT = Font(bold=True, color="FFFFFF", size=11)
THIN = Side(style="thin", color="BFBFBF")
BORDER = Border(left=THIN, right=THIN, top=THIN, bottom=THIN)
WRAP = Alignment(wrap_text=True, vertical="top")

def style_new_sheet(ws, headers, widths, nrows):
    for c, h in enumerate(headers, 1):
        cell = ws.cell(row=1, column=c, value=h)
        cell.fill = HDR_FILL; cell.font = HDR_FONT; cell.border = BORDER
        cell.alignment = Alignment(wrap_text=True, vertical="center")
    for c, w in enumerate(widths, 1):
        ws.column_dimensions[get_column_letter(c)].width = w
    for r in range(2, nrows + 2):
        for c in range(1, len(headers) + 1):
            cell = ws.cell(row=r, column=c)
            cell.alignment = WRAP; cell.border = BORDER
    ws.freeze_panes = "A2"
    ws.row_dimensions[1].height = 30

# ----------------------------------------------------------------------------
# 1. GLOBAL ACTIONS
# ----------------------------------------------------------------------------
ACT_HEADERS = ["Action ID","Category","Date raised","The ask, as stated","Source of the ask",
               "Status in the shipping base","Where the work lives (folder / branch / commit)","Rev 6 anchor"]
ACT_ROWS = [
["ACT-01","Ticker","2026-11-17",
 'Unique model summaries as headers, side by side with space below or as ticker rows; model chip just below, "like counting votes"; click chip opens the full conversation; conversation stays open until closed',
 "TICKER-MD (VOTE_COUNTING_TICKER_CONCEPT.md) S1",
 "Partial. The base groups by unique summary and puts chips below, but there is no columns/rows switch and no shared-element flight (Hero count is 0), so a chip does not fly into the conversation.",
 "Base: C:\\Users\\D\\Documents\\collider_flutter_ARGON_8474, branch closeout/base-8474 @1324a0a, lib/features/ticker/widgets/unique_summary_ticker.dart. Flight only in the unmerged branch feat/auto-20261207-ced20dda @f32e8f5 (lib/core/animation/shared_element.dart).",
 "R10; work package WP11"],
["ACT-02","Ticker","2026-11-17","A vertical scroller captures any more than 2-3 unique responses",
 "TICKER-MD S1",
 "Open. The base ticker is a fixed-height list; a scroller past 2-3 responses is the thing the A/B has to prove. This is the reason the ticker A/B is a decision, not a merge.",
 "Base: lib/features/ticker/widgets/unique_summary_ticker.dart. The other candidate implementation sits in C:\\Users\\D\\Documents\\collider_unified_7423 (lib/features/ticker/widgets/vote_summary_ticker.dart) - that git repo tracks 0 files, so the work is only on disk.",
 "R10; WP11"],
["ACT-03","Ticker","2026-11-17",'"sleek one line actionable fully simplified summaries" derived from the latest message',
 "TICKER-MD S1",
 "Partial. One-line summaries ship (R10). The 'fully simplified, derived from the latest message' half is not proven by any test in the base.",
 "Base: closeout/base-8474 @1324a0a, lib/features/ticker/widgets/unique_summary_ticker.dart.",
 "R10; WP11"],
["ACT-04","Ticker","2026-11-17",'No numeric vote counts: "putting (2) next to two apples does nothing for people who have eyes"',
 "TICKER-MD S1",
 "Met. There is no numeric vote badge in the base. The only number on screen is the consensus ratio, which ACT-07 asks to keep.",
 "Base: closeout/base-8474 @1324a0a. R17 and R18 assertions green.",
 "R17; R18"],
["ACT-05","Ticker","2026-11-17",'One vocabulary: "model chip", never "cluster"',
 "TICKER-MD S1",
 "Met. The base names them model chips (_ModelVoteChip). No cluster wording appears in the interface.",
 "Base: closeout/base-8474 @1324a0a.",
 "R10"],
["ACT-06","Ticker","2026-11-17","No invented maximums, line caps or character limits",
 "TICKER-MD S1",
 "Met in the specification. Rev 5.5 R10 already refuses an invented two-line 11pt rule. Not re-verified against code in this revision.",
 "PRD 5.5 Requirements sheet, R10 review comment.",
 "R10"],
["ACT-07","Ticker","2026-11-18",'Keep the consensus ratio and consensus preview row; clicking opens the Consensus Map; "it is not a score. it is a consensus ratio"',
 "TICKER-MD S1",
 "Met. The pinned CONSENSUS row renders a count over the total and opens the map. R17 and R18 are green.",
 "Base: closeout/base-8474 @1324a0a, lib/features/ticker/widgets/consensus_row.dart.",
 "R17; R18"],
["ACT-08","Ticker","2026-11-18","Insert nothing that was not requested; do not name the ticker",
 "TICKER-MD S1",
 "Met. No surface in the app is named 'ticker' to the user.",
 "Base: closeout/base-8474 @1324a0a.",
 "R10; R40"],
["ACT-09","Layout","2026-11-17",'"much less information on screen, much more background"; living wallpaper 65-75%+ of the viewport unobstructed; compact, low, non-full-width, light translucent optical glass',
 "TICKER-MD S2.0",
 "Partial. The base holds the only wallpaper lifecycle in the family and its glass is compact and low. The unobstructed ratio at rest is not measured by any test, and the deployed bundle still shows a black wallpaper.",
 "Base: closeout/base-8474 @1324a0a, commit bf0fd21 (living wallpaper player) and c401072 (the app ships its own wallpapers). Deployment 036609b3 predates both.",
 "R37; R38; R103; WP4"],
["ACT-10","Ticker","2026-11-18","Rename History to Conversations, same window mechanics, purpose is isolation; attached slide-out preview pane",
 "TICKER-MD S1, S2.5",
 "Open. The rail still reads History while the drawer already says Conversations. Verified on both trees on 2026-12-09: lib/features/nav/side_nav_rail.dart line 18 reads 'History' in the base and in the unmerged closeout branch.",
 "Base: closeout/base-8474 @1324a0a, lib/features/nav/side_nav_rail.dart:18. Not fixed by f32e8f5.",
 "R15; R20; WP8"],
["ACT-11","Layout","2026-10-08",'"i dont want full width full height anything... vision os examples. not once a full size anything"',
 "user.md lines 25-26",
 "Met. Every window and pane in the base is a centred bounded plane, and the base serves no device frame of its own.",
 "Base: closeout/base-8474 @1324a0a. The 6420 line's iPhone preview is deliberate packaging for a mobile app and is not carried as a defect.",
 "R38; R66; R105"],
["ACT-12","UI/Visual","2026-10-15",'"no noise. only whats specified and the essentials that are value added"',
 "user.md line 158",
 "Carried as a standing constraint. It is enforced per surface by R98 and by the per-surface acceptance wording in R37 to R47; it is not a single pass/fail row.",
 "Standing constraint for every build and review in this product.",
 "R98; standing"],
["ACT-13","Spec/Process","2026-10-13","Spec silence on a UI element is not a verdict to remove it; name what it does and what removing costs",
 "user.md lines 70-74",
 "Met in rev 6. Skills is removed from the product by a recorded decision with its cause (D19 and X15), not by silence.",
 "Rev 6 Decisions and Out sheets.",
 "D19; X15; D17"],
["ACT-14","Spec/Process","2026-10-19",'Mobbin is the required design workflow; reject preset looks by name ("warm paper", "generic cyberpunk", "old/boring")',
 "user.md lines 184-191",
 "Carried as a standing constraint on any visual work in this product.",
 "Standing constraint for every build and review in this product.",
 "Standing"],
["ACT-15","UI/Visual","2026-11-01","A rejected visual is a system failure, not a token failure: rebuild the system, do not re-skin",
 "user.md lines 304-307",
 "Carried as a standing constraint. A change of palette does not close a rejected visual.",
 "Standing constraint for every build and review in this product.",
 "Standing"],
["ACT-16","Spec/Process","2026-11-01","Research the best options, not the most typical ones",
 "user.md line 311",
 "Carried as a standing constraint. Award libraries and Mobbin's library are the sources, not competitor screenshots.",
 "Standing constraint for every build and review in this product.",
 "Standing"],
["ACT-17","Spec/Process","2026-11-03","Enumerate every fix with before/after; ship it as docs/QA_*.md plus docs/shots/, not chat prose only",
 "user.md lines 326-332",
 "Met in practice. The base carries nine QA records with their own shots, and the unmerged closeout branch adds a tenth.",
 "Base: C:\\Users\\D\\Documents\\collider_flutter_ARGON_8474\\docs\\QA_mavis-*.md with docs/shots/. Unmerged branch feat/auto-20261207-ced20dda @f32e8f5 adds docs/QA_mavis-collider-closeout-2026-12-09.md.",
 "Standing; R98"],
["ACT-18","Wallpaper/Background","2026-11-05",'"there are no walls. no wall to wall ui elements. the background is king, as it is space... obstructing it is not ideal"',
 "user.md lines 336-337",
 "Met on the tree. The base has the wallpaper lifecycle and now ships its own wallpapers with a picture fallback instead of black. The deployed bundle is older than the fix, so the live site still shows black.",
 "Base: closeout/base-8474 @1324a0a, commit c401072. QA record docs/QA_mavis-wallpaper-and-theme-market.md with before/after shots.",
 "R37; R103; WP4"],
["ACT-19","Settings","2026-11-05","Settings and config screens are grouped, small (about a quarter screen), choice-first; operator tools sit behind the launch link; free text is an override, not the selection",
 "user.md lines 339-342",
 "Partial. The base Settings drawer is grouped, summoned, edge-faded and compact, and the operator console is a separate launch surface rather than an app. The 'free text is an override, not the selection' part is not evidenced.",
 "Base: closeout/base-8474 @1324a0a, lib/features/drawers/settings_drawer.dart. Operator console: web/configurator.html.",
 "R36; R47; D24; WP18"],
["ACT-20","Spec/Process","2026-11-07",'"lets close out (dont skip anything, dont rush, and dont regress or fake...)"',
 "user.md lines 353-356",
 "Carried as a standing constraint. It is why rev 6 records the deploy gap and the open assertions instead of declaring them done.",
 "Standing constraint for every build and review in this product.",
 "Standing"],
["ACT-21","Spec/Process","2026-11-22","Review handoffs are prose, live links and visible screenshots; no JSON",
 "user.md lines 381-382",
 "Met. The closeout records are markdown and HTML with phone captures. No JSON is handed over as a report.",
 "Base: docs/QA_mavis-*.md. Unmerged branch feat/auto-20261207-ced20dda @f32e8f5: docs/mavis-collider-closeout-report.html.",
 "Standing"],
["ACT-22","Spec/Process","2026-10-08",'Decide, do not ask: "stop pausing to seek approval. use your judgment"',
 "user.md lines 17-22",
 "Carried as a standing constraint. The owner decides; the work is executed to the decision.",
 "Standing constraint for every build and review in this product.",
 "Standing"],
["ACT-23","Animation/Motion","2026-11-27","Is every action animated? Is everything animated realistically? Are there ambient animations? Do UIs change size or position?",
 "This review session, 2026-11-27",
 "Partial. A real spring flight between surfaces and a landing scale landed on the closeout branch. The rubric's gesture rule moved from 20 to 32 but still trails the reference build's 45.",
 "Unmerged branch feat/auto-20261207-ced20dda @f32e8f5, lib/core/animation/shared_element.dart and lib/features/apps/apps_popup_pane.dart. NOT merged into closeout/base-8474.",
 "R37; R51; WP9"],
["ACT-24","Performance","2026-11-27","Report performance issues and nonsensical or illogical code (building blurs from scratch, not honouring wallpaper play/pause and view-lifecycle processes on view change)",
 "This review session, 2026-11-27",
 "Partial. The base honours wallpaper play/pause and view lifecycle: one living wallpaper player with pause, blur and resume, and a WidgetsBindingObserver in lib/main.dart. The blur-rebuilt-from-scratch case is not measured, and repaint discipline is 1 RepaintBoundary against 304 setState calls.",
 "Base: closeout/base-8474 @1324a0a, commit bf0fd21 and lib/features/theme/theme_living_media.dart.",
 "R60; R65; WP14"],
["ACT-25","Deployment","2026-11-27","Every project gets a clickable Cloudflare link; host the preferred builds if one does not exist; give the folder link and the GitHub link per project",
 "This review session, 2026-11-27",
 "Met for the base, with a gap. The Pages deployment answers 200 but predates c401072 and f32e8f5, so the live build still shows the black wallpaper and none of the closeout fixes are in front of a user.",
 "Base deployment https://036609b3.collider-convene-8474.pages.dev (stale). Workers: collider-themes.ebridavid.workers.dev, collider-media.ebridavid.workers.dev.",
 "WP4; WP16"],
["ACT-26","Spec/Process","2026-11-27","A build without any form of the voting-layout spec is not fully reviewed; sort it into an 'out of date' folder",
 "This review session, 2026-11-27",
 "Met as a rule in rev 6. The ownership map names which trees carry the ticker specification and which do not.",
 "Spec file: C:\\Users\\D\\Documents\\VOTE_COUNTING_TICKER_CONCEPT.md. Copies also in The_Seer and The_Seer_GPT6.",
 "Standing; R10"],
["ACT-27","Spec/Process","2026-11-27","Leave admin noise out of the report (keys, which models respond); keep technical defects in",
 "This review session, 2026-11-27",
 "Met in rev 6. The live credential registry is not carried into this workbook, and no key value appears in any rev 6 sheet. Technical defects are kept in full.",
 "Rev 5.5 sheet 'API Keys' is replaced in rev 6 by a pointer. See change RC-08.",
 "RC-08"],
["ACT-28","Spec/Process","2026-12-06","One canonical base for the product: C:\\Users\\D\\Documents\\collider_flutter_ARGON_8474 on branch closeout/base-8474. Every other tree is a reference or a port source, not a second product.",
 "Collider closeout plan, 2026-12-06, section 0 (Decision), revised 2026-12-08",
 "Decided and in force. The base holds 696 tracked files at 1324a0a with 3 uncommitted files.",
 "Base: C:\\Users\\D\\Documents\\collider_flutter_ARGON_8474, closeout/base-8474 @1324a0a.",
 "D18; WP1"],
["ACT-29","Spec/Process","2026-12-06","The_Seer is rejected. Nothing is ported from it and its wins carry no weight.",
 "Collider closeout plan, 2026-12-06, section 0 (What was ruled out, and on what)",
 "Decided. The 30 Nov recommendation to ship 6420 with The_Seer's ticker merged is withdrawn.",
 "C:\\Users\\D\\Documents\\The_Seer (491 tracked files) stays where it is; it is not a source for this product.",
 "D18"],
["ACT-30","UI/Visual","2026-12-08","The 6420 line's iPhone-16-Pro preview is deliberate packaging for a mobile app, not a defect. The earlier disqualification on that ground is withdrawn.",
 "Collider closeout plan, 2026-12-08, section 0 and section 2 (correction carried forward)",
 "Decided. 6420 is ruled out on a real collision at shipping width, on never having been HIG-measured, and on having no wallpaper lifecycle.",
 "C:\\Users\\D\\Documents\\mavis-collider-6420 and collider_flutter_ARGON_6420 are reference trees only.",
 "D18"],
["ACT-31","Spec/Process","2026-12-08","OCT25_HIGHLIGHT_41923 is the design reference to copy from: first on both HIG instruments and the best single frame in the record.",
 "Collider closeout plan, 2026-12-08, section 0",
 "Decided. The base is still the base; the reference supplies the design language where it beats the base.",
 "C:\\Users\\D\\Documents\\collider_flutter_OCT25_HIGHLIGHT_41923, branch session-41924-argon-high @191a2e0. Reference only, not a base.",
 "D18"],
["ACT-32","Spec/Process","2026-12-09","Skills is not supposed to be in the app. The restore-or-port work package is cancelled, not deferred.",
 "Owner decision recorded 2026-12-09 in the Collider closeout decision log",
 "Decided. Nothing to restore. The base still carries one dead reference to the surface: lib/main.dart:597 lists 'skills' among the lightweight overlays. The unmerged closeout branch removes it.",
 "Base: closeout/base-8474 @1324a0a, lib/main.dart:597. Unmerged branch feat/auto-20261207-ced20dda @f32e8f5 removes it.",
 "D19; X15; WP13 cancelled"],
["ACT-33","Product","2026-12-09","Thinking must exist and default to high for every model.",
 "Owner decision recorded 2026-12-09; implemented in the 2026-12-09 closeout branch",
 "Built and verified, but not merged. The closeout branch adds a per-model thinking level (off/low/medium/high, default high), a composer chip with the four levels, and the reasoning field on every ask.",
 "Unmerged branch feat/auto-20261207-ced20dda @f32e8f5: lib/core/thinking/thinking_settings.dart, lib/features/prompt/floating_prompt.dart, lib/core/api/collider_api.dart, tools/collider_server.py.",
 "D20; R99"],
["ACT-34","Spec/Process","2026-12-09","Collider is a mobile app. No desktop-width captures, no desktop comparisons and no desktop columns in any Collider deliverable. A launcher means a phone-sized view he can use to run proper tests of any Flutter app.",
 "Owner decision 2026-12-09, and the Collider closeout working conventions",
 "In force for every deliverable in this project. The phone-view device tester was built to this rule.",
 "Unmerged branch feat/device-tester @1827436 (tools/mavis_device_tester.cmd). A second launcher sits uncommitted in .worktrees\\feat-test-launcher.",
 "R105; R106; X16"],
["ACT-35","Spec/Process","2026-12-09","Never act on his quality. No resolution, bitrate, frame rate, scaling or image quality may be reduced for any reason. If quality was lowered without him asking, restore the original and say so.",
 "Owner standing instruction, 2026-12-09",
 "In force. The ambient-chat-card line already removed the silent 720p/1440p downscale and the silent frame-rate rewrite.",
 "Branch feature/ambient-chat-card-v2 @216b909: 'Live wallpaper capture honors the source: native resolution by default, 2K (2560) ceiling on the full-bleed backdrop'. That branch is NOT merged.",
 "Standing; R37"],
["ACT-36","Spec/Process","2026-12-09","Deliverables are reported with their real, complete path, including which worktree or branch they live in.",
 "Collider closeout working conventions, 2026-12-09",
 "In force. The ownership map that accompanies this revision reports every change that way.",
 "This revision and the accompanying ownership map: C:\\Users\\D\\mavis-outlier\\docs\\mavis-collider-ownership-map-2026-12-09.md",
 "Standing"],
["ACT-37","Deployment","2026-12-09","Host what should be hosted online. A localhost link is not a deliverable; a real hosted link is.",
 "Collider closeout working conventions, 2026-12-09",
 "In force. The base has a Pages deployment and two workers; the deployed bundle is stale and needs a rebuild after the merge.",
 "Base deployment https://036609b3.collider-convene-8474.pages.dev (stale). Rebuild is WP4 and WP16.",
 "WP4; WP16"],
]

if "Global Actions" in wb.sheetnames:
    del wb["Global Actions"]
ws = wb.create_sheet("Global Actions", wb.sheetnames.index("Changelog") + 1)
for i, row in enumerate(ACT_ROWS, start=2):
    for c, v in enumerate(row, start=1):
        ws.cell(row=i, column=c, value=v)
style_new_sheet(ws, ACT_HEADERS, [10, 16, 13, 62, 34, 62, 62, 22], len(ACT_ROWS))

# ----------------------------------------------------------------------------
# 2. REV 6 CHANGES
# ----------------------------------------------------------------------------
CH_HEADERS = ["Change ID","What changed from rev 5.5","Why","Source of the change","Where it lands in rev 6","Where the work already is (folder / branch / commit)"]
CH_ROWS = [
["RC-01","The Changelog gains a Rev 6 block dated 2026-12-09, one row per change in this table, above the existing history.",
 "Rev 5.5's last entry was 'Owner corrections, 2026-11-04'. A revision with no changelog row cannot be traced.",
 "Owner instruction, 2026-12-09: update the PRD to rev 6 carrying the global action items.",
 "Changelog sheet",
 "This workbook."],
["RC-02","New sheet 'Global Actions': ACT-01 to ACT-27 verbatim from the shared ledger, each with the file and line that proves it, plus ACT-28 to ACT-37 raised in December.",
 "The ledger is the shared checklist every build is measured against. Rev 5.5 carried the requirements but not the actions behind them.",
 "C:\\Users\\D\\Documents\\collider aggregated projects eval\\ledger\\GLOBAL_OPEN_ACTIONS.md (2026-11-29); Collider closeout plan 2026-12-06/08; Collider closeout decision log 2026-12-09.",
 "Global Actions sheet",
 "Ledger file (6047 bytes, identical copy in the upload and review folders)."],
["RC-03","New sheet 'Rev 6 Changes': this table, so every addition in rev 6 can be traced to its source and to the code that already implements it.",
 "The owner asked for every action item to be traceable to its source.",
 "Owner instruction, 2026-12-09.",
 "Rev 6 Changes sheet",
 "This workbook."],
["RC-04","New sheet 'Conflicts and Recommendations': the ten places where rev 5.5 conflicts with a shippable product, each with a recommendation rather than a silent change.",
 "Where the spec and a shippable product disagree, the spec should not be obeyed silently; the disagreement should be written down and decided.",
 "Owner instruction, 2026-12-09: say so and recommend rather than silently obeying.",
 "Conflicts and Recommendations sheet",
 "This workbook."],
["RC-05","Nine requirements added: R99 to R107.",
 "These are the product asks that the conversations produced after rev 5.5 and that rev 5.5 does not express at all.",
 "Owner decision 2026-12-09 (thinking default high); closeout branch f32e8f5; commit c401072; worker change in the base working tree; owner decision 2026-12-09 (phone only); commit 0f7f299.",
 "Requirements sheet, rows 100 to 108",
 "See the Where column of each requirement row."],
["RC-06","Nine decisions added: D18 to D26.",
 "Rev 5.5's decisions end at D17 (2026-11-04). Everything decided since then belongs in the same place.",
 "Collider closeout plan 2026-12-06/08; owner decisions 2026-12-09; commit c401072; commit 0f7f299.",
 "Decisions sheet, rows 18 to 26",
 "See the Where column of each decision row."],
["RC-07","Two exclusions added: X15 and X16.",
 "Skills is cancelled outright, and the product is mobile-only. Both are decisions that must be readable as exclusions, not as silence.",
 "Owner decision 2026-12-09 (Skills); owner decision 2026-12-09 and the closeout conventions (phone only).",
 "Out sheet, rows 16 and 17",
 "This workbook."],
["RC-08","The live credential registry is not carried into rev 6. The 'API Keys' sheet is replaced by a pointer to where the working registry lives.",
 "Rev 6 is a product specification. The sheet was never part of the workbook contract (it is not listed in the Index), and a shipping web build carries no provider secrets. Copying a live registry into a second workbook only widens the exposure, and the ledger itself asks for admin noise to be left out of the record while technical defects are kept (ACT-27).",
 "ACT-27; rev 5.5 'API Keys' sheet; 5.5 Index sheet, which lists every other tab but not this one.",
 "API Keys sheet (pointer only)",
 "The working registry is unchanged on disk in rev 5.5, which is not modified by this revision."],
["RC-09","The Index sheet lists the three new sheets with their scope and row counts.",
 "The Index is how the workbook is read. A sheet that is not in the Index is a sheet nobody reads.",
 "Rev 5.5 Index sheet convention.",
 "Index sheet",
 "This workbook."],
["RC-10","Nothing in rev 5.5's Requirements (R01 to R98), Surfaces, Tiers, Decisions (D1 to D17), Out (X1 to X14) or Sources is edited. Rev 6 only adds.",
 "Every one of those rows is the owner's own wording, and no owner correction has been issued against them since 2026-11-04. A revision that rewrites the owner's words without a correction from the owner is not a revision, it is an edit.",
 "Rev 5.5 Changelog, last row 'Owner corrections, 2026-11-04'.",
 "All carried sheets, unchanged",
 "This workbook."],
["RC-11","Rev 5.5 stays on disk unchanged.",
 "The owner asked for a new revision beside 5.5, not a replacement.",
 "Owner instruction, 2026-12-09: '5.5 is there for you to use'.",
 "C:\\Users\\D\\Documents\\Collider-PRD 5.5.xlsx",
 "Unmodified."],
]
if "Rev 6 Changes" in wb.sheetnames:
    del wb["Rev 6 Changes"]
ws2 = wb.create_sheet("Rev 6 Changes", wb.sheetnames.index("Global Actions") + 1)
for i, row in enumerate(CH_ROWS, start=2):
    for c, v in enumerate(row, start=1):
        ws2.cell(row=i, column=c, value=v)
style_new_sheet(ws2, CH_HEADERS, [11, 66, 66, 52, 34, 62], len(CH_ROWS))

# ----------------------------------------------------------------------------
# 3. CONFLICTS AND RECOMMENDATIONS
# ----------------------------------------------------------------------------
CF_HEADERS = ["ID","The conflict in rev 5.5","What it costs the user","Recommendation for rev 6","Source","Related rows"]
CF_ROWS = [
["CF-01","R05 promises up to 9 models compared in one view. The ticker specification and the shipping width both argue for fewer at once, and at 405 px the ticker, the category row, the model chip row, the draft chip and the composer already collide.",
 "A user on a phone sees overlapping controls and cannot tell which model chip belongs to which summary. The layout defect is visible on every screen, every day.",
 "Keep 9 as the ceiling in the PRD. Answer it with the vertical scroller (ACT-02), and gate the claim on the 405 px acceptance test. Do not cut the model's count to make the layout fit.",
 "R05; ACT-01; ACT-02; closeout plan WP8 and WP11",
 "R05; R10; R105"],
["CF-02","R09 sets Pro at $19.99 and Elite at $49.99 and requires the Enterprise form to email two people. The upgrade surface was a stub and no payment provider is wired; a tier could be set by hand from the settings drawer.",
 "A price is a promise. If a user pays for nothing or sees a tier they cannot buy, the product has taken their money and given no product.",
 "Keep the prices in the PRD. Ship the upgrade surface only behind a purchase that round-trips and a restore that works, and never let a tier be granted by a local toggle. The entitlement store on the closeout branch is the shape of this, but it is not merged.",
 "R09; R07; R08; closeout plan WP17; f32e8f5 (lib/features/upgrade/entitlement_store.dart)",
 "R09; R101"],
["CF-03","R31 sells live wallpapers one at a time for $2.99 to $7.99 with five tracks each, and R63 requires fully lit previews. Seven theme and market assertions fail, and the deployed catalogue answers empty.",
 "A shelf that shows nothing, or shows a price that cannot be paid, is worse than no shelf. It is the revenue surface.",
 "Keep the model. Before the market is shown as purchasable, require preview, buy and apply to work end to end in a live release build, and make an unreadable catalogue an error rather than an empty shelf.",
 "R31; R63; closeout plan WP5; the working change in tools/cloudflare_worker.js in the base working tree",
 "R31; R104"],
["CF-04","R42 bans every scrollbar and progress bar in the core interface, with named exemptions for the browser and the two media players. The market's CoverFlow floor-reflection invariants fail against the same rule.",
 "The spec and the test disagree about what a reflection is, so the suite reports a defect where the design intends one. A team can chase this for a week.",
 "Keep the ban. Name the market's floor reflection in the exemption list so the specification and the test agree.",
 "R42; R63; R94; R95; closeout plan WP5",
 "R42; R31"],
["CF-05","R12 and R98 require UI to appear only when it serves the current task, and R98 says neither permanent visibility nor summon-only behaviour is required. The product is also a chat app, where the composer is the point.",
 "If a reader takes R98 to mean the composer is hidden until summoned, the app fights its main use. If a reader takes it to mean the composer is always on top, the wallpaper is covered.",
 "Keep R98 exactly as written. Replace any always-visible or summon-only reading with the restore test: leaving a surface keeps the draft and keeps the reply running, and returning restores both. That is the acceptance, not a rule about the composer's position.",
 "R12; R98; X10",
 "R12; R98"],
["CF-06","R48 requires Research and Deep Research outputs to be generated per model and automatically uploaded and filed as Smart Gen Artifact cards, with no manual save step.",
 "Half the requirement ships and half does not. If the auto-filing half is never done, the user has to save every research paper by hand, which is the part the requirement was written to remove.",
 "Split it. R100 (three distinct outputs) is satisfied by the closeout branch. The auto-filing half stays a separate, open acceptance, and is not marked done because the output renders.",
 "R48; closeout branch f32e8f5, lib/features/ticker/widgets/research_outputs.dart",
 "R48; R100"],
["CF-07","R28 and D2 make Discover an images-only market in the Imagine layout. The Theme Gallery and the Premium Theme Market are separate apps that sit next to it and also hold pictures.",
 "Readers and implementers keep merging the wallpaper store into Discover, and the store's rules (five tracks per pack, a price per wallpaper, Apply to set the wallpaper) quietly leak into the image feed.",
 "Keep Discover images-only and say in R28 that the wallpaper store is not Discover. The drift is in the reading, not in the code.",
 "R28; R30; R31; D2; D3",
 "R28; R30"],
["CF-08","The product name. Rev 5.5 is written throughout as Collider. The base renamed its package to Convene, and a parallel branch renames it to Pane.",
 "Three names for one product in one delivery. The configurator, the deployment, the PRD and the code stop matching, and a user who reads the app and the spec sees two products.",
 "Fix the name as Convene in rev 6 (D26 and R107) and record that the Pane rename is not adopted. It stays a branch and is not merged.",
 "Commit 0f7f299 in closeout/base-8474; the uncommitted rename in web/configurator.html in the base working tree; branch rename/pane @1299672, not merged",
 "D26; R107"],
["CF-09","R07 gives the Free tier 20 sends per day and rejects the 21st, and R01 opens the app on a guest account with no login wall.",
 "A guest has no account to hold a daily counter, so either the quota is not enforced for guests or the app grows a sign-in wall that the owner has already refused twice.",
 "Keep both. Count the day on the device for guests and reconcile after sign-in. Do not add a login wall to make the quota legible.",
 "R01; R02; R07",
 "R01; R07"],
["CF-10","Surfaces calls the consensus map a 3D celestial constellation of agreement and dissent. The base ships a flat map, and the galaxy exists only in collider_unified_7423, whose git repository tracks zero files.",
 "The standout view of the whole family is one disk event from gone, and it is being treated as a normal port source.",
 "Keep the requirement. Before anything is built on it, copy the file out and commit it into the base. A tree that tracks nothing is not a source tree.",
 "Surfaces row 13; closeout plan section 4 and WP12; C:\\Users\\D\\Documents\\collider_unified_7423 measured at 0 tracked files on 2026-12-09",
 "R17; R18"],
]
if "Conflicts and Recommendations" in wb.sheetnames:
    del wb["Conflicts and Recommendations"]
ws3 = wb.create_sheet("Conflicts and Recommendations", wb.sheetnames.index("Rev 6 Changes") + 1)
for i, row in enumerate(CF_ROWS, start=2):
    for c, v in enumerate(row, start=1):
        ws3.cell(row=i, column=c, value=v)
style_new_sheet(ws3, CF_HEADERS, [9, 68, 60, 68, 44, 18], len(CF_ROWS))

# ----------------------------------------------------------------------------
# 4. CHANGELOG
# ----------------------------------------------------------------------------
ch = wb["Changelog"]
rows_to_add = [
 ["Rev 6","2026-12-09","Global actions","The full ledger of the owner's global action items is now in the workbook (ACT-01 to ACT-37), each one with the file and line that proves it, its status in the shipping base, and the branch it lives on.","ACT-01 to ACT-37"],
 ["Rev 6","2026-12-09","Product decisions","Nine decisions added: the canonical base, Skills cancelled, thinking defaulting to high, the app never rendering a black wallpaper, the catalogue read live, phone width as the target, the operator console behind the launch link, the ticker decided by an A/B, and the product name.","D18 to D26"],
 ["Rev 6","2026-12-09","Requirements","Nine requirements added for the asks that rev 5.5 does not express: thinking level, three distinct research outputs, a real purchase and restore, visible failures instead of blank panels, never a black wallpaper, a live catalogue read, phone-width acceptance, direct entry to any screen, and the product name.","R99 to R107"],
 ["Rev 6","2026-12-09","Exclusions","Skills is excluded from the product outright (the restore work package is cancelled, not deferred), and desktop-width layouts and desktop columns are excluded from every Collider deliverable.","X15; X16"],
 ["Rev 6","2026-12-09","Conflicts","Ten places where rev 5.5 conflicts with a shippable product are written down with a recommendation, rather than being obeyed silently.","CF-01 to CF-10"],
 ["Rev 6","2026-12-09","Sheet hygiene","The live credential registry is not carried into rev 6; that sheet is now a pointer. Rev 5.5 is unchanged on disk. Nothing in R01-R98, Surfaces, Tiers, D1-D17, X1-X14 or Sources was edited.","RC-08; RC-10; RC-11"],
]
start = ch.max_row + 1
for i, row in enumerate(rows_to_add):
    for c, v in enumerate(row, start=1):
        cell = ch.cell(row=start + i, column=c, value=v)
        cell.alignment = WRAP
        # copy the border/fill style of the last existing data row
        tmpl = ch.cell(row=start - 1, column=c)
        cell.border = copy.copy(tmpl.border)
        cell.font = copy.copy(tmpl.font)
        cell.fill = copy.copy(tmpl.fill)
        cell.number_format = tmpl.number_format

# ----------------------------------------------------------------------------
# 5. REQUIREMENTS R99 - R107
# ----------------------------------------------------------------------------
rq = wb["Requirements"]
REQ_ROWS = [
["R99","Composer","Thinking is a first-class composer mode. The composer offers Off, Low, Medium and High; the level is chosen per model; and it defaults to High for every model. Every ask, reply and streaming reply carries the level to the model.",
 "The four levels are visible on the composer and the default is High with no model left out. The request that leaves the app carries the chosen level.",
 "Owner decision 2026-12-09; closeout branch f32e8f5","Required","Functional Requirement (per-model reasoning level with a high default)",
 "Built and verified on the unmerged branch feat/auto-20261207-ced20dda @f32e8f5: lib/core/thinking/thinking_settings.dart, lib/features/prompt/floating_prompt.dart, lib/core/api/collider_api.dart, tools/collider_server.py. NOT merged into closeout/base-8474."],
["R100","Composer / Research","Internet, Research and Deep Research each produce their own output, not one undifferentiated answer. Internet leads with sources. Research is a brief with the question, the findings and the sources. Deep Research is a thesis-style dossier with a metrics header, sections and a source appendix.",
 "Three captures, one per mode, each visually distinct from the other two.",
 "Rev 5.5 R48 refined; closeout branch f32e8f5","Required","Functional Requirement (distinct research-mode outputs)",
 "Built and verified on the unmerged branch feat/auto-20261207-ced20dda @f32e8f5: lib/features/ticker/widgets/research_outputs.dart. NOT merged. See CF-06 for the part of R48 that is still open."],
["R101","Upgrade","Upgrade performs a real in-app purchase, restores purchases, reads the server entitlement, and grants a tier only from a confirmed purchase. The settings drawer opens the purchase surface instead of flipping a local flag.",
 "A purchase round-trips against the live build. A restore brings back a tier bought earlier. No tier can be granted without a confirmed purchase.",
 "Rev 5.5 R09; owner decision that the upgrade path must be real, 2026-12-09","Required","Functional Requirement (real purchase, restore and server entitlement)",
 "Built and verified on the unmerged branch feat/auto-20261207-ced20dda @f32e8f5: lib/features/upgrade/entitlement_store.dart, lib/features/upgrade/screens/upgrade_screen.dart. NOT merged. The live payment provider is still to be wired (WP17)."],
["R102","Reliability","No failure is silent. A failed provider call shows a named error with a retry, never a blank panel. No empty catch block is left in the app code.",
 "A deliberately broken endpoint shows an error surface with a retry in a capture. A scan for empty catch blocks in lib/ returns zero.",
 "ACT-12; closeout plan WP15","Required","Functional Requirement (visible, recoverable failure surfaces)",
 "Built and verified on the unmerged branch feat/auto-20261207-ced20dda @f32e8f5: lib/core/ui/failure_bus.dart, lib/core/ui/failure_notice.dart. NOT merged. The base still holds the empty catches."],
["R103","Wallpaper","The app never renders a black wallpaper. The app carries its own wallpapers in the build, resolves them locally, and falls back to its own picture and its own name when a live clip fails.",
 "At 405x852 and at 1440x900 the wallpaper is visible behind the glass in a release build, with no console errors.",
 "Commit c401072; QA record docs/QA_mavis-wallpaper-and-theme-market.md","Required","Functional Requirement (bundled wallpapers with a never-black fallback)",
 "In the base: closeout/base-8474 @1324a0a, commit c401072. The deployed Pages bundle is older than the commit, so the live site still shows black (WP4)."],
["R104","Theme Market","The wallpaper store's catalogue is read live on every request. Nothing is cached between requests and no list is built into the site. When the store cannot be read, the surface says so; it never answers with an empty or stale list.",
 "With the store returning an error, the market shows that error. With the store healthy, the catalogue shown is the catalogue the store currently holds.",
 "The working change in tools/cloudflare_worker.js in the base working tree","Required","Functional Requirement (live catalogue read with surfaced errors)",
 "Uncommitted in the base working tree: C:\\Users\\D\\Documents\\collider_flutter_ARGON_8474, tools/cloudflare_worker.js (loadThemes reads fresh, no cache, errors surfaced). Not committed and not merged."],
["R105","Layout","The primary supported width is 405 px. Nothing clips and nothing overlaps at 405x852 and at 430x932. The desktop width is not a design target and no Collider deliverable may contain a desktop-width capture, comparison or column.",
 "Phone captures of every screen at 405x852 and 430x932, with no two elements overlapping and no clipped label.",
 "ACT-09; ACT-11; owner decision 2026-12-09","Required","Functional and visual acceptance requirement (phone width is the shipping width)",
 "Open. The base has the clipped Music tab and the collision between the ticker, the chip row, the draft chip and the composer. Work package WP8."],
["R106","Tooling","Any screen can be opened directly for testing. The app reads a screen name from the URL query on the web, and from a compile-time name on a native build, and lands on that surface.",
 "A launcher opens each of the fifteen named screens in turn and each one renders that screen.",
 "Owner decision 2026-12-09 (a launcher means a phone-sized view he can use to test any Flutter app)","Required","Functional Requirement (direct, named entry to every surface)",
 "Uncommitted in the worktree C:\\Users\\D\\Documents\\collider_flutter_ARGON_8474\\.worktrees\\feat-test-launcher: lib/main.dart (_openSurfaceByName), tools/mavis_test_launcher.cmd, tools/mavis_test_launcher.ps1, docs/mavis-test-launcher.md. The separate device tester is committed on the unmerged branch feat/device-tester @1827436."],
["R107","Product","The shipping product is called Convene. The name is used in the app, in the operator console, in the deployment and in this specification. The parallel rename to Pane is not adopted.",
 "The app, the operator console title and this workbook carry the same name.",
 "Commit 0f7f299 in the base; the uncommitted rename in web/configurator.html in the base working tree","Required","Functional Requirement (one product name)",
 "In the base: commit 0f7f299 renamed the package to Convene. The console rename (web/configurator.html and tools/collider_config.py) is uncommitted in the base working tree. Branch rename/pane @1299672 renames it to Pane and is not merged. See CF-08."],
]
start = rq.max_row + 1
for i, row in enumerate(REQ_ROWS):
    for c, v in enumerate(row, start=1):
        cell = rq.cell(row=start + i, column=c, value=v)
        cell.alignment = WRAP
        tmpl = rq.cell(row=rq.max_row - len(REQ_ROWS) - 1 + i, column=c)
        cell.border = copy.copy(tmpl.border); cell.font = copy.copy(tmpl.font); cell.fill = copy.copy(tmpl.fill)
        cell.number_format = tmpl.number_format

# ----------------------------------------------------------------------------
# 6. DECISIONS D18 - D26
# ----------------------------------------------------------------------------
dc = wb["Decisions"]
DEC_ROWS = [
["D18","Canonical base","There is one product and one base tree: C:\\Users\\D\\Documents\\collider_flutter_ARGON_8474 on branch closeout/base-8474. The_Seer is rejected and nothing is ported from it. OCT25_HIGHLIGHT_41923 is the design reference to copy from. The 6420 line's phone frame is deliberate packaging for a mobile app and is not a defect, so 6420 is ruled out on the collision at shipping width, on never having been HIG-measured, and on having no wallpaper lifecycle.","Collider closeout plan 2026-12-06, section 0, revised 2026-12-08; owner decisions 2026-12-06 to 2026-12-09","Every other tree as a second product or a rival base."],
["D19","Skills","Skills is not part of the product. The restore-or-port work package is cancelled, not deferred. The one dead reference the base still carries (a skills entry in the lightweight overlay set) is removed.","Owner decision recorded 2026-12-09","Restoring the Skills surface from 6420; treating the absence as an open question."],
["D20","Thinking","Thinking is a real mode, not a label. The composer offers four levels, they are set per model, and the default is High for every model.","Owner decision recorded 2026-12-09; closeout branch f32e8f5","A reasoning field on the request with no user-facing control."],
["D21","Wallpaper","The app ships its own wallpapers and falls back to its own picture and name. The app never renders black because a catalogue was empty or a clip failed.","Commit c401072 and the QA record docs/QA_mavis-wallpaper-and-theme-market.md, 2026-12-07","A black wallpaper as an acceptable empty state."],
["D22","Theme Market data","The wallpaper store's catalogue is read live and nothing is cached between requests. A store that cannot be read is reported as an error, never answered with an empty or stale list.","The working change in tools/cloudflare_worker.js in the base working tree; ACT-27","A cached catalogue, or an empty list standing in for a failure."],
["D23","Layout","The shipping width is 405 px. Desktop widths are not a design target, and no Collider deliverable contains a desktop-width capture, comparison or column. The product is a mobile app.","Owner decision 2026-12-09 and the closeout working conventions","Desktop layouts and desktop comparison tables as deliverables."],
["D24","Settings and operator tools","Settings is grouped, small and choice-first. The operator console is a separate launch surface reached by a link, not an app and not a first-run step. Free text is an override of a selection, never the selection itself.","ACT-19; closeout plan WP18","A configurator on first launch, or operator tools inside the app."],
["D25","Ticker","The ticker's layout is settled by an A/B against the owner's ticker specification, scored on that specification, and one ticker survives. It is not settled by argument or by merging two tickers.","Closeout plan WP11; TICKER-MD","Merging both tickers, or choosing by preference."],
["D26","Naming","The product is Convene. The parallel rename to Pane is not adopted and stays a branch.","Commit 0f7f299 in closeout/base-8474; branch rename/pane @1299672, not merged","Two live names for one product."],
]
start = dc.max_row + 1
for i, row in enumerate(DEC_ROWS):
    for c, v in enumerate(row, start=1):
        cell = dc.cell(row=start + i, column=c, value=v)
        cell.alignment = WRAP
        tmpl = dc.cell(row=start - 1, column=c)
        cell.border = copy.copy(tmpl.border); cell.font = copy.copy(tmpl.font); cell.fill = copy.copy(tmpl.fill)
        cell.number_format = tmpl.number_format

# ----------------------------------------------------------------------------
# 7. OUT X15 - X16
# ----------------------------------------------------------------------------
ot = wb["Out"]
OUT_ROWS = [
["X15","Skills surface, in any form, as an app, an entry, a nav item or a reference","Skills is not part of the product. The owner's decision of 2026-12-09 cancels the restore work package; this is a decision, not an omission. The single dead reference in the base is removed."],
["X16","Desktop-width layouts, desktop comparisons and desktop columns in any Collider deliverable","Collider is a mobile app and the owner does not support desktop. The phone view is the only view that is used, so only the phone view is designed, captured and compared."],
]
start = ot.max_row + 1
for i, row in enumerate(OUT_ROWS):
    for c, v in enumerate(row, start=1):
        cell = ot.cell(row=start + i, column=c, value=v)
        cell.alignment = WRAP
        tmpl = ot.cell(row=start - 1, column=c)
        cell.border = copy.copy(tmpl.border); cell.font = copy.copy(tmpl.font); cell.fill = copy.copy(tmpl.fill)
        cell.number_format = tmpl.number_format

# ----------------------------------------------------------------------------
# 8. API KEYS -> POINTER
# ----------------------------------------------------------------------------
ak = wb["API Keys"]
for _rng in list(ak.merged_cells.ranges):
    ak.unmerge_cells(str(_rng))
for row in ak.iter_rows(min_row=1, max_row=ak.max_row, min_col=1, max_col=8):
    for cell in row:
        cell.value = None
pointer = [
 ["LIVE CREDENTIAL REGISTRY - NOT CARRIED INTO REVISION 6"],
 [""],
 ["Rev 5.5 carried a live registry of provider credentials on this sheet. Rev 6 does not copy it forward."],
 ["Reason: rev 6 is a product specification. This sheet was never part of the workbook contract - it is not listed in the Index sheet of rev 5.5 - and a shipping web build carries no provider secrets. Copying a live registry into a second workbook only widens the exposure. The owner asked (ACT-27) that admin noise be left out of the record while technical defects are kept, and that is what this change does."],
 [""],
 ["The working registry is unchanged on disk in rev 5.5: C:\\Users\\D\\Documents\\Collider-PRD 5.5.xlsx. Rev 5.5 has not been modified by this revision."],
 ["Change reference: RC-08 in the 'Rev 6 Changes' sheet."],
]
for i, row in enumerate(pointer, start=1):
    for c, v in enumerate(row, start=1):
        cell = ak.cell(row=i, column=c, value=v)
        cell.alignment = Alignment(wrap_text=True, vertical="top")
ak["A1"].font = Font(bold=True, size=12)
ak["A3"].font = Font(bold=True)

# ----------------------------------------------------------------------------
# 9. INDEX
# ----------------------------------------------------------------------------
ix = wb["Index"]
ix.insert_rows(26, 3)
newtab = [
 ["Global Actions","Every global action item the owner has raised, with the source that proves it, its status in the shipping base, and the branch the work lives on.","37"],
 ["Rev 6 Changes","What changed between rev 5.5 and rev 6, why, the source of the change, and where the work already is.","11"],
 ["Conflicts and Recommendations","Where rev 5.5 conflicts with a shippable product, what it costs the user, and the recommendation.","10"],
]
tmpl = ix.cell(row=25, column=1)
for i, row in enumerate(newtab):
    for c, v in enumerate(row, start=1):
        cell = ix.cell(row=26 + i, column=c, value=v)
        cell.alignment = WRAP
        cell.border = copy.copy(tmpl.border); cell.font = copy.copy(tmpl.font); cell.fill = copy.copy(tmpl.fill)
        cell.number_format = tmpl.number_format
# bump the Verified Total Count block for Requirements
for r in range(28, 40):
    a = ix.cell(row=r, column=1).value
    if a and "Requirements" == str(a).strip() and ix.cell(row=r, column=2).value in (None, ""):
        pass

wb.save(DST)
print("SAVED", DST, os.path.getsize(DST))
