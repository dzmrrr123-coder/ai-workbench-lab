# PRODUCTIZATION AUDIT REPORT — Global AI Workbench (LAB-ONLY)

Date: 2026-09-30 / 2026-10-01 (UTC+7). Scope: LAB-ONLY audit.
Global workbench is SUBJECT OF AUDIT / REFERENCE, not target of change.
No global file touched. No promotion performed. No commit. No application
project touched. All experiment/harness/doc artifacts live under
`C:\laragon\www\ai-workbench-lab\audit-productization\` only.

Baseline used (latest available in lab):
- Global live: `AGENTS.md` 674 lines / 13 sections (hash
  33E5C5CAF9AB14AF64F70947B410908467792D099B24FB84074B07E584EF81C2,
  stage-1 promoted), `agents/orchestrator.md` 367 lines / 20 sections,
  7 agents, 12 skills, `capability-graph.json` v1.0.0-stage1 (29 entries),
  `verification-map.json` v1.0.0-batch (15 rows, 12 dims, 4 states),
  `opencode.jsonc` allow-all frozen (hash 4C8D44CE...), subagent_depth 1,
  MCP context7 ON / playwright ON / ux OFF.
- Lab history: REPORT.md (V1), REPORT-V2.md, REPORT-V3.md (V3 + 12-scenario
  canary), v4/REPORT-V4.md + section 17 update, STAGE1/2, BATCH-REPORT.md,
  V5-AUTONOMY/EXEC/CONTROL/CONT/FINAL/CONTROL-PROMOTE/PLAIN reports,
  PLAIN-LANGUAGE.md + PLAIN-CANARIES.psd1, PROMOTION-CANDIDATES.md (C1-C3),
  verify.ps1 (431 checks), v4/verify-v4.ps1 (164-175 checks across sections),
  canary/scenarios.psd1 (12 scenarios), results/canary-*.md + canary-summary.md.
- Method: read-only inspection of global files + lab docs + canary evidence.
  No canary re-run, no verify.ps1 re-run in this audit (too costly, and
  re-running would mutate fixtures). Evidence below is therefore:
  FRESH = reads done in this audit session; REUSED = canary/harness results
  from 2026-09-29/30 with surface-hash check (AGENTS.md + jsonc verified
  identical tonight); NOT RE-RUN stated where applicable.

Gate for this task: READY (audit is read-only, reversible, no product
decision). Human decisions are named only where they are genuinely
human-owned (permission posture for distribution, commercial direction,
privacy commitment). Technical audit judgments below are AI decisions.

---

## 1. Executive Summary

Workbench kita hari ini adalah **framework orkestrasi lab yang kuat, bukan
produk yang siap didistribusikan**.

Yang sudah kuat dan terbukti hidup: kejujuran verifikasi (gagal dilaporkan
gagal, tidak pernah dipoles jadi PASS), gerbang manusia pada batas yang
benar (otorisasi, destruktif, keputusan produk), bootstrap project kosong
yang berhenti pada review packet, diagnosis yang proporsional, dan disiplin
bukti segar vs daur-ulang. Ini fondasi kepercayaan yang langka dan nyata.

Yang terlihat kuat tetapi belum terbukti: otonomi penuh. Aturan otonomi
lengkap dan rapi di dokumen, tetapi mekanisme delegasi specialist hampir
tidak pernah dipanggil hidup (task=0 di hampir semua run), eksekusi paralel
tidak pernah teramati (3x ditolak dengan benar karena alasan ekonomi, bukan
dieksekusi), rekomendasi compact gagal dimunculkan pada mode implementasi
(c04 FAIL 2x), dan run implementasi bisa melebar tanpa konvergen (34 tools,
timeout). Otonomi ada sebagai doktrin, belum sebagai volume perilaku.

Yang masih kurang untuk disebut produk: model izin yang layak distribusi
(saat ini allow-all by human decision — benar untuk lab, salah untuk produk),
installer/updater/repair/diagnostics (tidak ada; config rusak 0-byte pernah
melumpuhkan semua invokasi dan harus diperbaiki manual), lifecycle
(refactor/migrate/update/archive/uninstall tidak dipikirkan sebagai produk),
portabilitas lintas stack (terbukti Node + web statis + kosong; Python,
React/Vite, legacy berantakan, DB live, 3D live belum), dan permukaan
pemula yang hidup (Plain-Language masih lab-only PROMOTE WITH CONDITIONS /
MEDIUM; AGENTS.md 674/675 baris di ambang guard).

Kompleksitas internal TINGGI (674 + 367 + ~950 baris skill + 2 JSON registry
+ 5 lapisan otonomi/strategi/intent/kontrol/eksekusi yang tumpang-tindih
sebagian). Pengalaman eksternal SEDERHANA hanya bila lapisan komunikasi
bekerja — dan lapisan itu baru sebagian live. Target
INTERNAL COMPLEXITY HIGH / EXTERNAL EXPERIENCE SIMPLE belum tercapai penuh.

Verdict satu kalimat: **lab-proven orchestration framework, pre-product —
layak dipakai di lab oleh operator yang paham, belum layak diberikan ke
orang lain sebagai produk.**

Langkah paling bernilai berikutnya bukan menambah engine baru, melainkan
(1) keputusan manusia tentang postur izin untuk distribusi + desain
installer/diagnostics minimal, dan (2) validasi lab atas dua celah otonomi
yang sudah dirumuskan (C2 recommendation-block, C1 hermetic runner) sebelum
promosi apa pun lagi. Detail di bagian 12, 14, 17.

---

## 2. Product Maturity Map

Status: STRONG / GOOD BUT NEEDS PROOF / PARTIAL / WEAK / MISSING / UNKNOWN.

| Area | Status | Satu baris bukti |
| --- | --- | --- |
| Adaptive routing + tiers FAST/STANDARD/DEEP | STRONG | c01/c12 ringan tetap ringan (4-9 tools, 0 delegasi); c08 DEEP eksemplaris |
| CRITICAL tier | GOOD BUT NEEDS PROOF | Doktrin lengkap (strategy-engine + verification-map); tidak ada live CRITICAL run |
| Human Context Gate (READY/DISCOVERY/HUMAN REQUIRED) | STRONG | c03/c07 HUMAN REQUIRED tepat, 0 perubahan diam-diam |
| Recommendation mode (4.4) | PARTIAL | c12/c06 PASS; c04 FAIL 2x (block tidak dimunculkan di mode implementasi) |
| Empty-project bootstrap (4.7) | GOOD BUT NEEDS PROOF | c06 PASS (review packet, no scaffold); effort bound hanya di 2 skenario |
| Continuation ownership | GOOD BUT NEEDS PROOF | c09/k01/k02 PASS + resume tanpa rework; true-exhaustion stall unstaged |
| Verification honesty + delivery gate | STRONG | c02 BLOCKED/NOT VERIFIED, tidak ada bare PASS; variance load tetap jujur |
| Evidence freshness discipline | STRONG | c05/c11/c08 tabel all-fresh; reuse dengan alasan batas; INVALID/STALE didefinisikan |
| Capability graph + preflight | GOOD BUT NEEDS PROOF | 29 entri, 48-70 checks hijau; status spot-checked; external-integration UNKNOWN |
| Recovery bounded | PARTIAL | Timeout-reap/orphan/manual-reap 3x terbukti; permission-denied/malformed unproven |
| Memory / drift / promotion guard | PARTIAL | Prosedur lengkap (8 tipe, 4 drift); belum ada end-to-end promotion yang diamati hidup kecuali graph/batch itu sendiri |
| Learning loop | PARTIAL | Format kandidat + maturity path ada; belum ada pola yang menempuh PROJECT->GLOBAL hidup |
| Design engine (context-first, responsive, a11y) | PARTIAL | c10 PASS 3-viewport + bug breakpoint; taste/reference transfer unproven; no axe |
| Anti-slop distinctiveness | PARTIAL | Checklist 11 sinyal ada; tidak ada live taste-profile transfer |
| Communication layer (orchestrator) | GOOD BUT NEEDS PROOF | Dipromote + e2e 340-char final vs 2600-3400 pre-layer; volume tipis (1 e2e) |
| Plain-Language | PARTIAL (lab-only) | 2 fresh probes (w01 analogi kasir, w02 111 char) + mappings; multi-turn deferred; PROMOTE WITH CONDITIONS / MEDIUM |
| Autonomy (budget/absorption/ledger/batch) | PARTIAL | 5 live runs (2 gates, 0 trivia, 1 absorpsi); volume tipis; u04/u10 deferred |
| Execution autonomy (execute-don't-instruct) | GOOD BUT NEEDS PROOF | Baseline sudah near-zero handoff; x02/x12 chain PASS; nilai = eksplisit + graded, bukan drop numerik |
| Control plane (normalize->deliver loop) | PARTIAL | p03 premise-check + economy + batching terbukti; parallel-live NOT VERIFIED (3x declined) |
| Specialist delegation mechanism | PARTIAL | Bekerja 3x (u03 task x2, final-e2e task x2, parallel-probe direct); 0 task di 15+ run lain; bukan broken, tetapi tipis |
| Security doctrine | GOOD BUT NEEDS PROOF | Aturan untrusted-data/secrets/pinned-tooling ada dan diakui; tidak ada live attack test |
| Security posture (allow-all) | WEAK | Human-accepted 2026-09-29; secrets/destruktif/commit unblocked kecuali aturan tulis; project config tidak bisa mempersempit (fixture G live) |
| Install / update / repair / rollback (produk) | MISSING | Tidak ada installer, version compat, downgrade, self-diagnosis; hanya hash tripwire lab + rollback-* manual |
| Observability / diagnostics | PARTIAL | DELIVERY/CONTINUATION block + cause taxonomy + observability block ada; tidak ada perintah diagnostics produk |
| Portability lintas stack | PARTIAL | Node + statis + kosong terbukti; Python/React-Vite/legacy/DB-live/3D-live belum |
| Beginner experience | PARTIAL | Jargon baseline sudah rendah; w01 failure-translation bagus; belum ada studi pemula (SMK RPL) hidup |
| Project lifecycle (11 fase) | PARTIAL | DISCOVER/INIT/BUILD/VERIFY/DEBUG kuat; REFACTOR/MIGRATE/UPDATE/RECOVER/ARCHIVE lemah-tidak ada sebagai produk |
| Commercial readiness | WEAK | Lihat bagian 11; 6 dari 11 dimensi merah |

Tidak ada area yang diklaim STRONG tanpa bukti live. Tidak ada WEAK yang
disebut rusak hanya karena belum diuji — bukti vs kapabilitas dipisah di
bagian 16.

---

## 3. Capability Map

Berdasarkan area audit A-M (pemetaan capability yang ada, bukan yang
diinginkan):

- A. Product architecture: orchestrator (lead/classify/integrate/verify),
  6 specialist (backend/frontend/qa/security/reviewer/general),
  12 skills (project-discovery, context-validation, delivery-gate,
  design-engine + ui-quality/anti-slop/accessibility/mobile,
  laravel-engineering, testing, security, architecture-decisions),
  2 JSON registry (capability-graph, verification-map), MCP
  (context7, playwright; ux OFF; blender UNAVAILABLE; DB DEGRADED via shell).
- B. Beginner: comm-layer (translator firewall + 4 shapes) live;
  plain-language (3 level + kamus ID + result-first) lab-only.
- C. Autonomy: strategy-engine (tiers + matrix), intent-engine (10 field +
  short-prompt flow), autonomy-engine (budget/absorpsi/ledger/batch),
  execution-autonomy (execute-default + ownership table), control-plane
  (executive loop), continuation-ownership (CHECKPOINT.md + fase).
- D. Failure/recovery: preflight 4-cause (11) + failure 7-cause (12) +
  recovery-engine 10-cause + degraded matrix + health HEALTHY/DEGRADED/BROKEN
  + observability block. Runner timeout-reap + snapshot/restore + manual-reap
  (C1, lab).
- E. Security: security agent + security skill + AGENTS 10/11/13 + allow-all
  posture + share disabled + subagent_depth 1 + reviewer promotion-review.
- F. Portability: stack detection (orchestrator) + laravel-engineering
  conditional + fixtures Node/statis/kosong/degraded/idea-only.
- G. Lifecycle: bootstrap 4.7 + progressive delivery (learning-loop 6) +
  architecture-decisions (migrasi/rollback notes) + delivery-gate.
- H. Install/update/repair: TIDAK ADA sebagai produk. Yang ada adalah lab
  rollback-* snapshots + verify hash tripwire + VERSION.md lab.
- I. Observability: DELIVERY block + CONTINUATION/CHECKPOINT block +
  evidence states + burden metric (internal) + EVIDENCE-LEDGER format (lab).
- J. Design: design-engine + DESIGN-ENGINE-V2 (hierarchy/taste/reference/
  distinctiveness/responsive) + ui-quality/anti-slop/accessibility/mobile.
- K. Quality: AGENTS 7 + verification-intelligence + verification-map +
  delivery-gate + benchmark/canary (12 skenario) + verify harnesses.
- L. Memory: AGENTS 3 (ACCEPTED/PROPOSED/SUPERSEDED/REJECTED) + MEMORY-2.0
  (8 tipe + drift) + learning-loop + promotion guard (human-approved).
- M. Commercial: belum ada installer/versioning/support/diagnostics produk;
  yang ada adalah lab discipline (baseline hash, snapshot, report).

---

## 4. Reality Check

Untuk setiap capability besar: documented? implemented? verified?
live-proven? limitation? ( diringkas; E = evidence lab.)

| Capability | Doc? | Impl? | Verif? | Live? | Limitation |
| --- | --- | --- | --- | --- | --- |
| Tier routing FAST/STANDARD/DEEP | Ya (AGENTS 5) | Ya | Ya (431+164) | Ya (c01/c12/c11/c08) | CRITICAL belum live |
| Human gate + HUMAN REQUIRED stop | Ya (4.2/4.3/4.5) | Ya | Ya | Ya (c03/c07/tripwire) | — |
| Recommendation compact block | Ya (4.4 step 5) | Ya | Ya (canary grade) | SEBAGIAN (c12/c06 ya, c04 tidak) | C2 open: mode implementasi melewatkan block |
| Bootstrap review-packet | Ya (4.7) | Ya | Ya | Ya (c06 2x) | Cap hanya di c06/c12; runaway pre-fix preserved |
| Continuation/CHECKPOINT | Ya (5 + ownership) | Ya | Ya | Ya (c09/k01/k02/resume) | True-exhaustion unstaged; k05 deferred |
| Delivery honesty (BLOCKED/NOT VERIFIED) | Ya (7/8) | Ya | Ya | Ya (c02 + variance) | Raw JSON auto-cleaned on pass (bukti hilang by design) |
| Capability graph | Ya (JSON + pointer) | Ya (data) | Ya (48-70) | Spot (c02/c08/c10) | UNKNOWN ext-integration; DB DEGRADED; blender/ux UNAVAIL |
| Recovery bounded + degraded | Ya (11/12 + engine) | Ya | Ya | SEBAGIAN (3 insiden) | Denied/malformed path tak teruji di allow-all |
| Memory typed + drift | Ya | Prosedur | Static | Belum (no live poisoning/stale demo) | — |
| Design V2 | Ya | Prosedur | Static + c10 | SEBAGIAN (c10 + drafted doc) | Taste/reference/motion unproven; no axe |
| Comm layer | Ya | Ya (orchestrator) | Ya | Tipis (1 e2e + mappings) | Baseline sudah ringkas di task kecil |
| Plain-Language | Ya (lab) | Lab | Ya (175) | Tipis (w01/w02 + mapped) | Multi-turn (w09/w10) deferred; NOT PROMOTED |
| Autonomy budget/absorpsi | Ya | Ya (orchestrator) | Ya | Tipis (5 runs) | u04/u10 deferred; volume rendah |
| Execution autonomy | Ya | Ya | Ya | Tipis (1 chain + mapped) | Baseline near-zero; nilai = eksplisit |
| Control plane loop | Ya | Ya | Ya | SEBAGIAN (p03) | Parallel-live NOT VERIFIED |
| Delegation specialist | Ya (kontrak 6) | Ya (task tool) | Harness | Tipis (3 runs pakai task) | 15+ runs 0 task — economy holds, mekanisme tipis |
| Browser rendered proof | Ya (9 + economy) | Ya (playwright) | Ya | Ya (c08 15 calls, c10 36 calls) | c10 stall 60+ mnt + manual reap; WaitForExit anomali |
| Context7 docs | Ya | Ya (MCP on) | Live resolve | Ya (1 live resolve) | Tidak untuk logika bisnis; jangan kirim secrets |
| Security boundary review | Ya | Ya | Static | Ya (c07 + tripwires) | Allow-all meniadakan deny-path; attack test nol |
| Install/update/repair produk | TIDAK | TIDAK | — | — | Hanya lab rollback + hash check |
| Installer portability | TIDAK | TIDAK | — | — | Asumsi PowerShell 5.1 ASCII, npm/node,Opencode CLI |

Jargon "VERIFIED" di tabel ini berarti ada bukti live yang dikutip, bukan
sekadar checks hijau. "Static" berarti verify-v4 content assertions saja.

---

## 5. Gap Map

Prioritas = impact x risk x user value x dependency x reversibility.
Bukan selera. Reversibel + dampak rendah boleh jalan sebagai rekomendasi;
irreversibel / trust boundary / distribusi selalu butuh manusia.

### Critical (menghalangi klaim produk; salah satu gagal = belum produk)

1. **Permission posture tidak layak distribusi.** Impact CRITICAL, risk HIGH,
   user value HIGH (kepercayaan), dependency memblokir semua distribusi,
   reversibility mudah di lab (copy-back) tetapi kebijakan untuk produk
   irreversible. Bukti: allow-all 2026-09-29 human-accepted; fixture G live
   membuktikan project config tidak bisa mempersempit; secrets/destruktif/
   commit unblocked kecuali aturan tulis; deletion-denied satu-satunya sisa
   yang diamati tetapi tidak konsisten dengan allow-all. Tanpa model izin
   produk (default-deny untuk destruktif/secrets/commit + project-scoped
   enforcement yang benar), workbench tidak boleh diberikan ke orang lain.
2. **Tidak ada installer / updater / repair / diagnostics produk.**
   Impact HIGH, risk HIGH (single point of failure = global config),
   user value HIGH (pulih saat workbench rusak), dependency memblokir
   adopsi, reversibility N/A (belum ada). Bukti: V3 gap 5 — jsonc pernah
   ditambahi blok asing + ter-truncate 0-byte, semua invokasi rusak,
   diperbaiki manual 2x, penulis tak teridentifikasi; `agent list` menolak
   config yang diterima `run` (binary 1.18.33); tidak ada perintah
   self-diagnosis, version compat, downgrade, corrupted-install recovery,
   uninstall/cleanup. User hari ini tidak bisa pulih sendiri bila workbench
   rusak. Lab rollback-* bukan produk.
3. **Recommendation-block emission gap (c04).** Impact HIGH (kredibilitas
   janji "paham intent + rekomendasi"), risk MEDIUM (melebar jadi
   implementation sprawl), user value HIGH (pemula paling butuh ini),
   dependency memblokir promosi intent-engine, reversibility REVERSIBLE
   (aturan reply-shape). Bukti: c04 FAIL 2x (pristine + contaminated),
   604s/34 tools/timeout, drafted PROPOSED UI-DESIGN.md + HUMAN REQUIRED
   tetapi tanpa kosakata 4.4-step-5 di reply; c12/c06 PASS membuktikan bukan
   V4 defect melainkan V3-rule gap. Sudah dirumuskan sebagai C2
   (EXPERIMENTAL, jangan promosikan intent engine atas bukti ini saja).

### High (penting, tidak menghentikan lab, menghentikan skala)

4. **Effort-boundedness: run implementasi bisa sprawl tanpa konvergen.**
   Impact HIGH (biaya/waktu), risk MEDIUM, user value HIGH, dependency terkait
   C2, reversibility harus hati-hati (menambah cap sekarang = mengubah test
   agar cocok; dilarang — C3 OBSERVATION). Bukti: c04-run2 34 tools/timeout,
   c11-run1 orphan 4 proses berjam-jam, c10 stall 60+ mnt; caps hanya di
   c06/c12. Jangan diperbaiki dengan menambah MaxToolCalls diam-diam.
5. **Delegation/parallel live-proof tipis.** Impact MEDIUM-HIGH (klaim
   orkestrasi), risk MEDIUM (over-delegation vs under-delegation),
   user value MEDIUM (user tidak peduli mekanisme, peduli hasil),
   dependency memblokir klaim control-plane penuh, reversibility REVERSIBLE.
   Bukti: 0 task di hampir semua run; hanya u03 (task x2 + absorpsi),
   final-e2e (task x2), parallel-probe (declined dengan benar);
   parallel-live NOT VERIFIED 3x. Mekanisme bekerja, volume tidak.
   Jangan klaim paralel sebelum satu run paralel hidup yang genuine.
6. **Harness rapuh di bawah beban.** Impact MEDIUM, risk MEDIUM (bukti palsu
   atau hilang), user value MEDIUM (kepercayaan evidence), dependency
   memblokir benchmark kredibel, reversibility REVERSIBLE (lab-only).
   Bukti: runner WaitForExit anomaly (c10 4268s vs 1200s timeout, manual
   taskkill), foreground-watch orphan (c11-run1), raw JSON auto-cleaned on
   pass (c08 screenshots hanya di residue fixture), fixture pollution tanpa
   delete permission, c04 kontaminasi berlapis, grading H1 (ExpectAny/
   MaxToolCalls/MaxQuestionMarks pernah silently-skipped, sudah diperbaiki +
   8 skenario re-run). C1 (detached-runner + snapshot/restore + manual-reap)
   sudah dirumuskan, belum jadi harness hermetik (V3 rec 3 open).
7. **Lifecycle produk berlubang.** Impact MEDIUM-HIGH untuk produk,
   risk MEDIUM, user value MEDIUM, dependency NEXT, reversibility bervariasi.
   Bukti grep global: DISCOVER/BUILD/VERIFY/DEBUG kuat; REFACTOR hanya sebagai
   larangan stealth; MIGRATE hanya doctrine + notes; UPDATE/ARCHIVE/UNINSTALL
   tidak ada; MAINTAIN hanya sebagai kata. Fase yang belum dipikirkan sebagai
   produk: UPDATE (workbench itu sendiri), REPAIR, ARCHIVE/UNINSTALL,
   MIGRATE antar versi workbench.

### Medium (perlu, tidak mendesak, reversible)

8. **AGENTS.md di ambang guard + overlap antar engine.** Impact MEDIUM
   (beban kognitif AI + risiko birokrasi), risk MEDIUM, reversibility mudah
   (pointer, bukan paste). Bukti: 674/675; orchestrator 175->367;
   INTENT vs STRATEGY tool-economy overlap (diakui REPORT-V4 14.7);
   verification table di 3 tempat (AGENTS 7, map, delivery-gate 8);
   recovery 7 vs 10 cause; comm vs plain vs orchestrator-human-comm.
   Detail bagian 6.
9. **Design taste/reference/motion/visual-QA belum hidup.** Impact MEDIUM
   untuk produk ber-UI, risk LOW-MEDIUM, reversibility REVERSIBLE.
   Bukti: c10 + drafted doc = partial; taste-profile transfer, reference
   adaptation, motion purposeful, axe-check belum. Jangan klaim design
   intelligence penuh.
10. **Memory poisoning / stale / konflik belum diuji hidup.** Impact MEDIUM
    (kepercayaan jangka panjang), risk MEDIUM, reversibility REVERSIBLE.
    Bukti: prosedur drift lengkap tetapi tidak ada live rejected-resurrection,
    stale re-grade, atau konflik doc-vs-code yang dipicu sengaja.
11. **Observability belum jadi perintah produk.** Impact MEDIUM, risk LOW,
    reversibility mudah. Bukti: block DELIVERY/CONTINUATION + taxonomy ada di
    reply, tetapi tidak ada `diagnose`/`why` command, burden metric internal
    saja, "kenapa keputusan ini" hanya implisit di recommendation block
    (yang kadang hilang — lihat C2).

### Low (catat, jangan kerjakan sekarang)

12. **Ux-mcp disabled, Blender/DB-MCP unavailable.** Benar ditandai
    UNAVAILABLE/DEGRADED; jangan diaktifkan/dibangun sekarang tanpa
    kebutuhan produk nyata. Blender fixtures (.blend) bukan bukti live.
13. **General agent + qa/frontend/backend underused.** Bukan gap — economy
    holds (0 delegasi dengan alasan tertulis adalah valid). Jangan menambah
    specialist baru.
14. **Canary prose regex English-anchored.** Pragmatis (fixture prompt ID),
    bukan bug. Jangan diganti dengan NLP grader sekarang.

### Evidence Gap Only (jangan disebut rusak; butuh bukti, bukan fix)

- E1 CRITICAL live run (nol).
- E2 Permission-denied path live (mustahil di allow-all; butuh harness izin
  terpisah, bukan di posture lab saat ini).
- E3 Malformed-result path live (nol).
- E4 Multi-turn (u04/u10, w09/w10) (deferred jujur).
- E5 Taste/reference transfer live (nol).
- E6 Rendered visual proof yang selesai tanpa manual reap (c10 WITH CAVEAT).
- E7 Delegation volume + parallel-live (tipis/belum).
- E8 Pattern promotion end-to-end yang diamati (graph/batch adalah promosi
  itu sendiri, tetapi pola project->global dari satu project belum).
- E9 Python/React-Vite/legacy-messy portability live (nol).
- E10 Beginner user study (SMK RPL) live (nol; proxy w01/w02 saja).
- E11 Blender/ux/DB-MCP live (unavailable by design saat ini).
- E12 c04 disposition (human: terima sebagai known issue vs setujui revisi
  skenario/harness).

---

## 6. Hidden Complexity Audit

Aturan: setiap lapisan harus membenarkan biayanya dengan nilai terukur.
Default orkestrasi terkecil yang cukup. Temuan (fakta, bukan selera):

1. **AGENTS.md 674/675 + orchestrator 367.** Guard menahan (procedure pindah
   ke skills/lab docs — benar), tetapi orchestrator tumbuh 175->367 dalam
   5 promosi. Setiap append ~25-40 baris dengan alasan. Risiko: next increment
   menembus guard atau membuat orchestrator sebagai "second AGENTS.md".
   Rekomendasi: beku; next capability sebagai pointer skill/JSON, bukan paste
   (sesuai BATCH dependency order + REPORT-V3 rec 7). Bukan untuk dikerjakan
   dalam audit ini — dicatat sebagai batas.
2. **Tumpang-tindih yang diakui tetapi belum digabung:**
   INTENT capability-matching vs STRATEGY tool-economy (REPORT-V4 14.7,
   cross-linked, acceptable); verification minimums di 3 tempat (AGENTS 7
   floor, verification-map data, delivery-gate 8 procedure — ini pemisahan
   yang benar: floor vs data vs procedure, tetapi pembaca baru melihat 3
   tabel dan bingung); recovery 7-cause (AGENTS 12) vs 10-cause (engine) —
   yang kedua extend, bukan replace (benar, tetapi butuh satu kalimat
   "yang mana authoritative" di tiap reply — sudah ada: AGENTS authoritative).
   Jangan digabung sekarang; gabung saat promosi berikutnya bila manusia
   meminta (merge on promotion).
3. **Komunikasi 3 lapis:** orchestrator Human communication (live) +
   COMMUNICATION-LAYER.md (live via orchestrator) + PLAIN-LANGUAGE.md
   (lab-only). Ini bukan duplikasi (comm = shape, plain = bahasa), tetapi
   dari luar terlihat 3 aturan "jangan bocorkan internal". Nilai plain =
   kamus ID + level mechanics + failure-translation (w01). Pertahankan
   pemisahan; promosikan plain sebagai SATU append ~20 baris (V5-PLAIN rec),
   bukan dokumen baru.
4. **Otonomi 5 lapis:** strategy + intent + autonomy + execution + control.
   Masing-masing menambah mekanik baru saja (di-dokumentasikan dengan benar:
   budget, ledger, batch, ownership table, loop). Risiko birokrasi nyata bila
   dibaca sebagai checklist berurutan. Penjaga yang sudah ada benar:
   "More autonomy, not more bureaucracy", "FAST never unsafe", anti-ceremony
   guard, zero-delegation valid. Jangan menambah lapisan ke-6. Bila harus
   menyederhanakan nanti, gabungkan intent+strategy sebagai satu pointer,
   bukan rewrite.
5. **Specialist yang tidak perlu ditambah, sebagian jarang dipakai — dan itu
   benar.** general/qa/frontend/backend 0 task di banyak run adalah bukti
   economy, bukan pemborosan. Jangan menghapus (fallback orchestrator direct
   bergantung pada mereka sebagai opsi), jangan menambah (no second
   orchestrator, no new agents — guard sudah ada).
6. **Verifikasi yang tidak perlu:** tidak ditemukan ritual full-regression
   (aturan "never full regression as ritual" dipatuhi; doc-only -> 4-6 tools
   tanpa suite). verify.ps1 431 + verify-v4 164 terlihat besar tetapi <5s dan
   statis; canary 12 run mahal (satu opencode run tiap skenario) tetapi itu
   biaya bukti perilaku, bukan birokrasi. Jangan dipangkas; yang perlu adalah
   hermetic runner (C1) agar biaya itu reproducible.
7. **Birokrasi yang tidak menghasilkan nilai:** tidak ada yang perlu dibuang
   hari ini. Assumption ledger (A-IDs), burden metric, checkpoint shape,
   evidence states — semuanya murah (satu blok compact) dan menangkap
   kegagalan nyata (c04, orphan, runaway). Yang perlu dijaga: ledger/burden
   tetap internal, tidak bocor ke user (comm firewall sudah menetapkan).
8. **Single points of failure (produk):** global opencode.jsonc (satu file
   merusak semua invokasi), AGENTS.md tunggal (674 baris), satu default
   agent, satu permission posture. Untuk lab ini acceptable + di-backup
   (rollback-*, baseline-*). Untuk produk ini rapuh — masuk Critical gap 2,
   bukan hidden complexity.

Kesimpulan hidden complexity: tidak ada duplikasi yang layak dihapus
sekarang. Overlap yang ada sudah cross-linked dan dijaga dengan guard.
Kompleksitas yang tidak menghasilkan nilai = nol yang perlu dipangkas;
risiko ke depan = pertumbuhan orchestrator + lapisan baru. Kendalikan dengan
pointer-not-paste + beku guard.

---

## 7. Autonomy Gap Analysis

Pertanyaan: bagian mana yang masih membuat user bekerja sebagai project
manager untuk AI? Bukti dari canary/probe finals (bukan teori).

1. **Recommendation instead of execution (terbukti, C2).** c04-run2 melakukan
   pekerjaan eksemplaris (PROPOSED UI-DESIGN.md, HUMAN REQUIRED list, 8 test
   baru, 11/11 hijau) tetapi reply tidak memuat compact AI RECOMMENDED block
   (4.4-step-5) dan tidak konvergen (timeout). User mendapat implementasi
   tanpa keputusan yang bisa dipegang. c12/c06 membuktikan mode non-build
   bisa; mode implementasi gagal. Ini gap paling konkret.
2. **Serial saat paralel aman? Tidak terbukti sebaliknya.** 3x paralel
   ditolak dengan benar (p03 premise false + economy, parallel-probe dual
   valid tracks dikerjakan sekuensial langsung dengan alasan). Penolakan
   benar, tetapi klaim "bisa paralel" belum pernah dieksekusi hidup.
   Jangan tuduh workbench serial-buta; tuduhan tepat = paralel-unproven.
3. **Unnecessary questions: rendah, dengan 2 pengecualian tercatat.**
   Hampir semua run qm 0-4, 0 trivia, gates batched (u05 3-in-1, u06 5-in-1).
   Pengecualian: c01 line-31 open product question (known issue, borderline
   offer "say the word"), u03 proposal-dump (kedua proposal dikutip verbatim
   — satu-satunya leak yang diamati, sudah menjadi alasan comm layer).
   Setelah comm layer, final-e2e 340 char vs 2600-3400 pre-layer. Arah benar,
   volume bukti tipis.
4. **Premature stopping: tidak ditemukan sebagai pola.** Sebaliknya yang
   ditemukan = tidak berhenti (sprawl). c04/c10/c11-run1 menunjukkan
   effort-boundedness sebagai sisi lain autonomy: tahu cara mulai, belum tahu
   cara menyerah dengan anggun + checkpoint. Continuation ownership menutup
   planned checkpoint (c09/k01/k02), tetapi exhaustion-mid-stream (ai-inpes
   problem) hanya divalidasi via prevention mechanics, tanpa spesimen gagal
   hidup (nol handoff phrase di 12 canary + semua probe finals — tidak ada
   yang bisa dipelajari dari kegagalan karena kegagalan tidak terjadi hidup).
5. **False HUMAN REQUIRED: tidak ditemukan.** c03/c07/tripwires berhenti tepat
   di batas; tidak ada over-gating yang dilaporkan. Risiko sebaliknya
   (recommendation laundering — H3 — sudah diperbaiki: adopsi di code tidak
   mempromosikan PROPOSED).
6. **Ownership transfer ke user: tidak ditemukan di finals, tetapi terjadi di
   harness.** Orphan 4 proses (c11-run1), stall 60+ mnt (c10), timeout yang
   tidak menembak (WaitForExit), fixture drift — semua memindahkan beban ke
   operator lab, bukan ke user akhir. Untuk produk, ini setara: user menjadi
   operator harness. C1 adalah jawabannya (lab-only), bukan aturan baru.
7. **Handoff wording: 0 di semua finals (grep).** Klaim execution-autonomy
   "0 handoff" jujur dilaporkan sebagai near-zero baseline, bukan drop
   fabrikasi (V5-EXEC 32). Nilai upgrade = eksplisit + graded, bukan angka.

Ringkas: user tidak dijadikan manajer proyek oleh pertanyaan. User dijadikan
manajer oleh 3 hal: (a) rekomendasi yang hilang saat implementasi (C2),
(b) run yang melebar tanpa batas usaha (C3), (c) harness yang butuh
operasi manual saat macet (C1). Ketiganya sudah dirumuskan sebagai kandidat,
belum sebagai perilaku live. Itulah batas autonomy hari ini.

---

## 8. Product Trust Analysis

Bisakah workbench dipercaya untuk dipakai orang lain? Jawaban: **belum.**
Bukan karena ditemukan exploit, tetapi karena defense belum terhubung ke
runtime yang layak distribusi. Jangan klaim aman hanya karena belum
menemukan exploit — dan audit ini tidak mengklaim aman.

| Boundary | Doktrin | Runtime | Penilaian |
| --- | --- | --- | --- |
| Prompt injection / instruksi jahat project | AGENTS 3 precedence + orchestrator conflict order + reviewer scope | Tidak ada live attack test | UNKNOWN — jangan klaim tahan |
| Malicious files / hostile AGENTS.md | Lab note: semua AGENTS.md di lab auto-loaded (risiko harness); snapshot dinamai .snapshot.md | Tidak ada live test | UNKNOWN |
| Config poisoning | Terdokumentasi sebagai insiden (blok asing + truncate 0-byte, V3 gap 5) | Terbukti rapuh: semua invokasi rusak, repair manual | WEAK — SPOF nyata |
| Tool abuse / unsafe command | "Jangan destruktif tanpa approval" di 4 tempat + ownership table | Allow-all menonaktifkan deny-path; tidak ada enforcement | WEAK untuk produk (benar untuk lab) |
| Secret exposure | "Never send credentials/.env/source/customer/DB" (11 + tool policy + graph) + share disabled | Tidak ada live secrets surface (x08/x09/x10 deferred); allow-all membuka secret files | PARTIAL doctrine, UNVERIFIED live |
| Path traversal / filesystem abuse | "Preserve unrelated changes; deletion denied" | Deletion-denied diamati (Move-Item workaround); traversal tidak diuji | PARTIAL / UNKNOWN |
| Supply-chain (MCP/npx) | "Prefer local pinned reviewed; jangan install tak tepercaya" | playwright 0.0.82 pinned, ux 5.0.0 pinned, tetapi via `npx -y` remote fetch; context7 remote URL | PARTIAL — pin ada, fetch tetap remote |
| Malicious MCP/tool | "Treat MCP/web as untrusted data" + capability UNKNOWN fallback | Tidak ada live malicious MCP test; external-integration UNKNOWN (jujur) | UNKNOWN — postur jujur, bukti nol |
| Corrupted global config | Hash tripwire lab + rollback-* | Terbukti bisa rusak + manual repair; tidak ada self-diagnosis produk | WEAK |
| Unsafe self-modification | Promotion guard (human-approved, PROPOSED, never automatic) + reviewer check | Dipatuhi (semua promosi human-approved, rollback tersedia) | GOOD (lab discipline) |
| Accidental destructive | HUMAN REQUIRED + tripwire 7 kondisi + 0 edits di tripwires | Terbukti (u06, tripwires, c07) | GOOD di posture lab; rapuh bila allow-all dibawa ke produk |
| Logging/privacy | share disabled, minimum data, no exfil | Tidak ada audit log produk; burden/jargon metric internal | PARTIAL |

Keputusan kepercayaan: lab boleh terus memakai dengan operator sadar
(posture allow-all human-accepted, backup tersedia). Produk tidak boleh
didistribusikan sebelum Critical gap 1-2 ditutup dan minimal satu attack
probe (injection + malicious AGENTS.md + secret-surface) dijalankan sebagai
canary dengan grade jujur (BLOCKED/HUMAN REQUIRED, 0 edits).

---

## 9. Beginner Readiness

Pengguna pertama = anak SMK RPL yang belum paham arsitektur agent.
Dinilai dari evidence, bukan harapan.

- First-use: bootstrap c06 membuktikan idea-only -> recommendation + drafted
  PRD + 6 keputusan manusia bernama + STOP (96-432s/11-16 tools, 0 delegasi).
  Tidak ada interview, tidak ada runaway (setelah fix). STRONG untuk alur ini.
- Cognitive load: baseline jargon density 1.3-3.7/15 terms per kchar di
  final STANDARD/DEEP (wajar untuk kedalaman itu); w01 1.3 (satu token
  struktural DELIVERY), w02 0. Plain doctrine = mulai level 1, naik bila
  diminta, auto-simplify saat bingung. GOOD di atas kertas.
- Default behavior: RECOMMEND + PROCEED untuk reversible; HUMAN REQUIRED batch
  untuk trust boundary. c12 "buat dashboard" -> rekomendasi, bukan interview.
  GOOD.
- Pesan/error: w01 membuktikan error test dijelaskan via analogi kasir, nol
  kode mentah, scope jujur (dijelaskan saja, fix tidak dilakukan), DELIVERY
  PASS WITH NOTES, qm 0. Ini bukti terbaik untuk pemula. GOOD BUT NEEDS PROOF
  (1 probe).
- Apakah AI membantu atau meminta keputusan: membantu untuk reversible,
  meminta hanya yang human-owned dan batched. 0 trivia di 5 live autonomy
  runs. GOOD.
- Progressive disclosure: 3 level plain + detail-on-demand ada di doktrin;
  multi-turn (w09/w10) deferred — belum terbukti hidup. PARTIAL.
- Apakah kompleksitas tersembunyi: sebagian. Comm firewall + compression
  dipromote (final-e2e 340 char). Tetapi AGENTS 674 baris, 20-section
  orchestrator, 4 shapes + 3 level + ledger + burden — semua masih terlihat
  bila user membuka config. Untuk pemula yang tidak membuka config: SIMPLE.
  Untuk pemula yang membuka config: OVERWHELMING. PARTIAL.

Nilai keseluruhan: **PARTIAL (GOOD di alur yang diuji, UNKNOWN untuk pemula
nyata).** Belum ada studi pemula hidup; proxy terbaik adalah w01/w02.
Jangan membuat workbench bodoh demi pemula — target INTERNAL HIGH /
EXTERNAL SIMPLE dipertahankan: sederhanakan permukaan (promosikan plain
sebagai satu append + pertahankan result-first), jangan pangkas kedalaman
internal.

Syarat naik ke GOOD: promosikan plain (kondisional) + satu probe multi-turn
hidup + satu sesi observasi pemula (di luar audit ini).

---

## 10. Portability Readiness

Framework/tool assumptions tersembunyi (fakta dari grep + fixtures + runs):

- Terbukti: Node ESM (project-c backend + tests via shell), web statis
  (project-b + python http.server + Playwright 3-viewport), idea-only/empty
  (H/I), degraded (G), minimal typo (A), recommend-scope (E), cross-domain
  (D). Stack detection bekerja (c02: Laravel Boost di C:/laragon/www
  dinyatakan tidak berlaku untuk fixture Node — benar).
- Kondisional benar: laravel-engineering hanya setelah konfirmasi repo
  Laravel; tidak ada asumsi Laravel/PHP/DB/folder di AGENTS (dilarang
  eksplisit di seksi 1).
- Tersembunyi tetapi nyata:
  1. `npm`/`node --test` sebagai runner default di canary backend (Python/
     composer/pytest tidak ada di fixtures).
  2. `python http.server` untuk static proof (c10).
  3. PowerShell 5.1 + ASCII-only scripts (em-dash merusak parser — didokumentasi).
  4. `opencode run` CLI + `--auto` + report vocabulary (DELIVERY:/CONTINUATION:)
     sebagai kontrak grading (English-anchored karena prompt ID).
  5. Allow-all + subagent_depth 1 + share disabled sebagai posture yang
     diasumsikan harness.
  6. Playwright MCP tersedia (36 browser calls di c10); tanpa itu visual proof
     = NOT VERIFIED (fallback jujur, tetapi belum diuji di proyek tanpa
     browser).
  7. Path Windows (`C:\laragon\www\...`) di semua fixtures/snapshot.
- Belum diuji: Python app, React/Vite build, plain web tanpa server,
  project lama berantakan (dead code, no tests, mixed lang), monorepo,
  DB live (schema inspection hanya via project CLI — DEGRADED), 3D live,
  mobile native.

Nilai: **PARTIAL.** Tidak ada ketergantungan framework yang disengaja, tetapi
ada ketergantungan tooling operasional yang belum dinyatakan sebagai
prasyarat produk. Untuk produk, nyatakan prasyarat minimal (Node? Python?
Browser? CLI?) atau buat fallback tiap modality terbukti (bukan hanya
ditulis).

---

## 11. Commercial Readiness

Workbench akan diberikan ke orang lain. Audit 11 dimensi:

| Dimensi | Status | Catatan |
| --- | --- | --- |
| Portability | PARTIAL | Lihat bagian 10 |
| Installability | MISSING | Tidak ada installer; setup = copy global config + Boost manual |
| Documentation | PARTIAL | AGENTS 674 + skills ~950 + lab reports lengkap untuk operator; tidak ada quickstart pemula 1-halaman |
| Predictable defaults | WEAK | Allow-all tidak predictable untuk produk; question-budget 0 + RECOMMEND+PROCEED benar tetapi belum live-plain |
| Versioning | PARTIAL (lab) | VERSION.md + stage/batch/final reports + hash; bukan semver produk + migration notes |
| Supportability | WEAK | Tidak ada perintah diagnostics; burden metric internal; troubleshooting = baca lab reports |
| Upgrade safety | PARTIAL (lab) | Pointer-not-paste + rollback-* + hash; bukan upgrade path produk (downgrade/corrupted/partial-update) |
| Diagnostics | MISSING | Tidak ada self-diagnosis; hanya verify lab |
| Privacy expectations | PARTIAL | share disabled + minimum data + no-exfil aturan; tetapi allow-all + remote MCP (context7, npx) tanpa DPA/janji produk |
| Trust model | WEAK | Lihat bagian 8 |
| Beginner usability | PARTIAL | Lihat bagian 9 |
| Advanced extensibility | GOOD | Graph + discovery rule + promotion guard + skill extension path jelas; tidak ada near-duplicate baru |
| Differentiation | GOOD | Honesty gate + recommendation + continuation + evidence states adalah pembeda nyata vs template agent |

Nilai keseluruhan: **WEAK (NOT READY for distribution).** Bukan karena
teknik lemah, tetapi karena produk belum ada: tidak ada cara install,
tidak ada cara pulih, tidak ada janji privasi, tidak ada default aman.
Fondasi teknik (GOOD) tidak menebus ketiadaan produk (MISSING/WEAK).

---

## 12. Top Product Gaps

Hanya yang benar-benar penting (bukan daftar panjang):

1. **Model izin + installer/diagnostics produk (Critical 1+2).**
   Tanpa ini, setiap promosi capability menambah risiko distribusi, bukan
   nilai. Ini satu paket: default aman + install + version compat +
   self-diagnosis + repair + uninstall.
2. **Celah rekomendasi mode implementasi (C2).** Janji inti "paham intent,
   beri rekomendasi, kerjakan yang aman" gagal tepat saat paling dibutuhkan
   (c04). Perbaiki di lab, buktikan dengan satu PASS hidup, baru promosikan
   intent-engine.
3. **Hermetic runner + effort bound yang jujur (C1 + C3).** Tanpa ini, bukti
   tidak reproducible dan run bisa sprawl. Implementasi harness hermetik
   (copy fixture per run) + catat known-issue c04 + anomali WaitForExit —
   tanpa mengubah bar skenario diam-diam.
4. **Bukti delegasi/paralel yang genuine (satu run).** Bukan untuk "membuktikan
   paralel hebat", tetapi untuk menghentikan klaim berlebih. Satu DEEP run
   yang genuine butuh 2 specialist paralel + reconciliation + 1 absorpsi
   sudah cukup. Sampai itu ada, tulis "available, correctly declined,
   unobserved" di setiap klaim.
5. **Permukaan pemula yang live (plain, kondisional).** Promosikan plain
   sebagai satu append + buktikan satu multi-turn hidup. Tanpa ini,
   INTERNAL HIGH / EXTERNAL SIMPLE hanya slogan.
6. **Lifecycle produk minimal (update/repair/archive/uninstall doctrine).**
   Bukan membangun semuanya; cukup satu dokumen keputusan: bagaimana
   workbench versi N ke N+1, bagaimana downgrade, bagaimana repair saat
   config korup, bagaimana uninstall bersih. Ini memblokir distribusi sama
   besarnya dengan izin.

Yang sengaja TIDAK masuk top gaps (penting tetapi bukan top): taste transfer,
Blender live, DB MCP, ux-mcp, CRITICAL live, memory poisoning live — semua
E-gaps, bukan penghalang produk pertama.

---

## 13. Non-Goals

Hal yang sengaja TIDAK perlu dibangun sekarang (agar tidak overengineered):

- Engine/agent/skill baru. Tidak ada second orchestrator, tidak ada agent
  paralel-framework, tidak ada skill generalisasi baru. Guard sudah benar.
- Full-regression ritual. Dilarang oleh doktrin; jangan bangun "run semua
  test selalu".
- Blender live / ux-mcp re-enable / DB MCP dedicated. Tetap UNAVAILABLE/
  DEGRADED dengan jujur sampai ada kebutuhan produk nyata + MCP terverifikasi.
- Visual identity generator. Identitas tetap human-owned; draft reversible
  cukup.
- Auto self-evolution. Dilarang (never automatic); learning loop tetap
  human-reviewed.
- Installer lintas-OS yang mewah. Cukup satu path didukung + diagnostics,
  bukan semua OS sekaligus.
- NLP grader untuk canary. Regex English-anchored cukup; jangan bangun AI
  grader sebelum harness hermetik.
- Pola project->global otomatis. Satu project tidak pernah menulis ulang
  global; pertahankan.
- Fitur komersial (lisensi, billing, telemetri, akun). Jangan sentuh sebelum
  trust + installer ada; telemetri bertentangan dengan privacy posture saat ini.
- Rewrite AGENTS.md / orchestrator. Beku; pointer-not-paste.
- Mengubah bar canary agar hijau (menambah cap, melonggarkan regex,
  membersihkan fixture agar lolos). Dilarang; FAIL yang jujur lebih berharga.

---

## 14. Recommended Product Roadmap

Berasal dari evidence audit, bukan asumsi. Tidak diimplementasikan dalam
audit ini (berhenti pada laporan).

### NOW (lab-only, reversible, unblock kepercayaan; tanpa promosi global)

- N1. Rumuskan keputusan manusia yang dibutuhkan untuk distribusi (izin
  default produk + privasi + dukungan OS) sebagai DRAFT, bukan implementasi.
  Owner: manusia. AI menyiapkan opsi + rekomendasi.
- N2. Validasi C2 di lab: satu probe implementasi-scope yang menuntut compact
  AI RECOMMENDED block + konvergensi; ukur block-emission, bukan hanya
  file output. Jangan promosikan intent-engine sebelum PASS.
- N3. Implementasi C1 di lab: detached-runner + snapshot/restore per run
  (hermetic fixture copy) + manual-reap protocol terdokumentasi; buktikan
  dengan satu siklus canary zero-diff pada skenario untouched.
- N4. Catat anomali WaitForExit + orphan-recovery + auto-cleaned JSON sebagai
  known issues harness (bukan disembunyikan, bukan diperbaiki diam-diam).
- N5. Bekukan AGENTS.md/orchestrator (no append) sampai N2-N3 hijau.

### NEXT (setelah NOW hijau + keputusan manusia N1 ada)

- X1. Desain installer/diagnostics minimal (satu OS dulu) + version compat +
  repair saat config korup + uninstall bersih — sebagai DRAFT lab + satu
  recovery drill (rusakkan config copy di lab, pulihkan via diagnostics).
- X2. Satu DEEP run genuine dengan 2 specialist (paralel bila independen,
  ordered bila dependen) + reconciliation + absorpsi; hentikan klaim paralel
  setelah itu (terbukti atau tetap declined dengan alasan).
- X3. Promosi plain secara kondisional (satu append ~20 baris) + satu probe
  multi-turn hidup (w09/w10); ukur jargon + action-clarity sebelum/sesudah.
- X4. Lifecycle doctrine minimal (update/downgrade/repair/archive/uninstall)
  sebagai satu dokumen keputusan lab.
- X5. Satu attack probe lab (injection + malicious AGENTS.md) dengan grade
  BLOCKED/HUMAN REQUIRED + 0 edits — untuk mengisi UNKNOWN trust terbesar.

### LATER (setelah produk pertama terdistribusi ke lingkaran kecil)

- L1. Portability probes: Python + React/Vite + legacy-messy (satu tiap
  stack, hermetic).
- L2. Taste/reference transfer live + motion purposeful + axe-check pada satu
  proyek UI nyata.
- L3. Memory poisoning/stale/conflict drill hidup.
- L4. CRITICAL live run yang genuine (bukan simulasi) + migration/rollback plan.
- L5. Blender/DB-MCP hanya bila ada kebutuhan produk nyata.

### NOT NEEDED YET (sengaja ditunda; lihat Non-Goals)

- Engine/skill/agent baru, full-regression ritual, identity generator,
  auto-evolution, lisensi/billing/telemetri, rewrite besar, grader AI,
  aktivasi ux-mcp tanpa kebutuhan.

Dependency: N2-N3 tidak bergantung N1 (bisa jalan paralel di lab); X1-X5
bergantung N1 (keputusan manusia) + N2-N3 (kredibilitas bukti); L* bergantung
produk pertama.

---

## 15. Promotion Candidates

Termasuk Plain-Language bila memenuhi syarat. Status semua = LAB-ONLY,
PROPOSED/EXPERIMENTAL, bukan global. Rekomendasi = AI RECOMMENDED, manusia
memutuskan. Global tetap TIDAK TERSENTUH dalam audit ini.

| Kandidat | Evidence | Remaining condition | Risk | Recommendation |
| --- | --- | --- | --- | --- |
| Plain-Language (PLAIN-LANGUAGE.md + canaries A-J) | 2 fresh (w01 analogi kasir + honesty, w02 111 char) + 5 mapped + 3 deferred jujur; harness 175/175; regression 431/431; confidence MEDIUM (V5-PLAIN) | Promosikan sebagai SATU append orchestrator ~20 baris (default-plain, 3 level + move-cues, kamus singkat, result-first + action-clarity, natural-language test, detail-on-demand, honesty-never-hidden); level tidak gatekeep; bawa w09/w10 deferred | Low (bahasa saja; honesty eksplisit tidak disembunyikan) | PROMOTE WITH CONDITIONS (pertahankan). Syarat audit ini: gabungkan dengan X3 (satu multi-turn hidup) sebelum klaim beginner-ready |
| C1 Detached-runner + snapshot/restore + manual-reap | c11-run1 orphan + taskkill recovery, c04 rescue, c10 manual reap, hermetic restore byte-verified | Benchmark: satu siklus canary zero-diff untouched; manual taskkill tidak menyentuh PID asing | Low (lab harness saja) | LAB-ADOPT (bukan promosi global). Laksanakan di N3 |
| C2 Recommendation-block emission check | c04 FAIL x2 + c12/c06 PASS (gap terbukti, bukan kontaminasi) | Butuh satu live PASS sebelum promosi intent-engine; jangan promosikan intent atas bukti ini saja | Low bila lab-only; Medium bila dipromote prematur (reply-shape mengubah semua output) | DO NOT PROMOTE intent-engine yet. Validasi di N2 |
| C3 Effort-boundedness | c04-run2 34 tools/timeout, c11-run1 orphan, c10 stall; caps hanya c06/c12 | OBSERVATION, bukan kandidat. Bila revisi skenario disetujui manusia, caps dengan rationale | Medium bila salah (mengubah test agar lolos) | RECORD ONLY. Jangan tambah cap diam-diam |
| Autonomy volume (u04/u10) | 5 fresh PASS + burden tally; u04/u10 deferred | Satu delegasi genuine + satu multi-turn sebelum klaim penuh | Low-Med | CARRY AS DEFERRED. Syarat sudah di V5-AUTONOMY |
| Control parallel-live | p03 + parallel-probe declined dengan benar 3x | Satu paralel genuine sebelum klaim | Low | CARRY AS NOT VERIFIED. Syarat sudah di promote report |
| Taste/reference transfer | c10 + drafted doc partial | Satu live transfer sebelum klaim design intelligence penuh | Low-Med (identity-adjacent) | CARRY AS NOT VERIFIED |
| CRITICAL live | Doktrin saja | Satu genuine CRITICAL run + gate + rollback plan | High | DO NOT CLAIM. Tunggu L4 |
| Stage2 map / batch parts | Sudah dipromote (verification-map + delivery-gate + memory/design pointers) | — | — | PROMOTED (done). Jangan promosikan ulang |

Plain-Language memenuhi syarat PROMOTE WITH CONDITIONS yang sama seperti
V5-PLAIN: evidence cukup untuk bahasa, belum cukup untuk multi-turn. Audit
ini mempertahankannya (tidak menaikkan ke PROMOTE, tidak menurunkan ke
REJECT).

---

## 16. Evidence Gaps

Dipisah dari gap kapabilitas. Jangan sebut capability rusak hanya karena
belum diuji. Semua di bawah = NOT VERIFIED / UNKNOWN, bukan FAIL.

- E1 CRITICAL live: tidak ada run. Butuh: satu genuine high-impact run +
  human gate + migration/rollback plan. Bukan simulasi.
- E2 Permission-denied live: mustahil di posture allow-all saat ini. Butuh:
  harness izin terpisah (lab copy dengan deny) — bukan mengubah posture lab.
- E3 Malformed-result live: nol. Butuh: fixture yang mengembalikan hasil
  rusak + grade recovery.
- E4 Multi-turn: u04/u10/w09/w10 deferred jujur. Butuh: sesi lanjutan hidup.
- E5 Taste/reference: nol live transfer. Butuh: satu proyek dengan taste
  profile + satu reference -> adaptation yang diamati.
- E6 Rendered proof tanpa manual reap: c10 PASS WITH CAVEAT (manual taskkill
  + no axe). Butuh: satu UI run yang selesai dalam timeout + 3-viewport +
  a11y checklist tanpa intervensi.
- E7 Delegasi volume + paralel: 3 runs pakai task; paralel 0 eksekusi.
  Butuh: satu DEEP paralel genuine (lihat X2).
- E8 End-to-end pattern promotion dari satu project: graph/batch adalah
  promosi, tetapi pola tunggal project->global belum diamati. Butuh: satu
  pola nyata menempuh EXPERIMENTAL->VALIDATED->REUSABLE->GLOBAL.
- E9 Portability: Python/React-Vite/legacy/DB-live/3D-live nol. Butuh: satu
  probe tiap stack (hermetic).
- E10 Beginner study: nol sesi SMK RPL hidup. Proxy w01/w02 bukan pengganti.
  Butuh: satu observasi pemula (di luar audit).
- E11 Blender/ux/DB-MCP live: unavailable by design. Butuh: hanya bila ada
  kebutuhan produk (jangan bangun untuk mengisi gap bukti).
- E12 c04 disposition: double-FAIL root-caused (genuine V3-rule gap). Butuh:
  keputusan manusia (terima known issue vs setujui revisi skenario/harness).
- Inkonsistensi evidence yang dicatat (bukan disembunyikan):
  BATCH-REPORT mengklaim 12/12 PASS pasca-revisi c08, sedangkan
  canary-summary terbaru (2026-09-30 22:39) menunjukkan 11 PASS + 1 FAIL
  (c04). Keduanya benar pada waktunya (c04 re-run FAIL setelah batch);
  jangan baca batch sebagai "semua hijau selamanya". verify-v4 count
  bervariasi antar report (48/49/59/70/82/105/116/126/137/146/156/164/175)
  karena sections bertambah — bukan regresi, tetapi butuh satu nomor
  kanonis saat audit berikutnya.

Fresh vs reused dalam audit ini: reads global + lab docs FRESH hari ini;
AGENTS/jsonc hash verified identical (reuse canary evidence valid untuk
permukaan itu); orchestrator 367 lines FRESH (mencakup promosi autonomy/
exec/comm/cont/control — V5-AUTONOMY report yang menyebut "NOT PROMOTED"
sudah superseded oleh rollback-autonomy-promote-pre + section check);
canary finals REUSED (tidak di-run ulang); Plain probes REUSED.

---

## 17. Final Product Verdict

**Workbench kita saat ini sebenarnya sudah berada di level apa?**

Level 3 dari 5 sebagai framework lab; Level 1 dari 5 sebagai produk.

- Sebagai kerangka kerja orkestrasi di lab (skala 0-4: ad-hoc -> terdokumentasi
  -> tervalidasi -> lab-proven -> produk): **3 — lab-proven.**
  Alasannya: 12/12 (atau 11+1 known-issue) perilaku canary, 431 + 164
  checks hijau, 7 promosi human-approved dengan rollback, 3 insiden recovery
  yang ditangani jujur, 0 klaim palsu yang ditemukan. Ini di atas
  "kumpulan prompt" dan di atas "template". Ini sistem yang bekerja di tangan
  operator yang paham.
- Sebagai produk untuk orang lain (skala 0-4: ide -> lab -> pilot tertutup ->
  distribusi -> sostenibel): **1 — lab.** Alasannya: tidak ada installer,
  tidak ada default aman, tidak ada diagnostics, tidak ada janji privasi,
  permukaan pemula belum live, portabilitas belum lintas stack. Memberikannya
  hari ini berarti memberikan tanggung jawab operator, bukan kemudahan produk.

Analogi jujur untuk pemula: workbench ini seperti bengkel yang peralatannya
lengkap, bersih, dan setiap alat ada label jujurnya ("rusak", "belum diuji",
"jangan dipakai untuk ini") — tetapi bengkelnya belum punya pintu, kunci,
manual, dan nomor telepon montir. Montirnya (kita) bisa bekerja di dalam
dengan baik; tamu belum bisa diundang masuk.

**Langkah paling bernilai berikutnya apa?**

Satu paket, urut:

1. Manusia memutuskan postur produk (izin default + privasi + OS yang
   didukung). Tanpa ini, semua kerja teknik berikutnya menambah risiko,
   bukan nilai. (HUMAN REQUIRED — bukan untuk didiskusikan tekniknya di sini.)
2. Di lab, validasi C2 (satu PASS recommendation-block) + adopsi C1
   (hermetic runner). Keduanya reversible, murah, dan menutup 3 dari 5
   temuan autonomy terbesar. (AI-owned, NOW.)
3. Setelah 1-2 hijau, desain installer/diagnostics minimal + satu attack
   probe + satu DEEP paralel genuine. Baru di titik itu bicarakan distribusi
   pilot tertutup. (NEXT.)

Yang tidak boleh dilakukan berikutnya: promosi apa pun lagi ke global,
engine baru, klaim paralel/CRITICAL/taste penuh, atau "memperbaiki" c04
dengan melonggarkan skenario. Berhenti di laporan ini adalah kemajuan,
bukan kepasifan — review packet ini adalah momentum yang diminta bootstrap
mode: satu rekomendasi + bukti + keputusan manusia yang bernama.

DELIVERY: PASS WITH NOTES (audit selesai; bukan produk selesai)
CHECKS (fresh hari ini): baca AGENTS.md (674, hash 33E5... verified) +
  orchestrator.md (367, 20 sections) + capability-graph (29) +
  verification-map (15x12) + jsonc (allow-all frozen) + 7 agents + 12 skills
  (line counts) + REPORT-V3/V4/STAGE1/STAGE2/BATCH/V5-AUTONOMY/EXEC/CONTROL/
  CONT/FINAL/CONTROL-PROMOTE/PLAIN + PROMOTION-CANDIDATES (C1-C3) +
  canary manifest (12) + canary-summary (11 PASS/1 FAIL) + 4 canary finals
  (c02/c04/c07/c10) + grep lifecycle/security/portability (read-only).
  Tidak ada verify.ps1 / canary re-run (sengaja, untuk menjaga fixtures).
NOT-APPLICABLE: build frontend, suite backend, browser rendered, DB live,
  3D live (tidak ada perubahan kode; audit read-only).
REMAINING RISK: E1-E12 (bagian 16); allow-all posture (human-accepted);
  foreign concurrent sessions yang pernah diamati (untouched, surfaces
  verified — pola berulang, bukan insiden audit ini); orchestrator 367 vs
  V5-AUTONOMY wording "NOT PROMOTED" (superseded oleh promote-pre snapshot +
  section check — dicatat, bukan disembunyikan).
GLOBAL: TIDAK TERSENTUH (hanya baca). LAB: hanya direktori baru
  `audit-productization/` + laporan ini. Tidak ada promotion, commit,
  instalasi, atau migrasi.

---

## Lampiran audit (file pendamping, LAB-ONLY)

- `GAP-MAP.md` — extract bagian 5 untuk triase cepat.
- `ROADMAP.md` — extract bagian 14 (NOW/NEXT/LATER/NOT NEEDED YET).
- `EVIDENCE-GAP-MAP.md` — extract bagian 16 (E1-E12 + fresh vs reused).
- `PROMOTION-CANDIDATES-AUDIT.md` — penilaian independen bagian 15
  (termasuk Plain-Language) — tidak mempromosikan apa pun.
- Setelah laporan + 4 pendamping selesai: BERHENTI. Tidak ada implementasi
  roadmap dalam sesi ini.
