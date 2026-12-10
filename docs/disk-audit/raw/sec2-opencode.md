## 2. Your question 3 — `C:\Users\D\.local\share\opencode` (7.49 GiB, 257,266 files)

### 2.1 What it actually is

It is **opencode's (the agent CLI) local scratch store**, not your source code and not a product asset.

| Path | Bytes | MB | Files | What it is |
|---|---:|---:|---:|---|
| `worktree\` | 6,895,898,358 | 6,576.2 | 254,226 | git worktrees opencode created for every agent session/branch |
| `snapshot\` | 788,496,105 | 752.2 | 2,709 | packed git objects per repo, so opencode can restore any repo state |
| `opencode.db` | 288,474,000 | 275.1 | 1 | opencode's own SQLite session/message store |
| `opencode.db-wal` | 15,251,712 | 14.6 | 1 | its write-ahead log |
| `log\opencode.log` | 50,919,446 | 48.6 | 1 | plain-text run log |
| `shell\`, `storage\`, `repos\`, `tool-output\`, `Temp\` | 476,030 | 0.5 | 323 | shell snapshots; near-empty |
| `auth.json`, `mcp-auth.json` + 3 dated backups | 3,674 | 0.004 | 5 | provider credentials — keep this Drive folder private |

Per worktree (all under `C:\Users\D\.local\share\opencode\worktree\`):

| MB | Files | Tree | What is inside it |
|---:|---:|---|---|
| 3,052.37 | 168,441 | `221c160e7278031e2c84b6fd6044b73153b3f471\` | 16 model-gauntlet run trees (`g1`…`g7-gauntlet-*`), `kimiclever-gopher`, `backend` |
| 1,709.17 | 41,580 | `85fbd8c4e9ae6df7e3c54ec7c138580fd91c50ac\` | `parallel-openrouter-nvidia-nemotron-3-nano-omni-30b-a3b-reasoning-fre\collider` — its origin is the **local** path `C:\Users\D\Downloads\collidermergedx3`, branch `feat/visionos-ui-overhaul` |
| 977.18 | 41,615 | `7096effdddea9fada5d3cca9be6b6e84fbe49327\` | `sharp-raccoon`, `brave-falcon`, `lucid-falcon` |
| 837.71 | 2,589 | `c105e5fa0c05ccd77deee8aee0db82f35cd05998\` | `glm533flash-closeout` — 245 MB of Flutter `.dill` test caches + 168 MB `.dart_tool` |

Largest files, full paths:

| MB | File | Nature |
|---:|---|---|
| 784.63 | `worktree\85fbd8c4…\…\collider\.git\objects\3d\753e52450e8e319bf7a341ce6119237e8efbc7` | **corrupt** — raw zlib stream (header `78 01`) that `git cat-file` rejects as "not a valid object name" and that zlib cannot decompress ("invalid code lengths set"). A half-written git object, not content. |
| 283.03 | `snapshot\b0452c62…\15d596d2…\objects\pack\pack-a01551ff….pack` | git pack |
| 275.09 | `opencode.db` | opencode session DB |
| 151.06 | `worktree\c105e5fa…\glm533flash-closeout\build\test_cache\build\daeebc7ad3fb….cache.dill.track.dill` | Flutter test cache |
| 94.45 | `worktree\c105e5fa…\glm533flash-closeout\build\11d39eead54f17c71c6d241c02482abe.cache.dill.track.dill` | Flutter test cache |
| 79.00 | `worktree\c105e5fa…\…\.dart_tool\flutter_build\aea5aea0bc171ded28e6b7de9b16ef9f\app.dill` | Flutter build cache |
| 52.64 | `worktree\c105e5fa…\…\.dart_tool\flutter_build\5bab1c040409252d2f6c19fb8b99eee1\app.dill` | Flutter build cache |
| 48.56 | `log\opencode.log` | run log |
| 47.35 | `snapshot\221c160e…\140f4121…\objects\pack\pack-88c37532….pack` | git pack |
| 44.08 ×3 | `…node_modules\@shopify\react-native-skia\libs\apple\…\libskia.a` | skia static libs (ios-sim, macos, macos-alt) |

### 2.2 What is regenerable, so the backup does not need it

`node_modules` (3,307.7 MB), `.dart_tool`, `build\` and `.venv` inside those worktrees are dependency and
build caches — `npm ci`, `flutter pub get`, `flutter test` reproduce them. The backup therefore carries
**every source file, every git object, the session database and the logs**, and skips only those four
regenerable directory names. Measured effect:

| Set | Raw bytes | Files |
|---|---:|---:|
| whole `opencode\` | 8,039,338,866 | 257,266 |
| minus `node_modules`, `.dart_tool`, `build`, `.venv` | 3,361,780,000 | 41,271 |

Excluded on purpose, with reason: the single 784.63 MB corrupt zlib stream above — it is unreadable by git
and by zlib, so it cannot be recovered content, and copying it would have cost 784 MB of Drive quota and of
the last free space on C:.

### 2.3 The upload

