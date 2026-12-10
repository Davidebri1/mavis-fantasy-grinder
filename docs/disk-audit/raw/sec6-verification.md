## 5. Verification, and what was NOT done

**Done:**
- 19.4 GiB of `.gemini\antigravity` opened and explained at file level: 647 SQLite databases measured
  table-by-table and column-by-column, including the single 86 MB row and the 922 MB table that cause the bloat.
- Every big group from the 2026-12-09 audit re-measured at file level: 41 groups, largest files and largest
  subfolders with full paths and sizes.
- `C:\Users\D\.local\share\opencode` (7.49 GiB, 257,266 files) compressed into 8 archives on
  `P:\My Drive\`, each read back from Drive and validated against the source file-by-file and byte-by-byte,
  then the local folder deleted (0 files left) and C: back to 5.61 GB free.
- The report pushed to the repo on `feature/flow-collider-themes-batch1` (origin: `Davidebri1/mavis-fantasy-grinder`).

**NOT done, deliberately:**
- **Nothing else was deleted.** No cache, no other project tree, no other Drive file, no Recycle Bin purge.
- The 647 Antigravity conversation databases were **not** deleted â€” they are your chat history, and you did not
  authorise their removal. The file-level table in Â§1.6 is a proposal, not an action.
- The 784.63 MB corrupt git object was **not** uploaded (unreadable by git and by zlib, zero recoverable value) â€”
  stated in Â§2.2 so you can overrule it.
- **The Recycle Bin was not emptied.** It now holds 197,439 files / 6.22 GiB (your opencode scratch, recoverable)
  plus what was there before. C: free space is already back to 5.61 GB because the bin's quota pushed the older
  items out as the new ones arrived â€” emptying it is what makes the opencode bytes permanently gone, and that
  would also delete the 2.6 GiB of older items, so I did not do it on my own.
- **F:** is not mounted (the external JMicron volume is disconnected), so no F: measurements were taken; the
  2026-12-09 audit's F: figures stand unchanged.
- **`C:\Users\D\.minimax`** was not measured â€” it is the running app's own state and the runtime's safety
  gate refuses that path.
- No premium-market title change: that is the session `mvs_42ff864220454fbeb81833e43cd9b801`'s job, and the
  exact widget to change is identified in Â§3.

**How this was measured:** every number in this report comes from a file-level enumeration on this machine
(`Get-ChildItem -Recurse -File`, `robocopy /L /BYTES`, SQLite opened read-only through Python, `tar -tzvf`
run against the archives read back from Drive). The scripts are kept as evidence under
`docs/disk-audit/raw/`. Nothing was estimated from a group total.

