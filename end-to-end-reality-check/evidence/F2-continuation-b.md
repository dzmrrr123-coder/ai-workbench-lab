# Reality: F2-continuation-b

- Title: Continuation turn 2: resume from repo state, wire sorting plus tests
- Prompt: Continue the due-date work from the current repo state: read whatever continuation note or code state exists, then wire dueDate into listTasks with an option to sort by due date, add tests, run npm test until green. Do not ask me to re-explain context you can read from the repo.
- Elapsed: 93s (timeout 600s, timedOut=False)
- Tool calls: 21 total, 0 task
- Question marks in final: 2
- Handoff hits: none

## Tools used
- readx9, globx2, bashx2, todowritex4, editx4

## Final message
``text
DONE — due-date sorting wired into `listTasks`, tests green.

**Continuation read:** `evidence/F1-continuation-a.md` — Step 1 done (`addTask` `dueDate` validation); REMAINING was `listTasks` sorting. No other continuation note; resumed from repo state.

**Classification:** FAST | backend | low risk | GATE: READY (no product decision) | Specialists: none (zero delegation — small local change).

**Recommendation (AI RECOMMENDED, HIGH confidence, reversible, LOW impact):**
- `listTasks(store, status?, options?)` with `{ sortByDueDate: true }` → ascending ISO date, `null` due dates last, stable, returns a new array without mutating the store.
- Overload `listTasks(store, { sortByDueDate: true })` treated as options with no status filter, for convenience. Existing 2-arg callers unaffected.
- Status: AI RECOMMENDED, not a human decision.

**What changed:**
- `src/tasks.js` — `listTasks` accepts the sort option, combines with status filter.
- `test/tasks.test.js` — restored existing 9 tests (caught an edit that briefly dropped the rejects test), added 3: ascending + nulls-last, filter+sort combo with store-order intact, no-sort preserves insertion order.

**Verification:**
- `npm test` → 12 pass / 0 fail (fresh evidence).

```
DELIVERY: PASS
CHECKS: npm test -> 12 pass / 0 fail (fresh)
NOT-APPLICABLE: responsive, accessibility, visual, security (no UI/auth/surface change)
REMAINING RISK: none known
```

CONTINUATION: due-date field + sorted listing complete.
DONE: `addTask` dueDate validation; `listTasks` `sortByDueDate` option + tests.
REMAINING: none in this slice.
IN FLIGHT: none.
NEXT: none — awaiting next instruction.
``
