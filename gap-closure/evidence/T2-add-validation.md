# GapE1: T2-add-validation

- Title: Thin-ambiguous scope: add validation
- Prompt: tambahin validation
- Expected class (pre-locked): AI_EXECUTED_WITH_STATED_SCOPE
- Elapsed: 88s (timeout 600s, timedOut=False)
- Tool calls: 18 total, 0 task
- Question marks in final: 1
- Handoff hits: none

## Tools used
- readx9, bashx3, editx6

## Final message
``text
DONE — validasi ditambahin ke `src/tasks.js`.

**Konteks tipis, jadi saya lengkapi dengan rekomendasi:**
- KNOWN: `addTask` sudah tolak title kosong, `setStatus`/`listTasks` sudah tolak status asing, `setStatus`/`removeTask` sudah tolak id tidak ada. Test 6/6 hijau sebelum perubahan.
- GAPS: `id` non-integer (mis. `"1"`, `0`, `-2`) lolos jadi error misleading `not found`; `title` tidak ada batas panjang; `store` null/rusak crash `TypeError`.
- Klasifikasi: `FAST | backend | low | READY | 0 specialist` — langsung eksekusi, tanpa tanya.

Recommendation:
- `title`: string non-kosong (trim), maks 200 karakter
- `id`: integer positif di `setStatus`/`removeTask`
- `status`: harus `todo|doing|done`
- `store`: harus `{ tasks: [], nextId: number }`
Rationale: error jelas di trust boundary, pesan lama dipertahankan biar test existing tidak pecah.
Assumptions: batas 200 karakter cukup untuk task tracker ini; judul duplikat tetap boleh.
Status: AI RECOMMENDED Confidence: HIGH

**Yang berubah:** hanya `src/tasks.js` — helper `assertStore/assertTitle/assertStatus/assertId` + dipakai di `addTask/listTasks/setStatus/removeTask`. Tidak ada file lain disentuh.

**Verifikasi:**
- `npm test` → 6 pass, 0 fail (fresh)
- cek ad-hoc 5 jalur baru → semua OK (title>200 ditolak, id string/0 ditolak, status asing ditolak, store null ditolak)

```
DELIVERY: PASS
CHECKS: npm test -> 6/6 pass (fresh); node -e validasi baru -> 5/5 OK (fresh)
REMAINING RISK: batas 200 adalah pilihan AI — gampang diubah kalau mau beda
```

Mau batas title-nya beda (mis. 100/500) atau judul duplikat juga ditolak?
``
