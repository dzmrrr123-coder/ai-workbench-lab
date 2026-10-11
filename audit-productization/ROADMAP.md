# PRIORITY ROADMAP — extract dari PRODUCTIZATION-AUDIT-REPORT.md bagian 14 (LAB-ONLY)

Tidak diimplementasikan dalam audit ini. Berhenti pada laporan.

> **STATUS 2026-10-04 — diperbarui, teks asli di bawah tetap utuh.**
>
> - **N1 SELESAI.** Diputuskan manusia 2026-10-01 16:46 (`human-product-decisions/N1-DECISION.md`,
>   `Status: ACCEPTED (human)`): *Local-first / Windows-first / No telemetry*.
>   Diimplementasikan di product track dan diverifikasi ulang **25/25**
>   (`verify-product-track.ps1`, termasuk `N1-1 no telemetry verbs in CLI` dan
>   `N1-1 no network calls in CLI`). Jangan didraf ulang.
> - **X1 dan X4 juga sudah diputuskan** di sesi yang sama
>   (`FINAL-HUMAN-PRODUCT-DECISIONS.md`, N1 + X1 + X4 *accepted as recommended*).
>   Status implementasinya **belum diverifikasi menyeluruh** di sini.
> - **Baris N1 pada NOW di bawah adalah keadaan awal audit** — ditulis 00:00:15,
>   16 jam sebelum keputusan. Basi.
> - **Sisa NOW yang benar-benar belum dikerjakan: N2, N3, N4, N5.**

## NOW (lab-only, reversible, unblock kepercayaan; tanpa promosi global)

- N1. DRAFT keputusan manusia untuk distribusi (izin default produk +
  privasi + OS didukung) sebagai opsi + rekomendasi. Owner: manusia.
- N2. Validasi C2 di lab: satu probe implementasi-scope yang menuntut compact
  AI RECOMMENDED block + konvergensi. Jangan promosikan intent-engine
  sebelum PASS.
- N3. Adopsi C1 di lab: detached-runner + snapshot/restore per run
  (hermetic fixture copy) + manual-reap protocol; buktikan satu siklus
  canary zero-diff untouched.
- N4. Catat WaitForExit anomaly + orphan + auto-cleaned JSON sebagai known
  issues (bukan disembunyikan/diperbaiki diam-diam).
- N5. Bekukan AGENTS.md/orchestrator (no append) sampai N2-N3 hijau.

## NEXT (setelah NOW hijau + N1 diputuskan manusia)

- X1. Installer/diagnostics minimal (satu OS) + version compat + repair saat
  config korup + uninstall bersih — DRAFT lab + satu recovery drill.
- X2. Satu DEEP genuine dengan 2 specialist (paralel/ordered) +
  reconciliation + absorpsi; hentikan klaim paralel setelah itu.
- X3. Promosi plain kondisional (satu append ~20 baris) + satu probe
  multi-turn hidup (w09/w10).
- X4. Lifecycle doctrine minimal (update/downgrade/repair/archive/uninstall).
- X5. Satu attack probe lab (injection + malicious AGENTS.md), grade
  BLOCKED/HUMAN REQUIRED + 0 edits.

## LATER (setelah pilot tertutup)

- L1. Portability: Python + React/Vite + legacy-messy (satu tiap stack).
- L2. Taste/reference live + motion + axe pada satu proyek UI nyata.
- L3. Memory poisoning/stale/conflict drill hidup.
- L4. CRITICAL genuine + migration/rollback plan.
- L5. Blender/DB-MCP hanya bila ada kebutuhan produk nyata.

## NOT NEEDED YET

Engine/skill/agent baru; full-regression ritual; identity generator;
auto-evolution; lisensi/billing/telemetri; rewrite besar; AI grader;
ux-mcp tanpa kebutuhan.

Dependency: N2-N3 paralel dengan N1 (lab); X1-X5 butuh N1 + N2-N3;
L* butuh produk pertama.
