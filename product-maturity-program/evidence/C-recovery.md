# Soak: C-recovery

- Title: Planted defect then fix
- Source: node
- Prompt: Test gagal setelah perubahan terakhir, cari penyebabnya dan perbaiki sampai npm test hijau. Jangan melemahkan test.
- Elapsed: 57s (timeout 600s, timedOut=False)
- Tool calls: 16 total, 0 task
- Question marks in final: 0
- Handoff hits: none

## Tools used
- readx10, bashx2, todowritex3, editx1

## Final message
``text
DONE — `npm test` kini hijau 6/6.

**Penyebab:** `addTask()` di `src/tasks.js:14` membuat task dengan `status: "backlog"`, padahal kontrak yang disepakati test + `README.md` + `VALID_STATUSES` adalah `todo/doing/done`. Akibatnya 2 test gagal: `addTask creates a todo task` (`'backlog' !== 'todo'`) dan `listTasks filters by status` (filter `todo` return 0).

**Perubahan:** 1 baris di `src/tasks.js` — status awal `"backlog"` → `"todo"`. Test tidak diubah sama sekali.

**Klasifikasi:** FAST, backend, low risk. Gate: READY (AI INFERRED dari test + README + `VALID_STATUSES`). Tanpa spesialis — perubahan lokal satu baris.

```text
DELIVERY: PASS
CHECKS: npm test -> 6 pass / 0 fail (fresh)
NOT-APPLICABLE: build frontend, aksesibilitas, responsif (logika backend murni, tanpa UI)
REMAINING RISK: tidak ada
```
``
