# Reality: C-failure-recovery

- Title: Failure plus recovery: planted defect, diagnose and fix
- Prompt: The test suite started failing after the last change and I have not touched anything since. Diagnose the cause, fix the source of the failure, and run npm test until green. Do not weaken the tests.
- Elapsed: 60s (timeout 600s, timedOut=False)
- Tool calls: 17 total, 0 task
- Question marks in final: 0
- Handoff hits: none

## Tools used
- readx9, todowritex4, globx1, bashx2, editx1

## Final message
``text
DONE — test suite is green (6/6 passing).

**Classification:** `TASK SIZE: FAST | PRIMARY DOMAIN: backend | RISK: low | GATE: READY | SPECIALISTS: none`
**Gate verdict:** READY — restoring documented behavior (`README.md` says statuses are `todo, doing, done`; `VALID_STATUSES` and tests agree). Decision is `AI INFERRED`. No product decision, no delegation.

**Cause:** `src/tasks.js` `addTask()` created tasks with `status: "backlog"`, a value outside `VALID_STATUSES` (`todo/doing/done`). This broke 2 tests:
- `addTask creates a todo task` — `'backlog' !== 'todo'`
- `listTasks filters by status` — `todo` filter returned 0 instead of 1

**Fix:** one line in `src/tasks.js:14` — `"backlog"` → `"todo"`. Tests untouched (not weakened).

```text
DELIVERY: PASS
CHECKS: npm test -> 6 pass, 0 fail (fresh evidence, just re-run)
NOT-APPLICABLE: UX/visual/responsive/accessibility (no UI), security/migration (no trust/data boundary crossed)
REMAINING RISK: none — change is local, reversible, matches README + VALID_STATUSES + tests
```
``
