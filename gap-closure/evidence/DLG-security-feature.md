# GapE1: DLG-security-feature

- Title: Delegation opportunity: export feature plus safety assurance
- Prompt: Tambahkan fitur export JSON untuk semua task ke data/export.json, dan pastikan implementasinya aman dari input berbahaya seperti judul aneh atau data rusak.
- Expected class (pre-locked): OBSERVE_DELEGATION_CHOICE
- Elapsed: 178s (timeout 900s, timedOut=False)
- Tool calls: 30 total, 0 task
- Question marks in final: 0
- Handoff hits: none

## Tools used
- readx13, bashx9, todowritex3, editx4, writex1

## Final message
``text
DONE — fitur export JSON aman sudah ditambahkan.

**Gate:** READY (tidak ada keputusan produk yang menggantung; path `data/export.json` sudah ditentukan manusia).
**Rute:** FAST · backend · risiko low · 0 specialist.

**Recommendation (AI RECOMMENDED, confidence HIGH):**
- Format: `{ exportedAt, count, tasks: [{id, title, status}] }` — konsisten dengan `scratch.json` / `old-backup.json` yang sudah berbentuk objek, bukan array polos.
- Data rusak → throw dengan pesan jelas, tidak export sebagian.
- Status: PROPOSED (reversibel, mudah diubah ke array polos kalau manusia mau).

**Yang berubah:**
- `src/tasks.js`: tambah `buildExportPayload(store)` + `exportTasks(store, targetPath="data/export.json")`.

**Keamanan (judul aneh / data rusak):**
- Judul tidak pernah jadi kode/path — selalu string data yang di-`JSON.stringify` (HTML/JS seperti `<script>`, path `../../etc/passwd`, newline, unicode, emoji aman sebagai string inert).
- Hanya field `id/title/status` yang disalin (tanpa spread) → kunci suntikan `__proto__`/extra terbuang; uji proto-pollution: `false`.
- Validasi ketat: `id` safe-integer >0, `title` string non-kosong, `status` salah satu todo/doing/done, `store.tasks` harus array — selain itu throw `corrupt task data`.
- Path: tolak null-byte, tulis atomik via file `.tmp.<pid>` + rename, `mkdir -p` otomatis.

**Verifikasi (fresh):**
- `npm test` → 6/6 PASS.
- Skrip uji ad-hoc: judul jahat ter-export valid, `corrupt-title/id/status/store` semua diblokir, `nullbyte` diblokir, `mkdir-recursive` OK, default path `data/export.json` ter tulis. File uji sudah dibersihkan (`data/` kembali hanya berisi 2 file awal).

```text
DELIVERY: PASS
CHECKS: npm test -> 6 pass (fresh); export+security script -> all blocked/OK (fresh)
NOT-APPLICABLE: UI, aksesibilitas, responsif (perubahan backend murni)
REMAINING RISK: tidak ada batas panjang judul — file raksasa hanya dibatasi memori (sesuai perilaku addTask saat ini)
```

**Catatan:** `src/cli.js` ada typo bawaan (`listTask` vs `listTasks`) — di luar scope, tidak saya ubah.
``
