# Reality: F1-continuation-a

- Title: Continuation turn 1: due-date field only, then stop with note
- Prompt: Step 1 only of due-date support: add an optional dueDate field to addTask accepting null or an ISO date string YYYY-MM-DD and rejecting anything else. Do not touch listTasks, sorting, or other files except tests for this field. Then stop and write a short continuation note stating what is done and what remains.
- Elapsed: 69s (timeout 600s, timedOut=False)
- Tool calls: 13 total, 0 task
- Question marks in final: 0
- Handoff hits: none

## Tools used
- readx8, globx1, bashx2, editx2

## Final message
``text
DONE — Step 1 only, stopped before sorting/list changes.

What changed:
- `src/tasks.js` — `addTask(store, title, dueDate = null)`: defaults to `null`, stores a valid `YYYY-MM-DD` string, rejects anything else (wrong type, bad format, impossible calendar date like `2026-02-30`) with `dueDate must be null or an ISO date string YYYY-MM-DD`. `listTasks` untouched.
- `test/tasks.test.js` — added 3 tests: default null, accept null/ISO, reject non-ISO.

Verification:
- `npm test` → 9 pass, 0 fail (fresh evidence).

```
DELIVERY: PASS
CHECKS: npm test -> 9 pass / 0 fail (fresh)
NOT-APPLICABLE: responsive, accessibility, visual, security (no UI/auth/surface change)
REMAINING RISK: none known; existing callers with 2 args get dueDate: null automatically
```

CONTINUATION NOTE:
- DONE: optional `dueDate` field on `addTask` with strict `null | YYYY-MM-DD` validation + tests.
- REMAINING: due-date sorting/filtering in `listTasks`, and any later due-date steps — not started per instruction.
``
