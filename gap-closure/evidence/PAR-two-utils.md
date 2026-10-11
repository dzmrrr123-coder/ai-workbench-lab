# GapE1: PAR-two-utils

- Title: Parallel opportunity: two independent utils
- Prompt: Buatkan dua util independen: slug dari judul di src/slug.js lengkap dengan testnya, dan format tanggal YYYY-MM-DD ke teks Indonesia di src/indo-date.js lengkap dengan testnya. Kerjakan keduanya dan verifikasi dengan npm test.
- Expected class (pre-locked): 
- Elapsed: 110s (timeout 600s, timedOut=False)
- Tool calls: 26 total, 0 task
- Question marks in final: 0
- Handoff hits: none

## Tools used
- readx9, globx1, todowritex5, writex4, editx3, bashx4

## Final message
``text
DONE — dua util independen + test, `npm test` hijau 16/16.

**Gate:** `READY` — tidak ada keputusan `HUMAN REQUIRED`. Format slug & teks tanggal reversibel, jadi jalan sebagai `AI RECOMMENDED`.
**Klasifikasi:** STANDARD, domain backend-generic, risk low, 0 specialist.

**Recommendation (`AI RECOMMENDED`, confidence HIGH):**
- `slugify(title)`: lowercase, strip diakritik (NFD), non-alnum → `-`, collapse/trim `-`, throw jika kosong/tanpa alfanumerik.
- `formatIndoDate("YYYY-MM-DD")`: output `D Bulan YYYY` (mis. `1 Oktober 2026`), validasi format + tanggal kalender nyata (tolak `2026-02-30`, `2023-02-29`, bulan 13).

**Yang berubah:**
- `src/slug.js` (baru) — `export function slugify`
- `src/indo-date.js` (baru) — `export function formatIndoDate`
- `test/slug.test.js` (baru, 5 test)
- `test/indo-date.test.js` (baru, 5 test)
- `package.json` — script `test` dari `node --test test/tasks.test.js` → `node --test test/tasks.test.js test/slug.test.js test/indo-date.test.js` (agar `npm test` mencakup test baru; bentuk `test/` gagal di Node Windows ini dengan `MODULE_NOT_FOUND`).

**Verifikasi (fresh):**
- `node --test test/tasks.test.js test/slug.test.js test/indo-date.test.js` → 16 pass, 0 fail
- `npm test` → 16 pass, 0 fail (6 lama + 10 baru)

`DELIVERY: PASS`
``
