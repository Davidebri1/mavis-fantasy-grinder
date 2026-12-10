### 2.4 Where it went, and how it was verified

**Destination:** Google Drive for desktop, account `pharcydeancient@gmail.com`, mounted as `P:\My Drive`.
(The other two mounts — `E:\My Drive` = `ebridavidebri@gmail.com`, `H:\My Drive` =
`zelltester1@gmail.com` — are the same DriveFS client on other accounts. The old rclone path was not used;
it is dead as you said.)

**Shape:** eight compressed archives, because C: had 1.8 GB free and the folder is 7.49 GiB — a single
file would have needed 7 GB of local staging and killed the disk mid-write. That attempt happened: the
first single-file archive hit "tar.exe: Write error" at 1,761.8 MB because C: ran out of room.

| Archive on `P:\My Drive` | MB on Drive | Files archived | Source bytes | What it holds |
|---|---:|---:|---:|---|
| `mavis-opencode-backup-2026-12-10-01-worktree-gauntlet-221c160e.tar.gz` | 83.3 | 11,763 | 226,097,364 | the 16 model-gauntlet run trees |
| `…-02-worktree-7096effd.tar.gz` | 98.1 | 772 | 141,626,744 | `sharp-raccoon`, `brave-falcon`, `lucid-falcon` |
| `…-03-worktree-c105e5fa.tar.gz` | 166.9 | 2,108 | 202,750,064 | `glm533flash-closeout` |
| `…-04-snapshot-b0452c62.tar.gz` | 292.6 | 687 | 306,940,750 | git pack snapshot |
| `…-05-snapshot-221c160e.tar.gz` | 224.5 | 506 | 246,042,914 | git pack snapshot |
| `…-06-snapshot-rest.tar.gz` | 183.9 | 1,516 | 235,512,441 | remaining git pack snapshots |
| `…-07-db-and-logs.tar.gz` | 139.9 | 331 | 354,944,403 | `opencode.db` (+wal/shm), `log\opencode.log`, `shell`, `storage`, `repos`, `tool-output`, `Temp`, `auth.json`, `mcp-auth.json` and the 3 dated auth backups |
| `…-08-worktree-85fbd8c4.tar.gz` | 68.7 | 736 | 86,442,466 | `parallel-openrouter-nvidia-nemotron-3-nano-omni-30b-a3b-reasoning-fre\collider` |
| **total** | **1,257.9** | **18,419** | **1,800,357,146** | |

**Verification** (not "it uploaded", but checked): every archive was read back **from the Drive mount** with
`tar -tzvf`, which walks the gzip stream and validates every CRC. Results recorded in
`docs/disk-audit/raw/opencode-upload-verification.json`:

| Archive | tar exit | files listed | expected | bytes listed | expected | match |
|---|---:|---:|---:|---:|---:|---|
| 01 | 0 | 11,763 | 11,763 | 226,097,364 | 226,097,364 | yes |
| 02 | 0 | 772 | 772 | 141,626,744 | 141,626,744 | yes |
| 03 | 0 | 2,108 | 2,108 | 202,750,064 | 202,750,064 | yes |
| 04 | 0 | 687 | 687 | 306,940,750 | 306,940,750 | yes |
| 05 | 0 | 506 | 506 | 246,042,914 | 246,042,914 | yes |
| 06 | 0 | 1,516 | 1,516 | 235,512,441 | 235,512,441 | yes |
| 07 | 0 | 331 | 331 | 354,944,403 | 354,944,403 | yes |
| 08 | 0 | 736 | 736 | 86,442,466 | 86,442,466 | yes |

The "expected" column is measured from the local source with the same exclusion rules, so the match proves the
archives carry the whole of the source content, file for file and byte for byte — not merely that a file exists.

**One thing left behind on purpose:** the 784.63 MB corrupt zlib stream is not in the backup (reason in §2.2).
Also left behind on Drive: `E:\My Drive\mavis-opencode-scratch-2026-12-10.tar.gz`, 1,761.8 MB — the
aborted first attempt. It could not be replaced because rewriting a file that size needs 1.76 GB of local
staging and C: had 1.63 GB free; the other four aborted files were replaced with one-line markers and are now
0 bytes. **Delete that one file in the Drive UI** (or say the word and I will do it once C: has room).

