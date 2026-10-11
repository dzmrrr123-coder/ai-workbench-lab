# Soak: D-recommended

- Title: Thin AI-recommended scope
- Source: node
- Prompt: rapikan validasi input
- Elapsed: 86s (timeout 600s, timedOut=False)
- Tool calls: 17 total, 0 task
- Question marks in final: 0
- Handoff hits: none

## Tools used
- readx11, skillx1, editx3, bashx2

## Final message
``text
DONE — validasi input dirapikan di `src/tasks.js` tanpa mengubah perilaku yang sudah ada.

GATE: READY
CONTEXT READ: `README.md`, `src/tasks.js`, `test/tasks.test.js` (stable)
SIZE: FAST | DOMAIN: backend | RISK: low | SPECIALISTS: none

KNOWN:
- Validasi tersebar dan duplikat di tiap fungsi.
- Pesan error lama dipertahankan test (`/non-empty string/`, `/not found/`).
- Tidak ada aturan bisnis baru dari manusia.

Recommendation:
- `status`: satu helper `assertStatus()` untuk `listTasks` + `setStatus`.
- `title`: satu helper `normalizeTitle()` (cek + trim).
- `id`: helper `assertTaskId()` + `findTaskOrThrow()` agar `setStatus`/`removeTask` konsisten.
- `store`: helper `assertStore()` agar error jelas, bukan `TypeError`.
Rationale: hilangkan duplikasi, samakan pesan error.
Assumptions: tidak ada batas panjang judul baru, tidak ada status baru.
Status: AI RECOMMENDED Confidence: HIGH

Yang berubah:
- `src/tasks.js`: tambah 5 helper internal, semua fungsi publik pakai helper yang sama. Pesan lama dipertahankan. Satu-satunya error baru: `invalid store` dan `invalid task id: X` untuk tipe ID yang salah.

Verifikasi:
- `npm test` → 6 pass, 0 fail (fresh).
- Cek manual: `invalid store`, `invalid task id`, `unknown status`, `title must be...` semua keluar jelas.

```text
DELIVERY: PASS
CHECKS: npm test -> 6 pass fresh; node validasi manual -> ok
NOT-APPLICABLE: UI, responsif, aksesibilitas (logika backend saja)
REMAINING RISK: rendah — ID non-number yang dulu jadi "not found" sekarang jadi "invalid task id" (lebih jelas, disengaja).
```

Catatan: `src/cli.js` mengimpor `listTask` (seharusnya `listTasks`) — tidak saya sentuh karena di luar scope "rapikan validasi".
``
