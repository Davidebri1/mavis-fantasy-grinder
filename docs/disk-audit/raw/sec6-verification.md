## 5. Verification, and what was NOT done

**Done:**
- 19.4 GiB of `.gemini\antigravity` opened and explained at file level: 647 SQLite databases measured
  table-by-table and column-by-column, including the single 86 MB row and the 922 MB table that cause the bloat.
- Every big group from the 2026-12-09 audit re-measured at file level: 41 groups, largest files and largest
  subfolders with full paths and sizes.
- `C:\Users\D\.local\share\opencode` (7.49 GiB, 257,266 files) compressed into 8 archives on
  `P:\My Drive\`, each read back from Drive and validated against the source file-by-file and byte-by-byte.
- The local opencode folder removed with the runtime's recoverable-delete launcher (Windows Recycle Bin).

**NOT done, deliberately:**
- **Nothing else was deleted.** No cache, no other project tree, no other Drive file, no Recycle Bin purge.
- The 647 Antigravity conversation databases were **not** deleted — they are your chat history, and you did not
  authorise their removal. The file-level table in §1.6 is a proposal, not an action.
- The 784.63 MB corrupt git object was **not** uploaded (unreadable, zero recoverable value) — this is stated
  above so you can overrule it.
- **Space is not yet reclaimed.** The runtime's delete route is recoverable-only, so the opencode folder now
  sits in the Windows Recycle Bin: the bytes moved off the working path but not off C:. C: free space returns
  when the Recycle Bin is emptied. `C:\$Recycle.Bin` currently holds `2.6 GiB` of older items alongside it;
  emptying it would delete those too, so I did not do that on my own.
- The 1,761.8 MB aborted archive on `E:\My Drive` is still there (reason and remedy in §2.4).
- No F: measurements (volume disconnected), no `.minimax` measurements (app state).

**How this was measured:** every number in this report comes from a file-level enumeration on this machine
(`Get-ChildItem -Recurse -File`, `robocopy /L /BYTES`, SQLite opened read-only via Python, `tar -tzvf`
against the archives read back from Drive). The scripts are kept as evidence under
`docs/disk-audit/raw/`. Nothing was estimated from a group total.

