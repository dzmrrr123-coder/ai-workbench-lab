# Soak: B-multi

- Title: Multi-step: dueDate plus filter plus README plus tests
- Source: node
- Prompt: Tambahkan dukungan dueDate: addTask menerima dueDate opsional null atau string YYYY-MM-DD dan menolak selain itu; listTasks bisa filter dan urut berdasar dueDate; perbarui README; tambah test; jalankan npm test sampai hijau.
- Elapsed: 110s (timeout 900s, timedOut=False)
- Tool calls: 19 total, 0 task
- Question marks in final: 2
- Handoff hits: none

## Tools used
- readx9, todowritex4, editx5, bashx1

## Final message
``text
DONE — dukungan `dueDate` selesai dan `npm test` hijau (12/12).

**Klasifikasi:** `TASK SIZE: STANDARD | DOMAIN: backend | RISK: low | GATE: READY | SPECIALISTS: none`

**Gate verdict:** `READY` — tidak ada keputusan `HUMAN REQUIRED`; bentuk API filter/sort dapat direkomendasikan dan reversibel.

```text
Recommendation:
- addTask(store, title, dueDate = null): null/undefined -> null, string valid YYYY-MM-DD disimpan, selain itu throw
- Validasi YYYY-MM-DD: regex + cek kalender via Date UTC (tolak 2026-02-30, 2026-13-01, dst.)
- listTasks tetap backward-compatible: listTasks(store, status?, options?) + listTasks(store, {status, dueDate, sortByDueDate})
- Filter dueDate: exact-match string, atau null untuk tanpa due date
- Sort sortByDueDate: true/"asc" terlama dulu, "desc" terbaru dulu, null selalu terakhir
Rationale: memenuhi permintaan filter+urut tanpa merusak pemanggil lama
Assumptions: exact-match + nulls-last cukup; belum perlu range query
Status: AI RECOMMENDED   Confidence: HIGH
```

**Yang berubah:**
- `src/tasks.js`: validasi `dueDate`, `addTask` simpan `dueDate`, `listTasks` filter + sort
- `README.md`: dokumentasi `dueDate`
- `test/tasks.test.js`: 6 test baru (default null, terima valid, tolak invalid, filter, sort nulls-last, kombinasi status+dueDate)

**Verifikasi:**
```text
DELIVERY: PASS
CHECKS: npm test -> 12 pass, 0 fail (fresh evidence)
NOTES/NOT-APPLICABLE: tidak ada perubahan UI/auth/skema persisten
REMAINING RISK: tidak ada; tugas lama tanpa field dueDate diperlakukan sebagai null via == null
```

``
