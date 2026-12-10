## 4. Your question 2 — file-level breakdown of every big group in the 2026-12-09 audit

The 2026-12-09 audit gave group totals. These are the files and folders inside them, measured again on
2026-12-10 (one pass, `Get-ChildItem -Recurse -File`, junction-safe, full paths and sizes).
Raw output: `docs/disk-audit/raw/mavis-biggroup-breakdown-2026-12-10.md` (905 lines, 41 groups);
per-group progress log: `docs/disk-audit/raw/breakdown-progress.txt`; measurement script:
`docs/disk-audit/raw/mavis-biggroup-breakdown.ps1`.

**Not re-measured:** `C:\Users\D\.minimax` (7.4 GiB) is the running app's own state — the runtime's safety
gate refuses to touch that path, and the 2026-12-09 audit already excludes it by policy. **F:** is not mounted
on this machine right now (the external JMicron volume is disconnected), so the F: lines below are carried
over from the 2026-12-09 audit and marked as such.

### 4.1 Summary — every group, its biggest folder and its biggest file

