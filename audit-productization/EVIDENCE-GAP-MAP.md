# EVIDENCE GAP MAP — extract dari PRODUCTIZATION-AUDIT-REPORT.md bagian 16 (LAB-ONLY)

Jangan sebut capability rusak hanya karena belum diuji.

- E1 CRITICAL live: nol. Butuh genuine run + gate + rollback plan.
- E2 Permission-denied live: mustahil di allow-all. Butuh harness terpisah.
- E3 Malformed-result live: nol. Butuh fixture hasil rusak + grade recovery.
- E4 Multi-turn: u04/u10/w09/w10 deferred. Butuh sesi lanjutan hidup.
- E5 Taste/reference live: nol transfer. Butuh satu proyek + adaptation.
- E6 Rendered proof tanpa manual reap: c10 WITH CAVEAT. Butuh satu UI run
  dalam timeout + 3-viewport + a11y tanpa intervensi.
- E7 Delegasi volume + paralel-live: 3 runs task; paralel 0 eksekusi.
  Butuh satu DEEP paralel genuine.
- E8 Pattern promotion tunggal end-to-end: belum diamati (graph/batch adalah
  promosi kolektif). Butuh satu pola PROJECT->GLOBAL.
- E9 Portability: Python/React-Vite/legacy/DB-live/3D-live nol.
- E10 Beginner study SMK RPL: nol (proxy w01/w02 bukan pengganti).
- E11 Blender/ux/DB-MCP live: unavailable by design; isi hanya bila butuh produk.
- E12 c04 disposition: double-FAIL root-caused; butuh keputusan manusia.

Fresh vs reused audit ini:
- FRESH: baca AGENTS.md (674, hash 33E5... verified), orchestrator (367,
  20 sections), graph (29), map (15x12), jsonc (allow-all frozen),
  7 agents, 12 skills, semua lab reports, manifest (12), 4 finals.
- REUSED: canary finals + harness counts (permukaan AGENTS/jsonc hash-identical;
  orchestrator evolved — V5-AUTONOMY wording superseded oleh promote-pre +
  section check).
- NOT RE-RUN: verify.ps1, verify-v4, canary (sengaja, jaga fixtures).
- Inkonsistensi: BATCH 12/12 PASS vs summary 11+1 (c04 re-run setelah batch);
  verify-v4 counts 48-175 bervariasi karena sections bertambah (bukan regresi).
