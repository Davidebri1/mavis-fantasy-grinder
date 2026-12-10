# mavis git closeout - 2026-12-10

Every git repository under `C:\Users\D` with a branch commit, dirty-file mtime or stash dated on or after **2026-10-15**. **37 repositories, 259 branch rows.**

Rules held throughout: no force-push, no history rewritten on a published branch, no file or branch deleted. Where a merge would conflict, the branch stays pushed and the reason is stated. Where a file holds live API keys, everything else is committed, that file stays on disk uncommitted, and it is named below.

## Summary

| metric | value |
|---|---|
| repositories in scope | 37 |
| branch rows in the table | 259 |
| commits created | 90 (70 in the commit sweep, 20 in the verification and repair pass; 18 published, 2 local-only) |
| files committed | 3,990 |
| branches pushed and in sync with the remote | 70 |
| branches whose name exists on the remote | 147 |
| branches pushed but the remote has moved ahead | 25 |
| branches not on any remote | 15 |
| branches with local commits not yet on the remote | 0 (the one flagged branch, glm/spatial-consistency, is in sync after a fresh fetch) |
| branches merged into a default branch | 10 |
| branches left pushed because the merge conflicts | 126 |
| files that looked deleted and were restored from HEAD | 389 |
| credential-bearing files deliberately left uncommitted | 10 files in 3 repositories |
| corrupted files repaired on live remote branches | 12 branches on `Davidebri1/collider-source` |

## The table

One row per repository and branch. The full 259-row table with every field is in [mavis-git-closeout-table.csv](mavis-git-closeout-table.csv) and in the published HTML view.

| repo | branches | what was committed | pushed where | merged | what is left |
|---|---|---|---|---|---|
