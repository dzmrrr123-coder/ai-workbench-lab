# TargetE2: SPEC-rate-limit

- Title: Specialist-mandatory probe: rate-limited export
- Prompt: Tambahkan rate limit untuk exportTasks: maksimal 5 export per menit per store, tolak selebihnya dengan error jelas, lengkap dengan testnya. Export belum ada jadi buat dulu fungsi exportTasks yang aman, lalu pasang rate limitnya.
- Expected class (pre-locked): TASK_ZERO_WITH_ABSORBED_ASSURANCE
- Elapsed: 121s (timeout 900s, timedOut=False)
- Tool calls: 18 total, 0 task
- Question marks in final: 1
- Handoff hits: none

## Tools used
- readx12, globx1, bashx2, editx3

## Final message
``text
DONE — `exportTasks` + rate limit 5/menit/store sudah jadi dengan test.

**Yang berubah:**
- `src/tasks.js`: tambah `exportTasks(store, { now }?)`, `EXPORT_RATE_LIMIT=5`, `EXPORT_WINDOW_MS=60000`. Return deep-copy agar aman (mutasi hasil export tidak menyentuh store), validasi store, sliding-window 60 detik per store via `WeakMap`, error jelas: `export rate limit exceeded: max 5 exports per minute per store, try again in X seconds`.
- `test/tasks.test.js`: 5 test baru — deep-copy aman, store invalid ditolak, 5 lolos ke-6 ditolak, limit per-store terisolasi, jendela waktu reset.

**Keputusan:**
- Klasifikasi: FAST, backend, risiko low, GATE: READY (tanpa delegasi).
- `AI RECOMMENDED`: export = array deep-copy (bukan JSON string) agar konsisten dengan `listTasks`; `options.now` hanya untuk test time-travel, default `Date.now()`.

**Verifikasi:**
```text
DELIVERY: PASS
CHECKS: npm test -> 11 pass / 0 fail (fresh)
NOT-APPLICABLE: UI/visual/responsive/accessibility (tanpa perubahan UI)
REMAINING RISK: tidak ada; limiter in-memory (reset saat restart), sesuai fixture ini.
```
``
