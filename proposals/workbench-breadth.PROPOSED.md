# PROPOSAL — Perluasan & Penguatan Global Workbench (breadth → depth)

Status: **ACCEPTED → INSTALLED 2026-10-06.** Manusia memilih batch
**"Semua 11 sekaligus"** via checkpoint pertanyaan sesi yang sama.

**Bukti pemasangan (2026-10-06):**
- 11 skill dibuat: `api-design`, `automation-scripting`, `data-analysis`,
  `desktop-app`, `devops-deployment`, `i18n-localization`,
  `llm-app-engineering`, `mobile-app`, `performance`, `seo-analytics`,
  `technical-writing` (total **50 folder**; tiap SKILL.md lolos cek
  frontmatter name/description di gate)
- Riset 6 domain cepat-pindah via websearch (Tauri/Electron, RN/Flutter,
  SEO/GEO, RAG 2026, Polars/pandas, Core Web Vitals) + 5 domain praktik
  mapan (automation, devops, api, technical-writing, i18n)
- Guard count 39 → **50** di 6 titik: `verify.ps1` (`$expected` +11 nama,
  `50 skill folders exactly`, komentar histori, V3b),
  `verify-truthfulness.ps1` T16, `verify-outcome.ps1` (2 assertion), label
  `wb-check.ps1` → `skills/ (50)`
- `capability-graph.json`: +11 entri → **69 entri** (backup
  `.pre-regupdate.bak` disegarkan, JSON tervalidasi, 0 duplikat)
- `wb-check.ps1 -Full` → **TOTAL GREEN, 16/16 suite** (run segar pascapasang:
  verify 599/0 · truthfulness 87/0 · outcome 77/0 · spec 12/12)
- Rollback: pinggirkan 11 folder → revert 6 titik guard + hapus 11 entri
  graph → `wb-check -Full` hijau

Disusun: 2026-10-06, sesi orchestrator.

Permintaan manusia (conversation, verbatim):
> "aku pengen kau tetap mengembangkan global workbench dari berbagai skill
> ga cuma bisa buat web, aplikasi, dan game tapi banyak hal. jika semua hal
> sudah kau pelajari untuk global workbench, fokus lah mengembangkan skill
> yg sudah ada saat itu"

## 1. Peta cakupan saat ini (OBSERVED — inventaris 2026-10-06)

**39 skill + 7 agent** (`backend, frontend, general, orchestrator, qa,
reviewer, security`).

| Domain | Kondisi |
| --- | --- |
| UI/visual & UX | **Terkuat** — 11 skill (design-engine, ui-quality, anti-slop*, accessibility, mobile, themes, designing-*) |
| Proses/delivery | **Kuat** — 12 skill (delivery-gate, discovery, context-validation, spec/tickets/plans, research, retro, dll.) |
| Engineering | **Kuat** — code-review, testing, TDD, debugging, security, architecture, laravel, mcp-builder, worktrees, vs-architect |
| Game | Cukup — game-development (baru, prototipe tervalidasi manusia) |
| **Data & analisis** | **Kosong** — nol skill |
| **DevOps/infra/deploy** | **Kosong** |
| **API design (kontrak HTTP)** | **Kosong** (mcp-builder khusus MCP; laravel khusus routes) |
| **Dokumentasi untuk manusia** | **Kosong** (writing-* khusus agen/rencana/prosa singkat) |
| **Mobile app (RN/Flutter/PWA)** | **Kosong** (`mobile` = responsive layout saja) |
| **Performance/profiling** | **Kosong** |
| SEO, i18n, spreadsheet, LLM-app, desktop | Kosong — prioritas rendah |

## 2. Self-audit kapabilitas (wajib, AGENTS.md §8)

- **Kelompok anti-slop (7 folder)** — dicek langsung: `anti-slop` sudah jadi
  stub redirect 23 baris ke `antislop` ("full checklist moved into antislop").
  **Bukan duplikasi hidup** — pola core+satelit yang sudah pernah digabung.
  Tidak ada tindakan.
- Trigger tiap skill existing berbeda (dicek dari frontmatter description
  39 file) — tidak ditemukan tumpang tindih lain yang layak digabung.

## 3. Kandidat skill baru — Fase A (breadth)

Preseden `game-development`: **tiap skill = riset dulu (Context7/web) →
tulis SKILL.md → `capability-graph.json` +N → guard count → `wb-check -Full`
hijau → catat di proposal ini.** Satu per satu, gate hijau tiap pemasangan.

| # | Skill | Trigger (kapan dipakai) | Alasan gap |
| --- | --- | --- | --- |
| 1 | `data-analysis` | "analisa data ini", CSV/JSON/Excel, statistik dasar, chart | Domain besar, nol representasi |
| 2 | `automation-scripting` | "otomatisakan/bikin skrip" — PowerShell, Node, file ops, penjadwalan | Nol representasi; permintaan harian umum |
| 3 | `devops-deployment` | Docker, CI/CD, environment, deploy, logging | Nol representasi; proyek nyata selalu butuh |
| 4 | `api-design` | desain endpoint REST, kontrak, versioning, bentuk error, OpenAPI | Hanya MCP & routes framework |
| 5 | `technical-writing` | README, docs, how-to, changelog untuk **manusia** | writing-* khusus dokumen agen |
| 6 | `mobile-app` | app Android/iOS (RN/Flutter/PWA) — bukan layout | `mobile` = responsive web saja |
| 7 | `performance` | profiling & optimasi web/backend, "kenapa lambat" | Nol representasi |

### Kandidat ditunda (tulis terpisah, setelah Fase A dinilai)

`seo-analytics`, `i18n-localization`, `llm-app-engineering` (RAG/eval —
sebagian tertutup vs-architect), `desktop-app` (Tauri/Electron).

## 4. Fase B — penguatan skill yang sudah ada

Dilakukan **setelah** breadth selesai (permintaan manusia: "fokus ke skill yg
sudah ada"). Isi: baca 39 skill, perkuat yang tipis/berumur, perbarui
contoh yang kedaluwarsa, perkuat cross-link antar skill — tanpa menambah
folder baru.

### Batch 1 — cross-link (dikerjakan 2026-10-06, sesi lanjutan)

**Pengukuran awal (OBSERVED):** dari 51 skill, **21 skill tidak disebut oleh
skill mana pun** — hanya bisa ditemukan lewat deskripsinya sendiri, bukan
lewat tetangganya.

**Ditambahkan (7 berkas, kalimat tautan; deskripsi dan frontmatter tidak
disentuh):**

| Berkas | Tautan yang ditambahkan | Menutup inbound |
| --- | --- | --- |
| `code-review/SKILL.md` | sisi "producing" → `receiving-code-review` | receiving-code-review |
| `testing/SKILL.md` | diagnosis setelah failure mereproduksi → `systematic-debugging` | systematic-debugging |
| `architecture-decisions/SKILL.md` | bentuk modul/seam → `codebase-design`; kandidat arsitektur → `vs-architect` | codebase-design, vs-architect |
| `to-tickets/SKILL.md` | setelah tiket terbit → `implement-spec` | implement-spec |
| `writing-plans/SKILL.md` | batas waktu tetap + rubrik juri → `competition-delivery` | competition-delivery |
| `antislop/SKILL.md` | daftar sibling di blok References | antislop-ui, antislop-code |
| `laravel-engineering/SKILL.md` | bagian baru "Neighbouring skills" → `api-design`, `security` | (outbound 0 → 2; inbound tetap 0) |

**Hasil:** skill dengan inbound 0 turun **21 → 11** (scan ulang sesudah seluruh
edit).

**Sisa inbound 0 (11), dengan alasannya:**

- Skill lama (4): `laravel-engineering`, `dispatching-parallel-agents`,
  `mcp-builder`, `game-development`. `dispatching-parallel-agents` dan
  `mcp-builder` tidak punya tetangga yang menunjuk kepadanya secara jujur —
  memaksakan tautan justru slop. `laravel-engineering` outbound-nya kini 2
  (masih inbound 0: belum ada yang menyebut nama skill itu).
- Skill baru hasil breadth (7): `automation-scripting`, `desktop-app`,
  `devops-deployment`, `i18n-localization`, `llm-app-engineering`,
  `seo-analytics`, `technical-writing`.

`api-design` keluar dari daftar ini setelah `laravel-engineering` menunjuk
kepadanya.

**Bukti (dijalankan sesudah seluruh edit):**

```
scan inbound ulang -> 11 skill inbound 0 (dari 21)
wb-audit.ps1       -> 0 FAIL, 0 WARN
wb-check.ps1 -Full -> TOTAL GREEN, 16/16 (verify 602/0, truthfulness 87/0,
                      outcome 77/0, release-v15 64/0) — 95,8 detik
```

**Insiden saat batch ini:** penambahan di `antislop` mendorong file 499 → 506
baris dan memicu WARN `quality degrades past 500`. Tautan dipadatkan jadi satu
baris dan digabung dengan baris referensi tanpa baris kosong → **500 baris**,
WARN hilang. Threshold tidak dinaikkan.

**Rollback:** `~/.config/opencode` bukan git repo, jadi rollback batch ini =
menghapus kalimat tautan pada tujuh berkas di tabel; tabel itulah artefaknya.
Kalimatnya lokal dan berdiri sendiri.

### Batch 2 — cross-link lanjut + isi ulang skill tipis (dikerjakan 2026-10-06)

**Ditambahkan (10 berkas; deskripsi/frontmatter tidak disentuh):**

| Berkas | Tautan / isi | Menutup inbound |
| --- | --- | --- |
| `writing-for-agents` | batas "dokumen untuk agen" vs "dokumen untuk manusia" → `technical-writing` | technical-writing |
| `security` | review vs desain: → `api-design`, dan pipeline LLM → `llm-app-engineering` | api-design |
| `performance` | "terasa lambat" vs "ditemukan" → `seo-analytics` | seo-analytics |
| `architecture-decisions` | keputusan rollback vs pipeline → `devops-deployment` | devops-deployment |
| `code-review` | mekanisme sub-agent paralel → `dispatching-parallel-agents` | dispatching-parallel-agents |
| `llm-app-engineering` | tool = MCP server → `mcp-builder` | mcp-builder |
| `api-design` | kontrak vs kerangka kerja → `laravel-engineering`; kontrak untuk LLM → `mcp-builder` | — |
| `mobile-app` | aplikasi desktop → `desktop-app` | desktop-app |
| `designing-frontend-interfaces` | daftar companion skill + `game-development` | game-development |
| `research` | **diisi ulang**: 12 → 25 baris | (inbound sudah 5 dari Batch 1) |

**Isi `research` yang ditambahkan** (bukan tautan, ini skill tipis yang jadi
tujuan 5 skill): kapan skill ini *tidak* dipakai (satu pertanyaan library →
Context7, satu fakta hidup → `websearch` langsung, tanpa file), kontrak
keluaran (tanggal, status klaim per kata, gap yang tidak ditutup, konflik
dua sisi yang dilaporkan), dan larangan mengirim source/kredensial ke layanan
eksternal.

**Hasil:** skill dengan inbound 0 turun **11 → 2**.

**Sisa inbound 0 (2) — keputusan "tidak ditutup", bukan pekerjaan tertunda:**
`automation-scripting` dan `i18n-localization`. Keduanya tidak punya tetangga
yang menunjuk kepadanya secara jujur (deskripsinya sudah jadi pemicu sendiri
yang kuat, jadi ketergantungan discovery mereka bukan inbound link).
Memaksakan tautan dari skill mana pun akan menghasilkan kalimat yang tidak
meyakinkan — itulah slop yang mau dihindari.

**Bukti (dijalankan sesudah seluruh edit):**

```
scan inbound ulang -> 2 skill inbound 0 (dari 11)
wb-audit.ps1       -> 0 FAIL, 0 WARN (deskripsi tidak berubah: 13.375 char)
wb-check.ps1 -Full -> TOTAL GREEN, 16/16 (verify 602/0, truthfulness 87/0,
                      outcome 77/0, release-v15 64/0) — 185 detik, run terakhir
                      setelah seluruh edit Batch 2
```

**Catatan:** `research` naik 12 → 25 baris; tidak ada skill yang melewati
batas 500 baris (`antislop` tetap 500, tanpa tambahan di batch ini).

**Rollback:** sama seperti Batch 1 — hapus kalimat tautan pada 9 berkas
pertama; untuk `research`, kembalikan ke 12 baris versi sebelumnya (teks
aslinya ada di riwayat sesi, bukan di disk — jadi bila rollback `research`
diperlukan, tulis ulang 12 barisnya dari kutipan di laporan sesi ini).

### Batch 3 — inventaris kedaluwarsa + isi ulang `laravel-engineering` (dikerjakan 2026-10-06)

**Bagian A — inventaris tanggal/angka pada 40 skill lama** (51 − 11 skill
breadth), 6 scan:

| Scan | Pola | Hasil |
| --- | --- | --- |
| Tahun | `\b20(1\|2)\d\b` | 2 hit, dua-duanya bukan klaim basi: contoh kutipan di `antislop-copywriting:60`, snapshot bertanggal `game-development:49` (2026-10 = segar) |
| Versi teknologi | PHP 8, Node 1x, React 1x, Tailwind, iOS/Android, dll. | 0 hit |
| Count workbench | `\d+ skill/folder/entri/suite/agent` | 0 hit — tidak ada badan skill yang menyebut angka count |
| Harga/angka pasar | `$…`, pricing, retainer, margin | semua hit konten normatif (aturan antislop/design), bukan fakta |
| Klaim tanpa tanggal | "according to", "study shows", "% of", dll. | 1 temuan: `systematic-debugging:275` — "95% of 'no root cause' cases…" tanpa sumber |
| Integritas berkas | `references/*.md`, `canvas-fonts/*`, `skills/<name>/` | semua resolve; 6 path kualifikasi lintas-skill diverifikasi terpisah setelah pola pertama (yang memotong prefix) terbukti false positive |

**Satu-satunya klaim faktual terverifikasi lokal — BENAR, tanpa cacat:**
`designing-canvas-art` menyebut "37 TTFs across 17 families, 6.2 MB".
Dicek langsung: 37 file ✓, kolom family MANIFEST = 17 ✓, 6,25 MB ✓.
Awalnya hitungan direktoriku bilang 22 — itu artefak heuristik prefix
(`CrimsonPro[wght]` vs `CrimsonPro-Italic` tidak digabung), bukan cacat
data; 22 − 5 duplikat = 17.

**Kesimpulan Bagian A:** tidak ada contoh/angka kedaluwarsa yang perlu
diganti di 40 skill lama. Batas kejujuran: scan regex tidak menangkap
nasihat usang yang tidak memuat versi/tahun; yang berisi fakta eksternal
hanya skill riset, dan satu-satunya snapshot bertanggal (`game-development`)
sudah 2026-10.

**Dicatat, TIDAK diubah (di luar scope batch ini):** angka "95%" di
`systematic-debugging:275` bersifat retoris dan tanpa sumber — bukan
kedaluwarsa. Bila ingin dirapikan, ganti jadi perkiraan tanpa angka; itu
perubahan konten, bukan perbaikan basi.

**Bagian B — isi ulang `laravel-engineering`: 46 → 95 baris**
(deskripsi frontmatter byte-identik, diverifikasi `-ceq`). Bagian baru:
`Routing and binding`, `Validation and authorization`,
`Eloquent and persistence`, `Testing conventions`, `Common failure modes`;
`Verification` kini menyerahkan cakupan test ke `testing`. Isi version-agnostic
(mengikuti "installed major version", tanpa angka versi yang bisa basi).

**Bukti (dijalankan sesudah seluruh edit):**

```
wb-audit.ps1       -> 0 FAIL, 0 WARN (skills=51, total-description-chars=13375)
wb-check.ps1 -Full -> TOTAL GREEN, 16/16 (verify 602/0, truthfulness 87/0,
                      outcome 77/0, release-v15 64/0) — 179,9 detik,
                      ranAt 2026-10-06T20:48:21+07:00
```

**Rollback:** `laravel-engineering` dikembalikan ke 46 baris (teks aslinya
ada di riwayat sesi ini — kutipan penuh tercatat sebelum edit), dan bagian
Batch 3 di proposal ini dikembalikan ke status "belum dikerjakan".

### Batch 4 — reference integrity: 1 perbaikan + guard permanen (dikerjakan 2026-10-06)

**Temuan:** scan seluruh permukaan routing (51 SKILL.md + 7 agent + 5 command +
AGENTS.md = 64 berkas; pola `Skill tool with X`, `load X`, `X skill`,
`skill X`, `skills/<name>/`) menemukan **1 referensi rusak**:
`implement-spec:29` memanggil `` Skill tool with `tdd` ``, padahal skill-nya
bernama `test-driven-development` — agent yang mengikuti instruksi itu akan
mencari skill yang tidak ada dan jatuh ke tebakan model. Diperbaiki: satu kata.

9 hit lain dari scan awal (scope lebar, semua berkas .md) terbukti di luar
scope / false positive: 7 di berkas auxili (`systematic-debugging`'s
CREATION-LOG.md dan test-*.md menyebut path historis `skills/debugging/` —
tidak pernah dibaca untuk routing), 1 di README (`skills/skills/`), dan 1
probe `triage` di `command/setup-matt-pocock-skills.md:26` ("Is the `triage`
skill installed?") — command itu memang menanyakan keberadaan skill opsional
dan menangani sendiri jawabannya (baris 300: "no such skill folder, so Section
B never runs here"). Probe bukan instruksi load.

**Guard permanen — `wb-audit.ps1` bagian baru `1c. reference integrity`:**
FAIL bila instruksi merujuk skill yang tidak ada; baris yang juga memuat
`installed|no such skill|does not exist` dihitung sebagai probe (INFO, bukan
FAIL). Hanya permukaan routing yang dipindai. Detail teknis: path finding
dinormalisasi ke bentuk panjang via `(Get-Item $root).FullName` karena
`$env:TEMP` di mesin ini 8.3 (`DELLLA~1`) sedangkan `Get-Item` mengembalikan
bentuk panjang — potongan `Substring` murni-basis-panjang salah offset dan
menghasilkan path `9795ab5f\skills\...` (teramati di run fixture pertama).

**Regression test — `verify-audit-checks.ps1` +2 fixture, +2 assertion:**
`skills/ref-broken` menginstruksikan load `ghost-skill` (harus FAIL);
`command/probe.md` menanyakan "Is the `ghost-skill` skill installed?" (tidak
boleh ter-flag). Catatan: backtick di fixture here-string digandakan (`` `` ``)
karena `"`…"` adalah string ganda tempat backtick = karakter escape.

**Bukti (dijalankan sesudah seluruh edit Batch 4):**

```
verify-audit-checks.ps1 -> FIXTURE RESULT: PASS, 6/6 assertion, exit=0
wb-audit.ps1            -> 0 FAIL, 0 WARN (skills=51, desc=13375);
                           INFO reference checked=28 probes=1 broken=0
wb-check.ps1 -Full      -> TOTAL GREEN, 16/16 PASS (exit=0),
                           ranAt 2026-10-06T23:18:59+07:00 — berubah dari
                           21:18:25, i.e. run selesai SETELAH seluruh edit
```

**Rollback:** (1) `implement-spec:29` kembali ke `` Skill tool with `tdd` ``;
(2) hapus blok `1c` di `wb-audit.ps1` (dari komentar `# 1c. Reference
integrity` sampai `Finding 'INFO' 'reference'`); (3) hapus 2 fixture + 2
assertion terkait di `verify-audit-checks.ps1`. Tidak ada perubahan skill
lain, deskripsi frontmatter, atau isi AGENTS.md di batch ini.

### Batch 5 — inventaris skill tipis + isi ulang `accessibility` (dikerjakan 2026-10-06)

**Bagian A — inventaris 7 skill terpendek** (diurutkan baris asli, semua
dibaca penuh, penilaian konten bukan sekadar jumlah baris):

| Skill | Baris | Penilaian |
| --- | --- | --- |
| `anti-slop` | 23 | stub redirect by design (arahkan ke `antislop`) — tidak diisi |
| `competition-delivery` | 24 | padat; tiap poin menunjuk `delivery-gate`/`writing-plans` alih-alih mengulang (anti-duplikasi eksplisit) — tidak diisi |
| `research` | 25 | sudah diisi ulang Batch 2 (12 → 25) — selesai |
| `implement-spec` | 40 | padat: task graph, frontier, pola subagent; referensi `test-driven-development`/`code-review` valid (fix Batch 4) — tidak diisi |
| `ui-quality` | 41 | padat: hierarchy, states, verification jujur ("report browser limitations"), cross-link `design-engine`/`delivery-gate` — tidak diisi |
| `accessibility` | 41 | **celah nyata — lihat Bagian B** |
| `retro` | 44 | padat: 7 kategori dengan syarat `use when`, cross-link `writing-for-agents` — tidak diisi |

**Kesimpulan Bagian A:** 6 dari 7 tipis adalah padat-by-design; menambah baris
di situ = slop. Temuan ini dicatat, bukan "diperbaiki".

**Bagian B — celah `accessibility`:** skill ini menjanjikan "target WCAG 2.2
AA sebagai baseline" tetapi tidak mengajarkan **enam kriteria baru WCAG 2.2
level A/AA** sama sekali. Diverifikasi ke sumber primer (W3C TR/WCAG22 +
WAI new-in-22, diakses 2026-10-06): 2.4.11 Focus Not Obscured (Min) AA,
2.5.7 Dragging Movements AA, 2.5.8 Target Size (Min) AA (24x24 CSS px),
3.2.6 Consistent Help A, 3.3.7 Redundant Entry A, 3.3.8 Accessible
Authentication (Min) AA; plus catatan bahwa 4.1.1 Parsing dihapus di 2.2.
(Satu blog sekunder A11yScope mengelompokkan level berbeda — kontradiksi
dicatat, W3C yang dipakai.) Bagian baru `## WCAG 2.2 additions` ditambahkan
41 → 62 baris; deskripsi frontmatter tidak disentuh.

**Bukti (dijalankan sesudah seluruh edit Batch 5):**

```
wb-audit.ps1       -> 0 FAIL, 0 WARN (skills=51, desc=13375 — frontmatter
                      tak tersentuh); INFO reference checked=28 probes=1 broken=0
wb-check.ps1 -Full -> TOTAL GREEN, 16/16 PASS (nonPASS=0, exit=0),
                      ranAt 2026-10-06T23:58:33+07:00 — berubah dari 23:18:59,
                      i.e. run selesai SETELAH edit accessibility
```

**Rollback:** hapus blok `## WCAG 2.2 additions` dari `accessibility/SKILL.md`
(mengembalikan 41 baris persis seperti sebelumnya — teks lama hanya satu baris
`Report the standard…` yang tetap di akhir), dan kembalikan bagian Batch 5
proposal ini ke status "belum dikerjakan".

## 5. Dampak guard & rollback

- Tiap instal: assertion count 39 → **50** (6 titik: `verify.ps1` `$expected`
  + nama + `50 skill folders exactly` + V3b; `verify-truthfulness.ps1` T16,
  `verify-outcome.ps1` ×2; label `wb-check.ps1`).
  **Selisih catatan vs kode (dilaporkan, bukan dipilih sendiri):** angka ini
  ditulis saat jumlahnya 50, tetapi `verify.ps1` hari ini meng-assert
  `51 skill folders exactly` dan seluruh suite hijau — satu skill ditambahkan
  setelah paragraf ini ditulis (`competition-delivery`).
- `capability-graph.json` +11 entri (→69); backup `.pre-regupdate.bak`.
- Rollback per batch: pinggirkan folder → revert count → graph → gate hijau
  (pola sama dengan `game-development`).

## 6. Keputusan manusia yang diminta

**TERJAWAB 2026-10-06: "Semua 11 sekaligus"** (checkpoint pertanyaan sesi
ini). Fase B (penguatan 39 skill lama): **Batch 1, 2, dan 3 selesai
2026-10-06** (lihat bagian 4; gate 16/16 hijau untuk ketiganya). Batch 3
menemukan nol contoh kedaluwarsa di 40 skill lama dan mengisi ulang
`laravel-engineering` (46 → 95 baris).
