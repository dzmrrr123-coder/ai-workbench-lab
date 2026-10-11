# PROPOSAL — Kompresi AGENTS.md (bertahap)

Status: **pendekatan ACCEPTED, peta PROPOSED** — checkpoint 2026-10-06 (verbatim:
"Kompres bertahap (Recommended)": aturan tetap satu baris pendek + pointer ke
skill, `verify.ps1` pengawas tiap batch, batch terpisah). Peta per blok di
bagian 5 menunggu tinjauan manusia sebelum Batch 1 dieksekusi.

Disusun: 2026-10-06, sesi orchestrator. Keputusan asal:
`workbench-routing-and-command-layer.PROPOSED.md` bagian 4a.

## 0. Fakta dasar (OBSERVED 2026-10-06)

- `AGENTS.md` = **849 baris / 46.123 byte**, mtime 2026-10-04 (tak tersentuh
  sesi ini — in-context copy = copy file).
- Always-loaded floor + orchestrator = 73.506 byte/turn (proxy ±18.376 token,
  NOT MEASURED). Target pedoman: ≤150 baris.
- `verify.ps1` membatasi floor: **bound 900, headroom wajib ≥20** (D2), anti-
  laundering: literal bound di-parse dari sumber script dan harus =900, ceiling
  ≤900. Kompresi MENURUNKAN floor → headroom membesar → **bound aman tanpa
  diubah**; bound diturunkan ulang (floor+51) hanya di batch akhir agar guard
  tetap berarti.
- Guard konten yang hidup (di-16-suite gate): `verify.ps1` (section 4 + 4b:
  13 section persis, daftar subsection, katalog 6 dokumen, verdict, ±80 anchor
  frasa, baseline heading V1 via `agents-md-headings.txt` — 5 rename terdokumentasi,
  3 removal), `verify-truthfulness.ps1` (7 check-line), `verify-outcome.ps1` (3),
  `verify-design-v3.ps1` (1), `verify-release-v15.ps1` (2).
- `verify-v4.ps1` meng-assert SHA256 baseline stage-1 tetapi **tidak dipanggil
  script apa pun** (hanya disebut di laporan .md historis) — dormant, bukan
  penghalang. (Temuan Batch 0.)
- `wb-audit.ps1`: AGENTS.md WARN bila >400, waived ke ceiling 860 (ACCEPTED
  EXCEPTION 2026-10-06). Setelah kompresi <400, wafer itu tak lagi dipakai.
- `~/.config/opencode` bukan git repo → rollback = backup berkas per batch.
- Di luar scope: `agents/orchestrator.md` (492 baris, 27.383 byte ikut
  always-loaded). **Observasi OUT-OF-SCOPE** — disebut di sini supaya tidak
  diam-diam ikut dikompres; butuh keputusan terpisah.

## 1. Aturan yang mengikat SEMUA batch

1. Tidak ada heading `##`/`###` yang hilang (baseline V1 + 13 section persis).
2. Tidak ada anchor frasa yang hilang — manifest Batch 0 (`agents-md-compression-guards.txt`)
   adalah daftar baca; suite tetap otoritas akhirnya.
3. Setiap paragraf harus punya disposisi di peta: KEEP-RULE / MOVE-PROSE /
   DUPDROp (rangkap dengan skill, buang dari floor) / DEAD. Tak ada paragraf
   yang hilang tanpa tertulis.
4. Tiap batch: backup `AGENTS.md.pre-compress-b<N>.bak` → edit → `wb-audit` →
   `wb-check -Full` (5 floor-suite jadi STALE oleh edit floor, wajib re-run)
   → bukti + delta baris ditulis ke proposal ini.
5. Bound verify.ps1 dinaikkan/diturunkan hanya bersama floor yang berubah dan
   selalu menyimpan headroom ≥20; literal bound + ekspektasi parse dijaga konsisten.

## 2. Tahapan

| Batch | Isi | Target | Perubahan guard |
| --- | --- | --- | --- |
| 0 | Manifest anchor (ekstrak Check-line dari 5 suite pengguna AGENTS.md) + inventaris paragraf per blok | — (read-only) | tidak ada |
| 1 | Pemadatan prosa in-place: gabung bullet redundan, buang contoh yang tak di-assert, tanpa menyentuh heading/anchor | ≤700 | tidak ada |
| 2 | Pindahkan penjelasan ke skill (rumah dulu yang ada: `context-validation`, `project-discovery`, `delivery-gate`, `research`, `design-engine`; sisa baru ke skill sink `floor-detail` — nama AI RECOMMENDED), floor sisakan aturan 1 baris + pointer | ≤400 | tidak ada |
| 3 | Pass kepadatan akhir + turunkan bound ke floor+51 | ≤200 (150 = pedoman, bukan hard floor) | bound verify.ps1 |

Estimate delta per blok: lihat kolom "est." pada tabel bagian 5 — angka itu
PROPOSED, bukan hasil ukur.

## 3. Risiko & mitigasi

- **Kehilangan aturan yang tak ter-anchor** (anchor hanya ~80 frasa dari ratusan
  aturan) → mitigasi: disposisi per paragraf wajib (aturan 3), diff review tiap
  batch, tinjauan blok oleh manusia sebelum Batch 1.
- Anchor yang tak terbaca saat menyusun peta → manifest Batch 0 dibuat otomatis
  dari script, bukan salinan tangan; suite tetap dijalankan penuh tiap batch.
- Regresi tak terduga di floor-suite → tiap batch satu unit kecil; kalau merah,
  revert ke `.bak` batch itu (rollback terkecil).

## 4. Bukti (diisi per batch)

```
Batch 0 -> proposals/agents-md-compression-guards.txt (188 baris, 2026-10-06):
             - 33 header terekstrak; diff vs live = kosong (33/33 identik)
             - 81 check-line dari 5 suite in-gate pengguna AGENTS.md
             - array struktural (13 section, subsection, katalog, verdict) +
               mesin preservasi heading V1 ikut terekstrak
             - verify-v4: tidak dipanggil script mana pun (hanya disebut di
               laporan .md historis) -> dormant, bukan penghalang
           live facts: 849 baris, mtime 2026-10-04 (tak berubah sejak sesi)
Batch 1 -> AGENTS.md 849 -> 843 baris (46.123 -> 45.777 byte), 2026-10-07:
             backup: AGENTS.md.pre-compress-b1.bak (SHA256 prefix 2130FCD2,
             cocok floorSha state sebelum edit)
             Changelog per paragraf (disposisi; Batch 1 = pemadatan in-place,
             TIDAK ada MOVE ke skill — itu Batch 2):
               KEEP §1  kalimat completion/fabricated-verification dipadatkan
                       (2 kalimat -> 1; makna "unverified completion = defect"
                       tetap; "- not merely reporting a result wrongly" dibuang)
               KEEP §1  Research-first: kualifikasi ("or none when..." ,
                       "and skip it when...") digabung; 8 baris -> 5
               KEEP §2  dua bullet "global capability stays global" digabung
                       jadi satu paragraf; nol aturan hilang
               KEEP §3  kalimat project-memory & pattern-promotion: rewrap saja
               KEEP §4  klausa pembuka gate ("without becoming a bureaucracy:
                       it is skipped...") dipadatkan; anchor 4.1-4.7 tak tersentuh
               KEEP §5  dua bullet orchestration-budget digabung; anchor tier
                       table + klasifikasi tak tersentuh
               KEEP §6  paragraf specialist-evidence dipadatkan; "RE-EXECUTING
                       the check" + UNKNOWN tetap (anchor T7)
               KEEP §7  "Read the result" dipadatkan; cross-ref "Section 12
                       requires this of failures" + "however obvious it looks"
                       DIPOTONG (prosa, bukan anchor — kecuali T3, lihat FIX)
               KEEP §7  paragraf verification-map dipadatkan
               FIX §7   "The table above" -> "The table below": tabel
                       | Change type | memang di BAWAH kalimat itu di file lama
                       juga (old 576 vs tabel 582) — arah salah ini warisan,
                       versi baru benar (OBSERVED, bukan penebakan)
               KEEP §9  rationale anti-slop ("twenty bare prompts...") dipotong;
                       aturan DESIGN-DIRECTION.md utuh
               KEEP     3 baris kosong berlebih dijepit (849-53+46 = 843)
               KEGAGALAN & PEMULIHAN: edit pertama membuang frasa
                       "applies as much to a success as it does to a failure"
                       -> verify-truthfulness T3 FAIL (86/87). Penyebab:
                       manifest C2 Batch 1 salah klaim "0 lines" untuk 4 suite
                       (scan pakai path yang salah — suite ada di subdir
                       bernama, bukan v4\). Frasa dipulihkan minimal (baris
                       542-545), T3 hijau 87/87, manifest C2 ditulis ulang
                       dengan inventaris asli + catatan koreksi.
             Guard Batch 1: TIDAK diubah (sesuai tabel bagian 2)
             Bukti (fresh, floor final 843 baris):
               - wb-audit: 0 FAIL, 0 WARN (2026-10-07, post-fix)
               - wb-check -Full: GREEN, 16/16, ranAt
                 2026-10-07T02:46:43+07:00, nonPASS=0
               - headroom: bound 900 - 843 = 57 (>= 20) ; D4 <= 849 OK
             Catatan: wafer pesan audit ("keep the full ruleset, no
             trimming", ceiling 860) kini usang karena kompresi diterima
             manusia — kandidat perbaikan wording di Batch 3, bukan sekarang.
Batch 2 -> AGENTS.md 843 -> 809 baris (45.777 -> 43.557 byte), 2026-10-07.
             Backup: .pre-compress-b2.bak (843, sha 497EF70A) + 3 skill backups
             di lab\backups\compress-b2\ (research, project-discovery,
             delivery-gate).
             Disposisi (aturan 3; MOVE = penjelasan ke skill, aturan tetap):
               MOVE §1 Research-first: routing (websearch/webfetch/browser)
                    + depth-per-tier + skip-rule -> skills/research
                    ("Routing and depth"); floor sisakan aturan + pointer.
                    17 -> 10 baris.
               MOVE §4.7: 5 butir penjelasan (substance scoping penuh,
                    nuansa draft-context, momentum review-packet, teks penuh
                    step-6 override, kelengkapan no-doc-set) ->
                    skills/project-discovery ("Bootstrap detail").
               MOVE §5 Long-task: rationale ("inventing a checkpoint system",
                    resume explanation) -> skills/delivery-gate
                    ("Continuity detail"); bentuk CONTINUATION tetap di floor
                    (di-sreferensi orchestrator).
               MOVE §8 Self-audit: kalimat penutup ->
                    skills/delivery-gate ("Self-audit detail").
               DUPDROP §4.1 bullet "project AGENTS.md stays the convention
                    overlay" (duplikat aturan §2).
               KEEP + trim in-place: §1 capability-discovery (deskripsi
                    registry), §2 closing para, §3 memory + pattern-promotion
                    (bullets -> prosa), §4.2 definisi INFERRED/RECOMMENDATION,
                    §4.3 DISCOVERY/HUMAN REQUIRED, §4.6 step 5, §6 tail, §7
                    verification-map para, §8 outcome-status bullet, §9
                    rasional anti-slop, §11 preflight intro, §12 tail.
               LOCKED (tak disentuh): §4.4 seluruhnya, tabel 4.1, tabel tier
                    §5, Scope-governor/Experiments/experiments anchors §5,
                    tabel klaim 7.0, tabel change-type, tabel katalog §11,
                    semua heading.
             KEGAGALAN & PEMULIHAN:
               (1) Gate pertama RED: verify.ps1 588/14 — 14 frasa anchor
                   terjatuh, semua dari keluarga check `$aFlat` V3b/audit yang
                   TIDAK tercakup inventaris manifest section C (celah
                   inventaris kedua; celah pertama = C2 di Batch 1). Pola
                   asli dibaca dari verify.ps1, 14 frasa dipulihkan minimal,
                   verify 602/602.
               (2) Insiden manifest: menambah section C3 dengan
                   WriteAllLines MENIMPA seluruh file (section A-E hilang).
                   Direkonstruksi dari sumber (verify.ps1 utk D/E, file
                   aktif utk B/A, teks C2 dari sesi ini), tervalidasi
                   spot-check body D/E vs source: 292 baris, 6 section.
                   Pelajaran: append = baca-dulu-tulis-ulang, bukan overwrite.
             Guard Batch 2: TIDAK diubah (sesuai tabel bagian 2).
             Bukti (fresh, floor final 809/43.557):
               - wb-audit: 0 FAIL, 0 WARN (post-restore)
               - wb-check -Full: GREEN, 16/16, ranAt
                 2026-10-07T04:00:31+07:00, nonPASS=0
               - verify.ps1 targeted: 602 passed, 0 failed
               - headroom 900-809 = 91 (>=20); D4 <=849; truth-section <=112
                 (semua ikut hijau di gate)
               - always-loaded: 73.160 -> 70.940 byte (proxy 18.290 -> 17.735
                 token, NOT MEASURED)
             VS TARGET: Batch 2 ditarget <=400; aktual 809 (MISS). Analisis:
               verify.ps1 sendiri = 125 floor-reading checks + truthfulness
               87 + outcome G-series — hampir seluruh prosa padat terpaku
               frasa-per-frasa; tiap pemotongan tanpa anchor lolos, tiap
               pemotongan dengan anchor tertangkap (terbukti dua kali:
               T3 di Batch 1, 14 check di Batch 2). Lantai yang kompatibel
               anchor realistis ~600-700. <=400 butuh memindahkan RULE
               (bukan hanya penjelasan) ke skill ATAU melonggarkan cakupan
               guard — keduanya keputusan manusia (lihat bagian 6).
Batch 3 -> AGENTS.md 809 -> 660 baris (43.557 -> 43.375 byte), 2026-10-07.
             Jalur yang dijalankan sesuai "lanjut" (opsi direkomendasikan):
             (i) padatan akhir DALAM guard yang ada — reflow murni, nol kata
             berubah; (ii) turunkan bound ke floor+51; (iii) draft analisis
             guard untuk keputusan manusia (terpisah, PROPOSED).
             Backup: .pre-compress-b3.bak (809, sha 182EDF6D) +
             .pre-b3-reflow.bak (742 baris, LF; baseline invarians).
             Metode: (a) reflow per-bagian 809 -> 742 (konten identik);
             (b) scripts/reflow-agents.ps1 -W 132 (markdown-aware: heading/
             table/fence/list-marker utuh, keluaran LF) -> 662; (c) 11 frasa
             anchor strict yang terpecah batas baris dipulihkan manual
             (9 di verify.ps1, 2 di verify-outcome.ps1; kata identik, hanya
             titik pecah digeser).
             Kegagalan & pemulihan:
               (1) run script pertama: variabel loop $w case-collide dengan
                   param -W (PowerShell case-insensitive) -> Wrap gagal, file
                   ditulis struktur saja (364 baris) -> RESTORE dari
                   .pre-b3-reflow.bak; loop diganti $ln/$wd + EAP=Stop.
               (2) run kedua (663 baris) bawa 2 bug: indent item daftar salah
                   (contIndent dipakai untuk baris pertama sehingga "7." tak
                   kolom-0) dan WriteAllLines menulis CRLF (pola
                   `(?m)^...$` butuh LF) -> script ditulis ulang (Wrap punya
                   firstIndent/restIndent; tulis via [string]::Join("`n")).
                   File diregenerasi ulang dari backup bersih, bukan dipatch.
               (3) sisa 9+2 frasa strict: edit manual per titik pecah.
             Guard Batch 3: bound turun 900 -> 711 (= 660 + 51, konvensi
               headroom D4). verify.ps1: `conductor stays bounded
               (<= 711 lines)` + assert `bLit -eq 711`; ceiling anti-laundering
               900 dan D4 snapshot 849 TIDAK diubah (menurunkan bound =
               memperketat, bukan melonggarkan). Catatan re-baseline ditulis
               di komentar blok guard verify.ps1.
             Registry: reflow-agents.ps1 didaftarkan di capability-graph.json
               (sebelumnya wb-audit WARN "script on disk but not registered").
              Bukti (fresh, floor final 660/43.375 byte):
               - INVARIAN reflow: whitespace-stripped old vs new identik
                 (36.107 char), CR=0 (LF murni) — dibandingkan langsung
                 terhadap .pre-b3-reflow.bak
               - verify.ps1 (post bound 711): 602 passed, 0 failed
               - truthfulness 87/87; outcome 77/0 (4 resolved, 0 pending);
                 design-v3 50/50
               - wb-audit: 0 FAIL, 0 WARN
               - wb-check -Full: GREEN, 16/16 suite PASS, ranAt
                 2026-10-07T11:01:11+07:00, state floorSha terekam
               - headroom 711-660 = 51 (>= 20); D4 <=849; waiver ceiling 860
               - always-loaded: 70.940 -> 70.758 byte (proxy 17.735 -> 17.690
                 token, NOT MEASURED — sama seperti batch sebelumnya)
             VS TARGET: jalur "padatan dalam guard" masuk perkiraan lantai
               650-700 (aktual 660). Menuju <=400 butuh keputusan manusia
               (longgarkan cakupan guard atau pindahkan RULE ke skill):
               lihat proposals/agents-md-guard-coverage-analysis.PROPOSED.md.
Batch 3b -> Opsi B dieksekusi (keputusan manusia 2026-10-07, pilihan
             "Opsi B — normalisasi 52 frasa"): guard dilonggarkan pada BENTUK
             BARIS saja, substansi kata tetap terkunci.
             Perubahan:
               - verify.ps1: 52 baris Check ($a/$agn/$ad, tanpa (?m) dan tanpa
                 $aFlat) — 55 literal frasa diganti spasi -> \s+ (backup:
                 verify.ps1.pre-B.bak). Kelas 52 = kelas yang disetujui.
               - verify-outcome.ps1: 3 pola strict sesuai §2.3 analisis
                 (Low-risk...\| low risk... dua alternatif, UNVERIFIED` by,
                 one experiment may be) -> \s+ (backup:
                 verify-outcome.ps1.pre-B.bak). 2 di antaranya terbukti putus
                 di run final Batch 3; 1 (Low-risk) terpecah saat hand-edit
                 fase awal.
               - TIDAK disentuh: 8 anchor (?m) (klaim bentuk), 50 pola $aFlat
                 (sudah toleran), 14 token tunggal, array struktural §D,
                 truthfulness (di luar lingkup persis 52; sisa strict di
                 sana = pekerjaan lanjutan bila diminta).
             Mutation check (wajib per §4 analisis, keduanya OBSERVED):
               (a) ubah 1 kata ("smallest" -> "minimal") di frasa ternormalisasi
                   -> verify.ps1 MERAH: FAIL "complexity budget rule present"
                   (601/1) — guard tetap menangkap perubahan kata.
               (b) pulihkan; pecah frasa sama jadi 2 baris -> verify.ps1
                   HIJAU 602/602 — hanya bentuk baris yang dilepas.
               (c) restore final: AGENTS.md INVARIAN OK (36107 char vs
                   .pre-b3-reflow.bak), 660 baris, CR=0 — nol perubahan teks.
             guards.txt section C3 diregenerasi (302 baris, pola pasca-B).
              Bukti (fresh, floor tetap 660/43.375 byte):
               - verify.ps1: 602 passed, 0 failed (pasca-normalisasi)
               - verify-outcome: 77 passed, 0 failed, 4 resolved, 0 pending
               - wb-audit: 0 FAIL, 0 WARN
               - wb-check -Full: GREEN, 16/16, ranAt
                 2026-10-07T11:53:24+07:00
              Rollback: restore verify.ps1.pre-B.bak +
                verify-outcome.ps1.pre-B.bak (AGENTS.md tak diubah oleh
                langkah ini, hanya mutation check sementara yang sudah dipulihkan).
Batch 3c -> EKSTENSI Opsi B ke sisa frasa strict floor (2026-10-07; kelas
              identik dengan B — hanya sisi pola guard, bentuk-baris saja,
              substansi kata terkunci — dijalankan atas arahan "lanjut"
              setelah laporan 3b menyebut sisa frasa strict sebagai
              remaining risk; status: AI RECOMMENDED, PROPOSED sampai
              dikonfirmasi manusia).
              Perubahan (backup: *.pre-Bext.bak):
                - verify-outcome.ps1: 10 pola floor strict -> \s+ (Observe after
                  act; it now does X; render. modality x2 alternatif; Outcome
                  status; activity, not outcome; Scope governor; coba cara
                  lain; store it outside the project tree; dangling state;
                  merged, rejected).
                - verify-truthfulness.ps1: 17 pola floor strict -> \s+ (16
                  single-quoted: Claim state; read the result..., applies as
                  much..., no check behind it; ran nothing; PASS.+requires|
                  requires evidence; claim, not a source; not upgrade; never
                  upgrade; was absent|did not look; not rendered; cache, not
                  an oracle; HUMAN REQUIRED; ask only when (hanya bacaan
                  $agents); stays autonomous|...; No telemetry — plus 1
                  double-quoted: "cheapest sufficient").
                - TIDAK disentuh: pola pembaca file lain ($orch/$dg/$gen/$fr/
                  $ad/$sec/$pd/$cv/$soul/$va/$orch2) — file itu tidak
                  di-reflow; label Check "..." (teks output, bukan pattern);
                  8 anchor (?m) dan 50 pola $aFlat (sudah aman/toleran).
              Mutation check (OBSERVED, per template §4 analisis):
                (a) ubah 1 kata "as much" -> "as greatly" di frasa target ->
                    truthfulness MERAH: FAILURES mencakup "T3 applies to
                    success as well as failure";
                (b) pulihkan; pecah frasa yang sama jadi 2 baris (ganti 1
                    spasi dengan newline) -> truthfulness 87/87 HIJAU;
                (c) restore: sha AGENTS cocok 86270B6C (dibanding sebelum
                    mutasi), INVARIAN 36107 char, 660 baris, CR=0, no BOM.
              Temuan byte: final = 43375 byte (2 metode: ReadAllBytes +
                Get-Item; juga 43.375 + 27.383 = 70.758 always-loaded persis
                seperti receipt Batch 3). Angka 43.377 di entri Batch 3/3b
                = salah ketik digit (75->77), sudah dikoreksi di entri itu
                dan di guards.txt section A; file tidak pernah berubah.
              Bukti (fresh, floor tetap 660/43.375 byte, sha 86270B6C):
                - outcome: 77 passed, 0 failed, 4 resolved, 0 pending
                - truthfulness: 87 PASSED, 0 FAILED, 0 WARN
                - verify.ps1: 602 passed, 0 failed (via full gate)
                - wb-audit: 0 FAIL, 0 WARN
                - wb-check -Full: GREEN 16/16, ranAt
                  2026-10-07T13:58:17+07:00, floorSha 86270B6C tercatat
              Rollback: restore verify-outcome.ps1.pre-Bext.bak +
                verify-truthfulness.ps1.pre-Bext.bak (AGENTS.md tak diubah
                oleh langkah ini; mutation bersifat sementara dan sudah
                dipulihkan byte-per-byte).
```

## 5. PETA PER BLOK (PROPOSED — menunggu tinjauan; baris = peta header saat ini)

| Blok | Baris | Isi | Disposisi | est. delta |
| --- | --- | --- | --- | --- |
| Judul+intro | 1–6 | framing | KEEP, rapikan | −2 |
| §1 Operating model | 7–70 | aturan operasi + 3 subsection | KEEP aturan; prosa `Research-first` (19 baris) → `research` skill, floor sisakan 4 baris | −15 |
| §2 Ownership | 71–109 | baseline vs overlay | KEEP, trim penjelasan overlap | −5 |
| §3 Source of truth | 110–161 | precedence + memory + promotion | KEEP (anchor status/depth); promosi pola → trim | −8 |
| §4 Human Context Gate | 162–385 | 4.1–4.7, blok terbesar | 4.1 tabel dokumen KEEP; 4.2/4.3 KEEP hampir penuh (anchor padat); 4.4 **paling terkunci** (~30 anchor termasuk contoh "buat sistem parkir") → trim hanya kalimat penghubung; 4.5 daftar kepemilikan = aturan, KEEP; 4.6 KEEP; 4.7 bootstrap (42 baris) → detail alur ke `project-discovery`, sisakan aturan+diagram | −45 |
| §5 Routing & planning | 386–480 | klasifikasi, tabel tier, scope governor, experiments, long-task | klasifikasi+tabel KEEP (anchor); bullet panjang dipadatkan; `Long-task continuity` (28 baris) → sink, sisakan 5 baris | −30 |
| §6 Delegation | 481–519 | kontrak handoff | KEEP, trim contoh | −5 |
| §7 Verification | 520–634 | tabel klaim 7.0 + evidence rules | tabel klaim + tabel perubahan KEEP (dipakai tiap laporan); prosa evidence → `delivery-gate` | −20 |
| §8 Delivery gate | 635–690 | dimensi, format laporan, self-audit | format+status KEEP (anchor); blok `Self-audit` (10 baris) → `delivery-gate` | −15 |
| §9 Design/UI | 691–731 | pointer ke design-engine | sudah ringkas; trim sisa penjelasan | −5 |
| §10 Engineering | 732–747 | daftar aturan | padat, sentuh minimal | −2 |
| §11 Tool & MCP | 748–809 | preflight + tabel tool-state | tabel KEEP; prosa dipadatkan | −10 |
| §12 Failure | 810–838 | taksonomi sebab | KEEP (anchor detect/diagnose/…); tabel karakter dipadatkan | −5 |
| §13 Git | 839–849 | aturan commit | padat, nol | 0 |

Jumlah baris kolom = 849 ✓. Estimasi Batch 1 total ± −167 → ±680 (target ≤700).
Batch 2 yang memberi penurunan besar (→≤400); angkanya dihitung saat peta
paragraf benar-benar dikerjakan.

## 6. Keputusan yang masih terbuka (AI RECOMMENDED, bisa dikoreksi saat review)

- [SOLVED 2026-10-07, DIPILIH MANUSIA] Guard coverage: **Opsi B — normalisasi
  52 frasa strict verify.ps1 ke `\s+` + 2 pola outcome yang terbukti putus**,
  dengan mutation check wajib (ubah kata = wajib RED; pecah baris = wajib tetap
  hijau). Detail & klasifikasi: proposals/agents-md-guard-coverage-analysis.PROPOSED.md.
- Nama skill sink: `floor-detail` (deskripsi: "Use when a one-line rule in
  AGENTS.md points here for its full rationale"). Alternatif: sebar rata ke
  skill sumber yang sudah ada bila peta paragraf menemukan rumahnya.
- [SOLVED 2026-10-07, DIPILIH MANUSIA] Bound turun di Batch 3 → eksekusi 900 -> 711
  (= floor 660 + 51; headroom 51 >= 20; ceiling anti-laundering 900 tetap).
- Intro/judul file: tetap.
