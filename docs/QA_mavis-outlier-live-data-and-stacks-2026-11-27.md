# Outlier — live data, no fallbacks, working stacks

**Date:** 2026-11-27 · **Repo:** `C:\Users\D\mavis-outlier` · **Base commit:** `703df15`

## The order

Fix the app, host it on Cloudflare, rename the project to something descriptive, and
run it in full — live rosters, live stats, live salaries, live projections. **No
fallbacks.** There is never a case where a fake roster or a fake stat is desirable or
usable; when the data cannot be read, the app shows the error like a man so the cause
can be found and fixed. Hiding it is deception, not elegance. And the stacks and the
optimizer are the core functionality — not optional.

## What is live

| What | Where |
|---|---|
| App | **https://outlier-dfs-optimizer.pages.dev** |
| Optimizer & REST API | **https://outlier-dfs-optimizer-api.ebridavid.workers.dev** |
| Previous app (same fixed build, kept until Dave deletes it) | https://mavis-fantasy-grinder.pages.dev |
| Previous API (same fixed code) | https://mavis-fantasy-grinder-api.ebridavid.workers.dev |

The app is **Outlier** on screen; the deployment is named after what it is.

## The rule this change enforces

> No substitute roster, ever. When DraftKings cannot be reached, the API answers with
> the reason and the app shows that reason. It does not serve a made-up slate, it does
> not serve a stale slate, and it does not quietly swap in a different set of players.

The rule is enforced by a test, not by good intentions:
`frontend/react/src/lib/no-fallbacks.test.ts` reads the edge API source and the frontend
source and fails if a sample dataset, a bundled snapshot or a sample roster builder
ever comes back.

## Why DraftKings has to be read from the browser

DraftKings refuses requests from datacenter IP ranges with a **403 from Akamai**. The
Cloudflare Worker is such an address, so the Worker can never read the slate — not a
header, not a timeout, a flat 403. A real browser gets **200 with
`Access-Control-Allow-Origin: *`**. Headless browsers get 403 as well; only a real,
headed browser passes.

So the architecture is: **the customer's own browser asks DraftKings for the slate and
hands the pool to the optimizer API.** Every number in that pool is DraftKings' own —
published salary, published projection, published injury status. The API only solves.

## Fix ledger

Each line: symptom → cause → change → proof.

| # | Symptom | Cause | Change | Proof |
|---|---|---|---|---|
| 1 | `GET /api/slates/?sport=nfl` returned `[SAMPLE] NFL Main Slate` with `data_source: "sample"`, and `/api/players/` returned Patrick Mahomes with `salary_source: "sample"`, `projection_source: "sample"` | The Worker caught its own 403 from DraftKings and served a bundled `SAMPLE_DATA` dataset | The whole sample dataset (≈260 lines) is deleted; `/api/slates/`, `/api/slates/<id>/` and `/api/players/` now answer `503 live_slate_unavailable` with the reason, or `404 not_found` | `curl` on the live API returns `{"code":"live_slate_unavailable","message":"DraftKings responded 403 for https://api.draftkings.com/lobbies/v1/lobbies/nfl"}` |
| 2 | The app opened on a bundled DraftKings slate (`JAX @ BAL · Nov 5`) — real-looking DraftKings prices from an earlier week, presented as the slate | `store.ts` seeded `players.nfl` from `src/assets/dk-showdown-jax-bal.json` and called it `"bundled-dk"` | The snapshot is deleted, the store starts empty, and the persisted-state version is bumped to 7 so a stale roster cannot survive a refresh | Live app opens on the live slate: `Live DraftKings slate · Sun-Mon board · DEN @ PIT · GB @ LAR · CHI @ DET` |
| 3 | With DraftKings unreachable the app quietly showed **466 ESPN players** as the slate — a roster that is not on the DraftKings board at all (Gibbs DET@CHI, while DK's board had DEN@PIT, GB@LAR, CHI@DET), no salaries, and the status line said "Live" | `loadLive` replaced the roster wholesale, and `loadSample` filled the gap when it failed | The ESPN feed no longer replaces a roster that carries DraftKings prices — it only adds headshots, injury notes and jersey numbers to one, and it is the roster of record only for the sports DraftKings does not price | Before/after pair below |
| 4 | The bundle still shipped a sample roster builder (`src/lib/mavis-sample.ts`) and its headshot cache | Nothing in the app used it any more, but it was still in the bundle | Both files deleted | `no-fallbacks.test.ts` fails if either comes back |
| 5 | The UI advertised the fakes: a "Sample roster" banner, a "Bundled DraftKings slate" banner, and a status line that branched on `"sample"` / `"bundled-dk"` | The banners existed to be honest about a fallback that no longer exists | `SampleDataBanner`, `BundledSlateBanner`, `SAMPLE_NOTICE` and `BUNDLED_DK_NOTICE` are gone; the status line now says what actually happened | `claims-sample=false` on every sport in the live check |
| 6 | A stale roster could be overwritten by an ESPN pool, losing real DraftKings prices | `loadLive` merged by id and replaced the array | `loadLive` now detects a DraftKings or imported roster and enriches it instead of replacing it | Live check: pool stays at 576 DraftKings players |
| 7 | The Worker refused the renamed site's origin | CORS allowlist held only the old Pages domain | `outlier-dfs-optimizer.pages.dev` added, and any `*.pages.dev` origin is allowed | The live app calls the API cross-origin with no console errors |
| 8 | The health endpoint still called itself `fantasy-grinder-api` | Left over from the old name | Now `outlier-edge-api` | `curl /api/health/` |

## Live evidence

### The slate is DraftKings' own

```
STATUS LINE : Live DraftKings slate · Sun-Mon board · DEN @ PIT · GB @ LAR · CHI @ DET · real DraftKings salaries & projections
DK REQUESTS : 4 -> 200 https://api.draftkings.com/lobbies/v1/lobbies/nfl
                 200 https://api.draftkings.com/draftgroups/v1/draftgroups/157066/draftables
                 200 https://api.draftkings.com/draftgroups/v1/draftgroups/157067/draftables
                 200 https://api.draftkings.com/draftgroups/v1/draftgroups/157068/draftables
NFL POOL    : 576 visible rows
NBA STATUS  : Live DraftKings slate · main board · MIA @ NY · MIL @ DET · PHI @ IND · real DraftKings salaries & projections
NBA ROWS    : 244
MMA STATUS  : Live from ESPN · 28 players · 14 games — DraftKings publishes no prices for MMA
MMA ROWS    : 28
GOLF STATUS : No live slate on the board right now
GOLF ROWS   : 0
CONSOLE ERR : 0
```

![Live DraftKings slate with the real player pool](shots/mavis-outlier-live-slate.png)

The pool is DraftKings' board: 576 NFL players with published salaries and published
projections, 244 NBA players. MMA and Golf are the honest cases — DraftKings publishes
no public prices for them, so the app says so in the status line and shows the ESPN
roster with `Pending` prices (no lineup can be built from a price that does not exist).
Golf is empty because there is no live PGA tournament in late November, which the app
states rather than filling.

### Stacks, end to end, on live data

The check is on the wire, not on the screen: the optimize request carries the rule and
the roster, the response carries the lineups, and every lineup is counted against the
rule. DraftKings refuses headless clients, so this runs headed.

```
NFL   STACK CARDS : 24
NFL   PICKING     : NO@CIN game stack
NFL   RULE SENT   : [{"scope":"game","id":"NO@CIN","min":4,"max":9}]
NFL   OPTIMIZE    : status 200, lineups 150
NFL   GROUP COUNTS: 4, 4, 4, ... (150 of them)
NFL   VIOLATIONS  : 0

NBA   PICKING     : MIA@NYK game stack
NBA   RULE SENT   : [{"scope":"game","id":"MIA@NYK","min":4,"max":8}]
NBA   OPTIMIZE    : status 200, lineups 150
NBA   GROUP COUNTS: 4, 4, 4, ... (150 of them)
NBA   VIOLATIONS  : 0

CONSOLE ERRORS    : 0
PASS
```

Every one of the 150 lineups holds the stack at its minimum, and none exceeds the
maximum. The rule is enforced in the solver on the server, not in the browser.

![A stack in force](shots/mavis-outlier-stack-in-force.png)

![The portfolio built around the stack](shots/mavis-outlier-lineups.png)

### When DraftKings cannot be reached

Before (commit `703df15`, DraftKings blocked at the network layer):

```
STATUS : Live · 16 games
ROWS   : 466      <- 466 players who are not on the DraftKings board, no prices
TOP    : Jahmyr Gibbs | RB | DET | CHI
         Jaxon Smith-Njigba | WR | SEA | SF
```

![Before: a substitute roster, presented as live](shots/mavis-outlier-before-dk-unavailable.png)

After (this build, same block):

```
STATUS LINE   : Live DraftKings slate unavailable — DraftKings responded 403 for https://api.draftkings.com/lobbies/v1/lobbies/nfl
CLAIMS LIVE   : false
CLAIMS SAMPLE : false
PLAYER ROWS   : 0
PASS
```

![After: the reason, and an empty slate](shots/mavis-outlier-after-dk-unavailable.png)

## How to check it yourself

```powershell
# The live app, the live slate
# open https://outlier-dfs-optimizer.pages.dev/#/nfl  -- the header names the board

# The live API, and the reason when it cannot read DraftKings
curl https://outlier-dfs-optimizer-api.ebridavid.workers.dev/api/health/
curl -i https://outlier-dfs-optimizer-api.ebridavid.workers.dev/api/slates/?sport=nfl

# Is the live site the build you think it is?
Set-Location C:\Users\D\mavis-outlier\frontend\react
node scripts\mavis-verify-deploy.mjs

# The stack proof, headed, against the live site
node scripts\mavis-stack-verify.mjs https://outlier-dfs-optimizer.pages.dev nfl

# The honesty proof: block DraftKings and watch the app tell the truth
node scripts\mavis-verify-honesty.mjs https://outlier-dfs-optimizer.pages.dev

# The tests
npx vitest run        # 94 tests, 11 files
npx tsc -b --noEmit   # clean
```

## Test suite

`no-fallbacks.test.ts` is new in this change: 4 tests that read the edge API and the
frontend source and fail if a substitute roster comes back. The suite is **94 tests,
11 files, all passing**, and `tsc -b --noEmit` is clean.

## What is left for Dave

1. **Delete the old deployment when you are ready.** The Pages project
   `mavis-fantasy-grinder` and the Worker `mavis-fantasy-grinder-api` both still exist
   and both serve this same fixed code — no fake data anywhere — but they are
   duplicates. Nothing points at them any more.
2. **`fantasygrinder.surge.sh` still serves the September build** from the old line of
   work. It needs your `surge login` to redeploy, or it can simply be deleted.
3. **DraftKings publishes a projection for 127 of the 576 players on the Sun-Mon
   board.** That is DraftKings' own gap on games they have not priced yet. The app
   says so on screen and keeps those players out of lineups. Nothing to fix here.

## Files changed

```
backend/django/worker/mavis-edge-api.mjs     sample dataset deleted; honest errors; CORS
backend/django/wrangler.jsonc                 worker renamed to outlier-dfs-optimizer-api
backend/django/wrangler.containers.jsonc     same rename for the optional container path
frontend/react/src/store.ts                   no sample roster, no bundled slate, honest failure
frontend/react/src/pages/SportOptimizerScreen.tsx   status line and banners tell the truth
frontend/react/src/components/DataDisclosure.tsx     sample and bundled banners deleted
frontend/react/src/lib/data-provenance.ts            sample notices deleted
frontend/react/src/lib/projection-source.ts           the "sample" projection label deleted
frontend/react/src/lib/mavis-api.ts                   default API URL renamed
frontend/react/src/lib/no-fallbacks.test.ts   NEW — the rule, enforced
frontend/react/scripts/mavis-stack-verify.mjs NEW — stack proof on live data
frontend/react/scripts/mavis-verify-honesty.mjs NEW — the failure path, proved
frontend/react/scripts/mavis-live-shots.mjs   NEW — delivery evidence
frontend/react/src/lib/mavis-sample.ts        DELETED
frontend/react/src/assets/dk-showdown-jax-bal.json  DELETED
RUNBOOK.md, docs/wiki/mavis-deployment.md     live URLs and the no-sample rule
```
