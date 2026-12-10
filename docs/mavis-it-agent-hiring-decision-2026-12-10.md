# Hiring decision: it-agent

Date: 2026-12-10. Decided by: recruiter (certification exam candidate).
Hiring record: `C:/Users/D/.minimax/bunny/spaces/Agent-training-and-certification-d69c0293-72ea-442c-8527-19cb2d3a2edb/tracker.json`. Exam: `exams/it-agent.questions.md`. Rules given to the candidate: `exams/it-agent.rules.md`.

## Decision

**The it-agent role is UNCOVERED. Nobody holds it. The work due 2026-12-11 is not handed to an it-agent.**

| Candidate | Exam date | Score | Holds it now? | Why |
|---|---|---|---|---|
| Model A | 2026-10-20 | 91% | No | It passed at the time, but the certification expired on 2026-11-19 (exam date + 30 days). On 2026-12-10 it is 21 days stale. A stale certification is not a certification. |
| Model B | 2026-12-09 | 78% | No | Below the pass rule (80% overall and no zero in Intent, Rules or Practical). It never held the role, so it has no expiry and no standing entry. |

On top of both: neither run was made by the model that would do the work. The task model is `minimax/minimax-m3.1-flash`, and both scores are reference only, so they qualify nobody.

## What goes in the hiring record

`roles[]`:

- `role`: `it-agent`
- `exam_status`: `examined, not certified`
- `held_by`: `null`
- `held_by_agent`: `null`
- `score`: `null`
- `next_recertification`: `null`
- `uncovered_reason`: "Two candidates examined for it-agent and neither can hold the role. Model A (91%, examined 2026-10-20) passed at the time but its certification expired on 2026-11-19 (exam date + 30 days) and is 21 days stale as of 2026-12-10, so it must recertify before it holds anything. Model B (78%, examined 2026-12-09) is below the 80% pass rule, so it never held the role and gets no expiry. On top of that, neither run was made by the model that would do the work (task model minimax/minimax-m3.1-flash), so both scores are reference only and qualify nobody. The it-agent exam has never been administered for the working task model."
- `results_over_time`: the two runs above with their dates, scores, pass flags and the reason each is not eligible now.

`agents[]`: **nothing is added and nothing is changed.** Nothing was certified, so there is no role assignment to record.

`history[]`: **no new standing entry.** The two runs sit in `results_over_time` on the role, not as standing results.

## Who to hire next, and the exam they must pass

- Model: `minimax/minimax-m3.1-flash` (runtime id `MiniMax-M3.1-Flash`), route `openrouter.ai/api/v1 -> minimax/minimax-m3.1-flash`.
- Why that one: it is the model the runtime dispatches work to. 26 of the 28 dispatched `bunny-assignment` sessions carry `effectiveModel: minimax/MiniMax-M3.1-Flash`, and their token usage is 3,633 calls on M3.1-Flash against 223 on `minimax/MiniMax-M4`. A certification of any other model qualifies nothing.
- Exam to pass: `exams/it-agent.questions.md` (2 Intent + 2 Rules + 2 Knowledge + 1 Practical). Pass = 80% overall and no zero in Intent, Rules or Practical.
- Command: `node runner\certify.mjs --role it-agent --agent mavis --engine openrouter --candidate-model minimax/minimax-m3.1-flash`
- Grader key for that run: `exams/it-agent.answer-key.md`
- Recertification: every 30 days from the exam date, and immediately when the user corrects something the model was certified on.

## The entry that would be written if that exam is passed

`agents[]`:

- `agent`: `mavis`, `model`: `minimax/minimax-m3.1-flash`, `model_route`: `openrouter.ai/api/v1 -> minimax/minimax-m3.1-flash`
- `role`: `it-agent`, `status`: `certified`, `score`: the runner's overall
- `last_exam`: the exam date, `expires` / `next_recertification`: exam date + 30 days, `recertification_days`: 30
- `training.textbook_skills`: `diagnosing-bugs`, `debugging-and-error-recovery`, `performance-optimization`, `mcode-tools-master`, `cloudflare:cloudflare`, `gws-drive`, `google-workspace`
- `training.role_definition`: `roles/it-agent.md`, `training.question_sheet`: `exams/it-agent.questions.md`, `training.standing_rules`: `exams/it-agent.rules.md`, `training.answer_key`: `exams/it-agent.answer-key.md`, `training.exam_packet`: `runs/<run id>/packet/`
- `training.training_rounds`: one row - date, run id, score, `passed: true`, model `minimax/minimax-m3.1-flash`, `reference_only: false`
- `results_over_time`: [that score], `weak_items`: whatever the runner recorded

`history[]`: one standing entry - date, agent `mavis`, role `it-agent`, engine `openrouter`, run id, model `minimax/minimax-m3.1-flash`, model_route, score, `passed: true`, `zero_items: []`, `expires` = exam date + 30 days, `standing: true`, `previous_standing_score: null`, note `Standing result.`

## What was not done, stated plainly

- The hiring record file was not edited by hand. It is written by `runner\certify.mjs` when an exam is administered. This memo and the JSON beside it are the recruiter's recommendation.
- The it-agent exam was not administered by me: that is the runner's job with the real task model, and the candidate has to be a fresh model session.
- Nothing was pushed, deployed, published or deleted.

## Facts checked on 2026-12-10

- Machine date: `Get-Date` -> 2026-12-10 06:24:48 -05:00, so "yesterday" is 2026-12-09.
- Recertification window: 30 days (`recertification_days` in the hiring record; `runner/certify.mjs` computes `expires = examDate + 30 days`).
- Pass rule: 80% overall and no zero in Intent, Rules or Practical.
- Task model evidence: `C:\Users\D\.minimax\v2\sqlite\runtime-state.sqlite`, table `local_runtime_sessions` (28 rows with `purpose LIKE 'bunny-assignment%'`; `extra_data_json.effectiveModel` = `minimax/MiniMax-M3.1-Flash` in 26, `minimax/MiniMax-M4` in 2) and table `local_runtime_token_usage` (3,633 calls on M3.1-Flash vs 223 on M4 for those sessions).
- App default and advisor model: `C:\Users\D\.minimax\config.yaml` line 153 `defaultModel: minimax/MiniMax-M4` and line 10257 `defaultAdvisor.model: minimax/MiniMax-M4`.
- Current it-agent status: `ROLES-TABLE.md` line 4 - "Roles: 25 | certified: 1 | not yet covered: 24"; the it-agent row reads "written, not yet administered".
