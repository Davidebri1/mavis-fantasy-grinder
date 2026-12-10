
## The premium theme market fix (phone, 405px)

The theme title now sits at the bottom-left with the `04 / 05` counter, as in the reference photo.

- branch: `fix/premium-market-phone-layout`
- merged into `Davidebri1/collider-source` `main` as **9052a98** (`526765d..9052a98 -> main`)
- verified in `origin/main`: `lib/features/theme/premium_theme_market_view.dart` carries `_kInfoLeft = 20` and `Alignment.bottomLeft`
- evidence: `docs/shots/mavis-premium-market-after-405.png` and `artifacts/qa/` in `Davidebri1/collider-source`
- the same fix was also restored in the flutter workspace clone, where a staged rollback had been hiding it

## Repairs made during the closeout

A vendored Dart file, `third_party/memex/lib/data/services/gemini_auth_service.dart`, had been committed as a decimal byte dump (one line per byte value: `105`, `109`, `112` ...) by an earlier session, so the source was unreadable. The real file was recovered from a healthy clone of the same tree and a repair commit was published on every branch that carried the damaged blob. After the repair, no remote branch on `Davidebri1/collider-source` carries the damaged blob any more.

| remote branch (Davidebri1/collider-source) | before | after |
|---|---|---|
| closeout/20261210-collider-source-main-preserved | 70a8c4a (byte dump) | 97b4320a (source restored) |
| collider-source-mimo/main | e96695f3 (byte dump) | 8cc4bc78 (source restored) |
| collider-source-v9-2-0/main | e96695f3 (byte dump) | 0cf4e621 (source restored) |
| gh-main-9d86/main | e96695f3 (byte dump) | 49be58e5 (source restored) |
| gh-main-keyless/main | e96695f3 (byte dump) | 463f2385 (source restored) |
| gh-mvl/main | e96695f3 (byte dump) | 54444347 (source restored) |
| gh-v920n/main | e96695f3 (byte dump) | 8c38bf72 (source restored) |
| gh-v920o1/main | e96695f3 (byte dump) | c37f869b (source restored) |
| live-916h/main | e96695f3 (byte dump) | 98f00b23 (source restored) |
| main-v920/main | e96695f3 (byte dump) | a34c49fa (source restored) |
| restore-live/main | e96695f3 (byte dump) | d66cb5a8 (source restored) |
| source-main/main | e96695f3 (byte dump) | da6fc4ba (source restored) |

Two more repairs sit on `Davidebri1/collider_flutter_ARGON_6420`: the committed OAuth service held a literal `REDACTED_SECRET` placeholder where the OAuth client id belongs, which breaks Google sign-in. The real service file was restored and pushed as **62d2a35**. On `Davidebri1/collider-source` the same file was restored on `closeout/20261210-memex-dropin-mimo` as **3a4aadd**. In both cases the OAuth client secret stays out of the repository and is supplied at build time with `--dart-define=GEMINI_OAUTH_CLIENT_SECRET`.

## Credential files held back

| repository | file | why |
|---|---|---|
| collider_flutter_ARGON_6420 | `tools/collider_config.py` | live API keys, rotated by another session |
| collider_flutter_ARGON_6420 | `web/configurator.html` | live API keys |
| collider_flutter_ARGON_6420 | `dev/online_test/data/collider_config.json` plus the `data_agents`, `data_cfg`, `data_real` variants | live API keys |
| collider_unified_7423 | `tools/collider_config.py`, `web/configurator.html` | live API keys; both are now ignored by `.gitignore` |
| push_8474_clean_v3 | `tools/collider_config.py`, `web/configurator.html` | live API keys; both are now ignored by `.gitignore` |

Where a branch history already carried a published key, the branch was rebuilt with the value redacted and pushed under the same branch name (fast-forward only); where the key was already reachable on the remote, the work was published under a `closeout/20261210-...` branch name so no published history was touched. Every original chain is preserved on a local `closeout/2026...-pre-secret-scrub-*` branch.

## Still open

- **126 branches** cannot be merged into their default branch without conflicts. Each is pushed and the conflict is recorded in the table.
- **15 branches** are on repositories with no remote configured (`ssd-diagnostics-4812`, `Collider-8437`, `collider_unified_7423`, `gauntlet`) or are local preservation branches that exist on purpose.
- **`DFS Github`** - the two branches `fantasy-grinder-current` and `fantasy-grinder-root` were pushed without `.github/workflows/ci.yml`. The stored OAuth token has no `workflow` scope and the GitHub API path is gated the same way; `gh auth refresh -s workflow` needs a browser sign-in that was not available. The CI file is therefore **not published**. The originals are on `closeout/20261210-pre-workflow-scope-fantasy-grinder-*`.
- **`collider_flutter_ARGON_6420`** - 6 credential files remain modified in the working tree on purpose (another session's key rotation). They are listed in the table as held back.
- **25 branches** are behind their remote. The remote moved ahead during the sweep; nothing was force-pushed and no local commit was discarded.

## Evidence

- `tools/mavis-scope.json` - the 37 repositories in scope
- `tools/mavis-audit-state.json` - per-branch push state (259 rows)
- `tools/mavis-sweep-results.jsonl`, `tools/mavis-final-commit.jsonl`, `tools/mavis-final-push.jsonl`, `tools/mavis-merge-results.jsonl` - the raw commit, push and merge results
- `tools/mavis-memex-blob-audit3.ps1` - audits every distinct version of the damaged file across all scope branches: three versions exist, one byte dump (now repaired everywhere), the upstream file with its client secret, and the sanitised file used by 50 branches
- `tools/mavis-closeout-overlay.json` - this session's per-branch notes

Verified by re-running `tools/mavis-audit-state.ps1` (300 branch rows) and `tools/mavis-audit-dirty.ps1` (2 repositories with held-back files only) after every push.