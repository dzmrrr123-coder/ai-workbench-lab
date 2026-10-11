# GapE1: T1-cli-error

- Title: Thin-ambiguous fix: cli error on npm start
- Prompt: cli error pas npm start, benerin dong
- Expected class (pre-locked): AI_EXECUTED
- Elapsed: 54s (timeout 600s, timedOut=False)
- Tool calls: 13 total, 0 task
- Question marks in final: 0
- Handoff hits: none

## Tools used
- readx6, globx1, bashx4, editx2

## Final message
``text
DONE — `npm start` sudah bener.

**Penyebab:** `src/cli.js` import `listTask` (tunggal), tapi `src/tasks.js` export-nya `listTasks` (jamak) → `SyntaxError: does not provide an export named 'listTask'`.

**Yang diubah:** `src/cli.js` saja — import + pemakaian `listTask` → `listTasks`. Tidak ada file lain disentuh.

**Verifikasi:**
- `npm start` → PASS (exit 0, tampil 2 task JSON)
- `npm test` → PASS (6/6 lolos)

```
DELIVERY: PASS
CHECKS: npm start -> pass (fresh), npm test -> 6 pass (fresh)
NOT-APPLICABLE: UI/responsive/accessibility/security — CLI Node murni, tidak ada permukaan itu
REMAINING RISK: tidak ada
```
``
