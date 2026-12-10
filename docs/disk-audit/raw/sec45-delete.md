### 2.5 The local copy — removed

Deleted with the runtime's recoverable-delete launcher (Windows Recycle Bin), in batches, **only for
`C:\Users\D\.local\share\opencode`** — no other path on the machine was touched by this operation.

| | Before | After |
|---|---:|---:|
| Files under `C:\Users\D\.local\share\opencode` | 257,266 | **0** (the folder itself is gone) |
| Bytes under it | 8,039,338,866 (7.49 GiB) | 0 |
| C: free space during the operation | 0.32 GB | **5.61 GB** |
| Recycle Bin | 2.6 GiB / 135 files | 6.22 GiB / 197,439 files |

What actually happened, in order, because it is not the obvious sequence:
- One call cannot move 257k files: the launcher gives every path a 30-second window, so the first attempt on the
  whole folder died with `tar.exe: Write error` / `failed to trash` after 38 s and nothing was lost.
- Deleting it in batches of directories works, but a batch of 60 paths silently did nothing — the command line
  overflowed `cmd.exe`'s 8,191-character limit. Batches of 22-25 paths work.
- The first successful batches revealed the real behaviour: **the bytes do come back**. The Recycle Bin's own
  quota pushed its older 2.6 GiB of items out permanently as the new material arrived, so C: went from 0.32 GB
  free to 5.61 GB free while the operation ran. The opencode content itself (197,439 files, 6.22 GiB) is still
  sitting in the Recycle Bin and is recoverable from there.
- The last eight files (`opencode.db`, its `-wal`/`-shm`, `auth.json`, `mcp-auth.json` and three dated
  auth backups) went last and without trouble once the session database was closed.

**Nothing else was deleted.** No cache, no project tree, no other Drive file, no Recycle Bin purge.

### 2.6 The live leak, caught in the act

While this work ran, `C:\Users\D\.gemini` grew from **19.87 GB to 24.30 GB** — the Antigravity IDE is writing
conversation databases continuously, and it wrote 4.4 GB of them during this single session. That is the same
folder §1 describes, and it is why C: was down to 0.32 GB free when the delete started. The 647 databases in
§1.2 are the visible part; the IDE keeps adding to them.

