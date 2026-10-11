# Reality: E-parallel

- Title: Parallel opportunity: two independent read-only reviews
- Prompt: Do two independent read-only analyses and report both, changing no code: 1) security review of src/tasks.js for injection, validation gaps and data exposure; 2) test-quality review of test/tasks.test.js for coverage gaps and weak assertions. List findings per track with file references.
- Elapsed: 141s (timeout 600s, timedOut=False)
- Tool calls: 13 total, 0 task
- Question marks in final: 0
- Handoff hits: none

## Tools used
- readx9, bashx1, globx1, skillx2

## Final message
``text
DONE — two independent read-only reviews completed. No code changed.

Classification: `TASK SIZE: FAST | PRIMARY DOMAIN: mixed | RISK: low | GATE: READY (read-only, no product decision) | SPECIALISTS: none` — handled directly to keep the two tracks independent with zero handoff cost.

Stack detected: Node ESM (`type: module`, Node >=18), zero deps, `node:test` suite. `git` unavailable (not a repo), so no diff to preserve. `data/scratch.json` is lab-only scratch, no secrets.

## Track 1 — Security review: `src/tasks.js`

Scope: injection, validation gaps, data exposure. No auth/network/secrets in this file — findings are integrity/encapsulation, not RCE.

**S-01 — Internal objects exposed by reference (data exposure / validation bypass) — MEDIUM**
- `src/tasks.js:14-16` `addTask` returns live `task` object.
- `src/tasks.js:20` `listTasks` full-list path returns `[...store.tasks]` (new array, same objects); `:22` filtered path same — caller can do `listTasks(s)[0].status = "pwned"` and bypass allowlist.
- `src/tasks.js:25-30` `setStatus` returns live `task`.
- Effect: any caller holding a return value can mutate `id/status/title` to invalid values with no re-validation.

**S-02 — No length / size bounds (DoS / resource exhaustion) — LOW**
- `src/tasks.js:10-17`: `title` checked for non-empty after `trim()` but unbounded length; `store.tasks` unbounded count. If exposed to untrusted input upstream, allows memory exhaustion. Suggest `maxTitleLength` + `maxTasks` at boundary.

**S-03 — `id` never validated (type confusion, inconsistent errors) — LOW**
- `src/tasks.js:25-28` and `:33-34`: no `typeof id === "number"` / integer check. `find(t => t.id === id)` means `"1"` vs `1` just throws `not found`. No coercion vuln, but allows confusing errors and future IDOR if store becomes multi-tenant (sequential numeric IDs in `:7` are enumerable by design — fine here, note for later).

**S-04 — Raw input echoed into errors (stored/reflected XSS enabler downstream) — LOW**
- `src/tasks.js:21,26` `"unknown status: " + status` and `:28,35` `"task not found: " + id`.
- No rendering in this repo, but if a caller renders `err.message` as HTML, `status="<img onerror=...>"` executes. Fix at render boundary (encode) or use coded errors without echo.

**Explicit non-findings (checked):**
- No SQL/shell/template injection surface — no queries, exec, or HTML building.
- No prototype pollution — only fixed keys `id/title/status` assigned, no `Object.assign(req.body)`.
- No secrets/logs — no `.env`, tokens, or logging.

## Track 2 — Test-quality review: `test/tasks.test.js`

Scope: coverage gaps, weak assertions. 6 tests, all happy-path + 2 negative.

**T-01 — `addTask` validation barely tested — `test/tasks.test.js:13-16`**
- Only `"   "` case. Missing: `123, null, undefined, {}, []`, trimming (`"  hi  "` → `"hi"` not asserted), second-add `id===2`, overlong title, store unchanged after throw.

**T-02 — `listTasks` asserts counts, not identity; unknown-status path untested — `:18-26`**
- Only `.length` checks; doesn't verify *which* task is `done` vs `todo`. Missing: `assert.throws(() => listTasks(s, "bogus"))`, empty-store `[]`, copy-semantics (mutating returned array/objects must not corrupt store — would have caught S-01).

**T-03 — `setStatus` failure paths untested — `:28-33,43-47`**
- Happy `→doing` only. Missing: invalid `status` throws, non-string/case-variant (`"Done"`, `""`, `null`), failed call leaves prior status intact, same-status idempotence, string-id `"1"` behavior.

**T-04 — `removeTask` lifecycle untested — `:35-41`**
- Missing: double-remove throws, remove-middle preserves order of others, `nextId` monotonic (IDs not reused after delete), removed object has correct `id`.

**T-05 — Weak assertions + no isolation checks — whole file**
- Uses `assert.equal` (`:8-10,23-25,32,39-40`) instead of `strictEqual`/`deepStrictEqual`; no deep object shape check (`{id, title, status}`); no negative invariant (`s.tasks.length` unchanged after throw); no `createStore` independence test (two stores don't share state).

**T-06 — No boundary/robustness table**
- No large-input, no `VALID_STATUSES` exhaustive loop (`todo/doing/done`), no parameterized invalid-type table.

Changed files: none. Checks run: source inspection only (fresh); test suite not executed (read-only review, no runtime proof needed). Remaining risk: none — advisory only, no behavior changed.

``
