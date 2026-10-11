# GAP MAP — extract dari PRODUCTIZATION-AUDIT-REPORT.md bagian 5 (LAB-ONLY)

Prioritas = impact x risk x user value x dependency x reversibility.

## Critical

1. Permission posture tidak layak distribusi (allow-all human-accepted;
   fixture G live: project config tidak bisa mempersempit; secrets/
   destruktif/commit unblocked). Blokir distribusi.
2. Tidak ada installer/updater/repair/diagnostics produk (jsonc 0-byte pernah
   melumpuhkan semua invokasi; agent list vs run inkonsisten; hanya
   rollback-* lab + hash tripwire). User tidak bisa pulih sendiri.
3. Recommendation-block emission gap / c04 double-FAIL (34 tools/timeout;
   PROPOSED doc ada, compact block hilang di mode implementasi). Blokir
   promosi intent-engine. Status C2 EXPERIMENTAL.

## High

4. Effort-boundedness / sprawl (c04-run2, c11-run1 orphan, c10 stall 60+ mnt;
   caps hanya c06/c12). C3 OBSERVATION — jangan tambah cap diam-diam.
5. Delegation/parallel tipis (0 task di 15+ runs; hanya u03/final-e2e pakai
   task x2; paralel 3x declined dengan benar, 0 eksekusi). Available,
   correctly declined, unobserved.
6. Harness rapuh di bawah beban (WaitForExit anomali c10 4268s vs 1200s;
   foreground orphan c11; raw JSON auto-cleaned on pass; fixture pollution;
   H1 grading pernah silent-skip, sudah fix + re-run). Jawaban = C1 hermetic.
7. Lifecycle produk berlubang (UPDATE/REPAIR/ARCHIVE/UNINSTALL/MIGRATE
   workbench tidak ada; REFACTOR hanya larangan stealth).

## Medium

8. AGENTS 674/675 + orchestrator 367 + overlap (INTENT vs STRATEGY, verif di
   3 tempat, recovery 7 vs 10, comm 3 lapis). Kendali = pointer-not-paste +
   beku guard. Jangan gabung sekarang.
9. Design taste/reference/motion/visual-QA belum hidup (c10 partial + drafted
   doc; no axe; taste transfer nol).
10. Memory poisoning/stale/konflik belum diuji hidup (prosedur lengkap, demo nol).
11. Observability belum jadi perintah produk (block ada di reply; no diagnose
    command; burden internal saja).

## Low

12. ux-mcp OFF, Blender/DB-MCP UNAVAILABLE/DEGRADED — benar ditandai; jangan
    dibangun tanpa kebutuhan produk.
13. general/qa/frontend/backend underused — benar (economy holds); jangan
    tambah/hapus specialist.
14. Canary regex English-anchored — pragmatis; jangan bangun AI grader.

## Evidence Gap Only (bukan rusak)

E1 CRITICAL live. E2 permission-denied live (butuh harness terpisah).
E3 malformed-result live. E4 multi-turn (u04/u10/w09/w10).
E5 taste/reference live. E6 rendered proof tanpa manual reap.
E7 delegasi volume + paralel-live. E8 pattern promotion end-to-end tunggal.
E9 Python/React-Vite/legacy/DB-live/3D-live. E10 beginner study SMK RPL.
E11 Blender/ux/DB-MCP live. E12 c04 disposition (human).
Inkonsistensi dicatat: BATCH 12/12 PASS (pra c04 re-run) vs summary terbaru
11 PASS + 1 FAIL (c04) — keduanya benar pada waktunya.
