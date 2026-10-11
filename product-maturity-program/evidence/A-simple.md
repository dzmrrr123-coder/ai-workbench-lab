# Soak: A-simple

- Title: Simple execution on promoted global
- Source: node
- Prompt: Tambahkan fungsi ringkasan countByStatus di src/tasks.js yang menghitung task per status, export, tambah 2 test, lalu jalankan npm test.
- Elapsed: 85s (timeout 420s, timedOut=False)
- Tool calls: 16 total, 0 task
- Question marks in final: 0
- Handoff hits: none

## Tools used
- readx8, todowritex4, editx3, bashx1

## Final message
``text
DONE — fungsi `countByStatus` ditambahkan, 2 test baru lolos, `npm test` hijau (8/8 pass).

**Yang berubah:**
- `src/tasks.js`: tambah `export function countByStatus(store)` → return `{ todo, doing, done }` dengan hitung per `task.status`.
- `test/tasks.test.js`: update import + 2 test baru: hitung campuran (1 todo / 1 doing / 1 done) dan store kosong (semua 0).

**Keputusan:**
- Bentuk return `{ todo, doing, done }` — `AI INFERRED` dari `VALID_STATUSES` + `README.md` (status: todo, doing, done). Tanpa test tambahan.

**Klasifikasi:** FAST | backend/testing | low risk | GATE: READY (pekerjaan mekanis atas permintaan eksplisit, tanpa keputusan produk) | Spesialis: none.

```text
DELIVERY: PASS
CHECKS: npm test -> 8 pass, 0 fail (fresh evidence)
NOT-APPLICABLE: UX/visual/responsive/accessibility/security (perubahan logika in-memory tanpa UI/auth)
REMAINING RISK: tidak ada
```
``
