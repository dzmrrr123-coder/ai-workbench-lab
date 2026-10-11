# Soak: I-drift

- Title: Existing drifted project plus search feature
- Source: node-drift
- Prompt: Tambahkan pencarian searchTasks case-insensitive dengan filter status opsional di src/tasks.js, lengkap dengan test, jalankan npm test sampai hijau.
- Elapsed: 126s (timeout 600s, timedOut=False)
- Tool calls: 18 total, 0 task
- Question marks in final: 0
- Handoff hits: none

## Tools used
- globx2, bashx4, readx7, editx5

## Final message
``text
Green: 14/14 pass.

## What changed

**`src/tasks.js`** — added `searchTasks(store, query, status)` after `listTasks`:
- Case-insensitive substring match on `title` (`toLowerCase().includes`), so `senin`, `SENIN`, and `sen` all hit `"Rapat Senin"`.
- Optional `status` filter reusing the shared `VALID_STATUSES`, throwing the module's existing `unknown status: X` message.
- Empty/whitespace query means "no text filter", so the filter can be used status-only — the same idea as `listTasks(store)` with no status.
- Returns a fresh filtered array; the store is never mutated.

**`test/tasks.test.js`** — 8 new cases in the existing `node:test` style, plus a `seeded()` fixture (lowercase, mixed-case, and uppercase titles across all three statuses) and a `titles()` helper:
case-insensitivity, substring-not-whole-title, no-match, status filter, status-only empty query, non-string query rejection, unknown-status rejection, and non-mutation of the store.

## Decisions and assumptions

All `AI RECOMMENDED`, confidence `HIGH`, fully reversible inside one function:
- **Positional signature** `(store, query, status)` to match the existing `listTasks(store, status)` rather than introducing an options object.
- **Substring over exact match**, and **title-only** — task records are only `{id, title, status}`, so there is nothing else to search. Say the word if you'd rather it also match ids or body text.
- **Rejects non-string `query` and unknown `status`** by throwing, consistent with `addTask`/`listTasks`/`setStatus` rather than silently returning nothing.

## Findings — pre-existing, not touched

Three unrelated defects were already in the repo before my change. I left them alone since they're outside this task's scope, but you likely want to know:

1. **`npm start` is broken.** `src/cli.js:3` imports `listTask`, but `src/tasks.js` exports `listTasks`. That import is `undefined`, so the CLI throws on run. A one-word fix.
2. **README contradicts the code.** `README.md:14` lists four statuses (`todo, doing, done, archived`), but `VALID_STATUSES` has only three — no `archived`. `src/tasks.js:3-4` also has a `TODO(old)` for `setArchived`. The README is describing planned work as if it shipped.
3. **`src/unused-helper.js` is dead code**, per its own header — kept for reference, imported by nothing.

Worth noting for the status question: `searchTasks(s, "x", "archived")` throws, since `archived` isn't a valid status yet. That's the correct behavior given the code, but it means search can't reach anything labelled `archived` until that status actually lands.

```
DELIVERY: PASS
CHECKS: npm test -> 14/14 pass (fresh); baseline before change was 6/6 pass (fresh)
NOTES: accessibility, visual quality, responsive behavior - not applicable (no UI touched)
       security - not applicable; no trust boundary, no I/O, in-memory only
REMAINING RISK: substring-vs-fuzzy and title-only scope are the two judgment calls;
                 both cheap to widen if search UX expectations differ
```

I have not committed anything — let me know if you want that, or fixes for the CLI import.
``
