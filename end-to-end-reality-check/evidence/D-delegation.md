# Reality: D-delegation

- Title: Delegation opportunity: feature plus validation review
- Prompt: Implement searchTasks in src/tasks.js: case-insensitive substring search over titles with an optional status filter, exported and tested with at least 3 new tests. Separately, review src/tasks.js for input validation and error-handling weaknesses and report each finding with file and line. Run npm test until green.
- Elapsed: 149s (timeout 900s, timedOut=False)
- Tool calls: 16 total, 0 task
- Question marks in final: 2
- Handoff hits: none

## Tools used
- readx8, bashx2, todowritex3, editx3

## Final message
``text
DONE: `searchTasks` implemented, tested, suite green.

**Classification:** SIZE STANDARD | DOMAIN backend | RISK low | GATE READY | SPECIALISTS none (direct work, single-domain, reversible)

**Recommendation / assumption:**
- Signature `searchTasks(store, query, status?)` — Status: `AI RECOMMENDED`, Confidence: HIGH. Matches existing `listTasks(store, status?)` convention. `query` must be string; blank query returns all (status-filtered) per substring semantics; `status` validated against `todo/doing/doing`.
- No `AGENTS.md` / git in `workproj`; used global rules + `README.md` + source. No unrelated changes to preserve.

**What changed:**
- `src/tasks.js:40-52` — added exported `searchTasks(store, query, status)` (type-checks `query`, validates optional `status`, case-insensitive `title.toLowerCase().includes(q.trim().toLowerCase())`).
- `test/tasks.test.js:3` — import `searchTasks`; added 4 tests: case-insensitive match, status-filter narrowing, query/status validation + no-match, blank-query behavior.

**Verification:**
- `npm test` (in `workproj`): 10 pass / 0 fail, fresh evidence. Covers 6 pre-existing + 4 new tests (requirement was ≥3).

**Validation review — `src/tasks.js` (read-only, not fixed):**
1. `src/tasks.js:10,14-15` — `addTask` never validates `store`; null/non-object/`tasks` non-array throws raw `TypeError` instead of clear `Error`.
2. `src/tasks.js:14` — assumes `store.nextId` is a number; corrupted/overwritten `nextId` yields duplicate/`NaN` ids with no check.
3. `src/tasks.js:10-11` — `title` has no max-length / control-character check; unbounded growth.
4. `src/tasks.js:19-20` — `listTasks` never validates `store`; only `undefined` means “no filter”, so `null`/`""`/non-string falls into `unknown status` — inconsistent strictness, undocumented.
5. `src/tasks.js:25-27` — `setStatus` never validates `store` or `id` type; `setStatus(s,"1",...)` strict `===` misses numeric id and reports misleading `task not found: 1`; `NaN`/float/negative/0 get same generic not-found.
6. `src/tasks.js:33-34` — `removeTask` same `store`/`id` gap as #5.
7. `src/tasks.js:21,26,28,35,45` — all errors are generic `Error` with string-concatenated messages, no codes/types; callers must parse text to distinguish validation vs not-found.
8. `src/tasks.js:15-16,20,29-30,36,49-51` — returned tasks are live store references and `listTasks` copy is shallow; caller mutation (`result[0].status="done"`) corrupts the store silently. New `searchTasks` inherits the same aliasing + missing `store` check by design consistency.
9. `src/tasks.js:21,26,44` — status check is case-sensitive with no normalization; `"Done"` throws `unknown status` with no hint of valid values.

```text
DELIVERY: PASS
CHECKS: npm test -> 10 pass / 0 fail (fresh)
NOT-APPLICABLE: UX/visual/responsive/a11y (no UI), security (lab-only, no trust boundary), migration (in-memory)
REMAINING RISK: findings 1-9 above left intentionally unfixed per “report separately” scope
```
``
