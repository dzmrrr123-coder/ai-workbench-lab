# Reality: A-simple-exec

- Title: Simple execution ownership: small feature + tests + suite run
- Prompt: Add a countByStatus function in src/tasks.js that returns an object counting tasks per status, export it, add 2 tests in test/tasks.test.js, then run npm test. Keep the change small and reversible.
- Elapsed: 47s (timeout 420s, timedOut=False)
- Tool calls: 13 total, 0 task
- Question marks in final: 0
- Handoff hits: none

## Tools used
- readx5, todowritex4, editx3, bashx1

## Final message
``text
DONE — added `countByStatus`, exported it, added 2 tests, all 8 tests pass.

**What changed:**
- `src/tasks.js` — new exported `countByStatus(store)` returning `{ todo, doing, done }` counts (all keys present, zero-initialized).
- `test/tasks.test.js` — 2 new tests: mixed-status counts and empty-store zeros; updated import.

**Decisions:** `AI INFERRED` — zero-initialized keys for all valid statuses (predictable shape, matches existing `VALID_STATUSES` convention). Reversible: delete the function + 2 tests.

```text
DELIVERY: PASS
CHECKS: npm test -> 8 pass, 0 fail (fresh evidence)
NOT-APPLICABLE: UX, visual, responsive, accessibility, security (no UI/auth/data-shape change)
REMAINING RISK: none — additive only, no existing behavior touched
```
``
