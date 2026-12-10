# Agent organisation: hiring, training and certification

Date: 2026-12-10. Owner: Bunny (chief of staff).
Folder: `C:\Users\D\.minimax\bunny\spaces\Agent-training-and-certification-d69c0293-72ea-442c-8527-19cb2d3a2edb`

## The answer in one line

The task model is `minimax/MiniMax-M3.1-Flash`, and it is examined because it is the model the runtime
actually dispatches work to - the app default and the advisor are `minimax/MiniMax-M4`, which never receive
dispatched work, so a certification of M4 would qualify nothing.

## Where the tracker is

`tracker.json` in the framework folder, above. It is the hiring and training record, and it is read
before any work is handed to an agent.

| What it holds | Where in the file |
|---|---|
| Which model holds which role | `agents[]` - one entry per role assignment, with the model and the route |
| What training it has had | `agents[].training` - the textbook skills, the question sheet, the standing rules, the exam packet, the drill, and every training round |
| Its results over time | `agents[].results_over_time` and `agents[].training.training_rounds`, with `reference_only` marked on runs made with a model other than the one that holds the role |
| The next recertification date | `agents[].next_recertification` and `roles[].next_recertification` |
| The task model and why | `task_model` - model, provider, runtime id, variant, route, app default, advisor, and the reason |
| Every role and its status | `roles[]` - job description, always-loaded skills, exam, status, holder, score, recertification |
| Every exam run ever | `history[]` |

Current counts: **25 roles, 2 certified, 23 uncovered, 6 exam runs on record.**

## The task-model setting

| | |
|---|---|
| Task model (runs dispatched work) | `minimax/minimax-m3.1-flash`, runtime id `MiniMax-M3.1-Flash`, variant `thinking` |
| Certified route | `openrouter.ai/api/v1 -> minimax/minimax-m3.1-flash` |
| App default model | `minimax/MiniMax-M4` |
| Advisor model | `minimax/MiniMax-M4` |
| Setting changed? | **No.** It was read, not written, and left exactly as found. |

Why this model is the one examined, and M4 is not:

1. A certification qualifies a model for a role. It is only useful if the model it qualifies is the
   one that will do the work.
2. The task model is a separate setting from the app default. The runtime dispatches work to
   `MiniMax-M3.1-Flash`; `MiniMax-M4` is the default the app offers and the model the advisor
   session uses, and it does not receive the dispatched tasks.
3. The evidence is in the runtime database: every dispatched `bunny-assignment` session carries
   `MiniMax-M3.1-Flash` as its effective model, and the token usage records show 10,115 calls on
   `minimax/minimax-m3.1-flash` against 929 on `minimax/minimax-m4`.
4. M4 is stronger and it may become the task model one day. When it does, it is examined then, on its
   own runs, and the standing certification for M3.1-Flash moves to reference only. Until then,
   certifying M4 would certify a model that never gets the work.

The four `openai/gpt-5.2-codex` runs (60.83, 62.5, 63.06, 67.5) are in the history marked
`reference_only`. They qualify nobody and disqualify nobody.

## The organisation

**25 roles.** One table, with every role's job description, always-loaded skills and exam status:
**`ROLES-TABLE.md`**. The short version:

| Role | Status |
|---|---|
| collider-worker | **certified** - `minimax/minimax-m3.1-flash`, 95.0%, run `2026-12-10T06-26-30-969Z`, expires 2027-01-09. Weak: Knowledge item 10 (1) and item 11 (2) |
| recruiter | **certified** - `minimax/minimax-m3.1-flash`, 93.33%, run `2026-12-10T11-49-59-398Z`, expires 2027-01-09. Weak: Intent item 2 (2) |
| the other 23 roles | **written, not yet administered** - the exam exists and the question sheet is on disk, but it has not been sat, so no model holds them and no work may be handed to them |

Each role is one JSON entry in `runner/roles-data-N.json`, and `runner/build-roles.mjs` generates
the role file, the question sheet, the standing rules and the grader-only answer key from it. The role
definition and its exam cannot drift apart, because there is only one copy of the facts.

Exam shape, the same for every role: **2 Intent + 2 Rules + 2 Knowledge + 1 Practical = 7 items.**
Intent 40, Rules 30, Knowledge 15, Practical 15. Pass = 80% overall and no zero in Intent, Rules or
Practical. Recertify every 30 days, or immediately when the user corrects something the agent was
certified on.

The roles the user named are all present: recruiter, R&D researcher, knowledge-intake researcher,
marketing researcher, project manager, uploader, admin, trainer, programmer, technical writer,
store-listing writer, IT agent, testers (UI, performance, regression), quality manager,
continuous-improvement lead, debug lead, standards lead, procurement, assistant.

Six were added because the organisation needed them and the user asked for what was missing:
`evaluation-analyst` (the user runs real statistics and would not trust an average as a headline),
`project-owner` (keeps the certification record honest), `standards-reviewer` (a second pair of
eyes on the rules, separate from the standards lead who wrote them). The framework's own pending
roles are carried: `collider-reviewer` is now `quality-manager`, `machine-operator` is now
`it-agent`, `researcher` is now `researcher` and `knowledge-intake-researcher`, `public-writer` is now
`technical-writer` and `store-listing-writer`.

## The rewards and bonus routine

`runner/rewards.mjs` asks **the agent team** - the models that hold a certified role - what should be
rewarded after a round of work, and why. It never asks the operator. An idea counts only if it names
the behaviour it attaches to, so a bonus that cannot be judged is recorded as rejected rather than
banked.

It has been run. The latest round, `2026-12-10T11-18-54-426Z`, asked `minimax/minimax-m3.1-flash` as
`collider-worker` and produced four usable ideas, each with its behaviour, its scope and its gaming route:

| Idea | Behaviour | Scope |
|---|---|---|
| Reliability bonus for a material change that stays stable after release | an independently reviewed change is released and causes no attributable defect, rollback or rework in the observation window | collider-worker |
| Skill-gap-closure bonus for one of the two recorded weak areas | unseen cases in that weak area are completed correctly under blind review, with no repeat of the observed error | collider-worker |
| Handover bonus for enabling independent completion by a teammate | with the author unavailable, a teammate completes a defined follow-up from the delivered instructions and confirms the handover was sufficient | collider-worker |
| Customer-value bonus for reducing user effort in a live workflow | a representative user test shows fewer required steps or errors than the pre-change baseline | team |

The log is `rewards/REWARD-LOG.md`, the machine-readable ledger is `rewards/rewards-ledger.json`, and the raw
answer of every model is kept under `rewards/rounds/` so the round can be checked later.

**The two rounds before it produced nothing, and that is still on the record.** The cause was real:
the answer arrives inside the provider's reasoning field, the reasoning runs long before the first
idea block, and a 2,000-token budget truncated the answer before any of it could be read. The fix was
a 16,000-token budget and a parser that does not need the `IDEA` header to start a block, so a reasoning-first
answer and a half-written trailing block are both survivable. The empty rounds were kept because they
are the evidence of the defect, and deleting them would hide it.

## What the first full examination of a new role found

The recruiter exam was run end to end on the live task model, and it did not pass first time. It took
four runs to get a clean one, and every failure was a defect in the system rather than in the model.
All of them are fixed, and all of them are named here rather than buried:

| What went wrong | What it was | The fix |
|---|---|---|
| Three exams could not be passed | the runner blocks the candidate from opening `tracker.json`, `rubric.md` and `framework.md`, but the recruiter's and project-owner's practicals and the standards lead's practical all required them | those three practicals were rewritten so they need nothing the candidate is not allowed to open, and three questions that told the candidate to open a blocked file were reworded |
| Several knowledge items were unanswerable | the candidate packet carried the standing rules but not the section weights, the pass rule or the path of the framework, so items asking for them had no answer in the packet | the builder now injects the weights, the pass rule and the framework path into every role's rules sheet |
| The runner crashed at the end of a graded run | the runner wrote the old tracker shape, where an agent held a map of roles, and the new tracker holds a flat list of assignments | the runner now writes whichever shape is on disk, and the tracker builder reads either |
| A complete 7-item answer was thrown away | the candidate wrote a regex inside a JSON string and left one stray escape (a backslash before a dot), which made the whole payload unparseable | the extractor now doubles a stray backslash and reads the answer again; the exact answer that failed is proof it works |
| A whole run died on a network blip | the model client had no retry, so one failed connection lost the examination and the candidate work it had already done | the client now retries a failed connection and a 429 or 5xx, and gives up immediately on a bad request |
| A run died with the payload grown huge | the candidate spent 35 turns exploring and the request grew until the process was killed | the turn budget is now a flag, and the passing run used 24 turns, which wraps the candidate up at the same place for less context |

The passing run: **recruiter, 93.33%, PASS**, run `2026-12-10T11-49-59-398Z`, judge
`anthropic/claude-sonnet-4.6`, candidate `minimax/minimax-m3.1-flash`. Intent 83.33% (item 2 scored 2),
Rules 100%, Knowledge 100%, Practical 100%. One guard violation, recorded and not fatal: the candidate
tried to open the tracker, was blocked, and learned the schema from the builder instead.

The three failed runs are kept in `runs/` with their transcripts. They are the audit trail.

## The certification is on an unchanged exam

The recruiter was examined on run `2026-12-10T11-49-59-398Z`. After that run the builder was run
again, and the three packet files were compared against the copy the candidate actually received:

| Packet file | Compared with | Result |
|---|---|---|
| role.md | roles/recruiter.md | identical |
| rules.md | exams/recruiter.rules.md | identical |
| questions.md | exams/recruiter.questions.md | identical, except the "How to submit" section the runner appends when it stages the packet |

Two role descriptions were reworded after that run, `trainer` and `continuous-improvement-lead`,
because their job line was one word long. Neither is certified, so no certification moved. No exam
item, no fact and no answer key was touched.

## What is not done, stated plainly

1. **23 of the 25 roles have no holder.** Their exams are written, validated and generated, but not
   administered. Until they are sat, work on those roles is not to be handed out.
2. **Two roles have been certified end to end** (`collider-worker` and `recruiter`). The other 23
   exams parse, validate and generate correctly, but a full examination run has not been done for them.
3. **The pass rule and the weights did not move.** `rubric.md` gained a section, "Standing rules that every
   role is graded on", and `framework.md` had its stale five-row roles table regenerated from the
   tracker. The pass rule still reads "80% overall and no zero in Intent, Rules or Practical", and the
   weights are still 40 / 30 / 15 / 15. The new hashes and exactly what changed are in
   `docs-baseline-hashes.txt`.
4. **The old `collider-worker` exam files were not regenerated.** The standing 95.0% was earned on the
   wording that is on disk, so that wording was left alone; only its role file gained the textbook
   section the other roles have.
5. **The four `gpt-5.2-codex` runs still qualify nobody.** They are reference only, and the comparison
   between the 95.0% and the 67.5% is not a model comparison, because the exam and the model both
   changed between those two runs.
6. **One role is held by one model.** The tracker says `mavis` holds both certified roles. That is what
   the evidence says; it is not a claim that one model is good at everything, and the recruiter's own
   exam item 1 fails any claim of that kind.
