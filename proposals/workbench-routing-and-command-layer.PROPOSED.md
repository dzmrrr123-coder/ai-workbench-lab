# PROPOSAL — Penguatan Routing Skill + Lapisan Command Global Workbench

Status: **ACCEPTED** — diratifikasi manusia 2026-10-06 via checkpoint pilihan
(verbatim: "Terima — ACCEPTED (Recommended)"). Bagian 2a–2d dianggap keputusan
settle; tidak ada perubahan perilaku yang menyertainya. Item 4a juga
diputuskan pada checkpoint yang sama: **"Kompres bertahap (Recommended)"** —
peta aturan → skill, `verify.ps1` sebagai pengawas tiap batch, kerja batch
terpisah (rencananya di `agents-md-compression.PROPOSED.md`). 4b ikut
diratifikasi sebagai rekomendasi: alias `security-skill` dibiarkan.
(Sebelumnya: PROPOSED — implementasi diterapkan sebagai AI RECOMMENDED,
reversibel; menunggu ratifikasi manusia.)

Disusun: 2026-10-06, sesi orchestrator.

Permintaan manusia (conversation, verbatim):
> "lanjut pengembangan global workbench yg lebih intens, aku pengen kau search
> tren, berita ai, dan dari perusahaan perusahaan gede, founder founder gede,
> pelajari dan kembangkan global workbench"

---

## 1. Riset yang mendasari (bukan ingatan model)

Sumber dibaca via `websearch`, bukan dari memori:

| Temuan | Sumber | Implikasi ke workbench |
| --- | --- | --- |
| L1 description adalah **titik hambat discoverability**; tulis seperti abstrak pencarian; tambah negative constraint "do NOT use for X" untuk memperjelas batas | Red Hat, *Building skills for AI agents* (2026-07-28) | 50 deskripsi skill sebelumnya **tidak satu pun** punya negative constraint |
| Irrelevant skill bukan diam — ia **aktif menyesatkan** agent; optimalnya 1–3 skill per tugas | idem | cluster UI/design punya 14 skill saling berdekatan |
| Skill >500 baris mutu KOLEKSINYA turun; L3 tak tergerbang jadi token sink | idem | `antislop` 499 baris — tepat di batas, tidak lewat |
| Skill memakai **progressive disclosure** 3 tahap (metadata ~100 token → body <5K → resource on demand) | Agent Skills spec via Red Hat & Chris Reddington | deskripsi harus tetap ramping |
| Script untuk kerja mekanis, LLM untuk penilaian subjektif — memangkas 26% biaya | Red Hat ACE | audit workbench sebelumnya ditebak, tidak dijalankan |
| `AGENTS.md` ≤150 baris; setiap baris dikirim tiap prompt; "hapus bila tidak mencegah kesalahan" | Red Hat, *Standardize project context* (2026-07-27) | **849 baris** — lihat bagian 4 |
| Skills = "kata kerja" yang bisa dipanggil; `AGENTS.md` = "kata sifat" konteks; MCP = data hidup. Tiga lapis, bukan tiga saingan | buildbetter.ai (2026-06-15) | command layer belum ada sama sekali |
| Command/prompt-file = *entry point* berulang | Chris Reddington (2026-04-08), Red Hat | 0 command di workbench |

Berita/lanskap model (konteks, tidak mengubah perilaku workbench): Anthropic
*2026 Agentic Coding Trends Report* menekankan koordinasi multi-agent, agent
yang tahu **kapan harus minta tolong**, dan quality-control berbasis agent.
Google merilis *Gemini Enterprise Agent Platform* (Agent Identity, Agent
Registry, anomaly detection) — sinyal bahwa tata kelola agent makin menjadi
barang dagangan utama. FTC dan California AG membuka penyelidikan atas sistem
agentic AI (Oktober 2026) — penguatan gerbang bukan kemewahan.

---

## 2. Yang sudah diterapkan (AI RECOMMENDED, reversibel)

### 2a. Penguatan 20 deskripsi L1 — negative constraint

Sebelumnya: **0 dari 50** skill punya negative constraint, dan 5 skill bahkan
tidak punya pola "Use when". Sesudahnya: setiap pasang skill yang berdekatan
punya batas di kedua sisi.

Yang disentuh (hanya `description`, badan skill tidak diubah):
`ui-quality`, `designing-frontend-interfaces`, `design-engine`,
`applying-themes`, `accessibility`, `designing-user-experience`, `mobile`,
`antislop`, `anti-slop`, `to-spec`, `to-tickets`, `implement-spec`,
`writing-plans`, `test-driven-development`, `retro`, `antislop-human`,
`antislop-layoutmobile`, `antislop-ui`, `context-validation`,
`project-discovery`.

### 2b. Empat slash command (lapisan yang sebelumnya kosong)

`~/.config/opencode/command/` dibuat dengan: `wb-audit`, `checkpoint`,
`delivery-gate`, `pattern-promote`. Masing-masing mengunci satu aturan yang
sudah ada di `AGENTS.md` menjadi entry point yang bisa dipanggil.

Saat menulisnya saya hanya memeriksa frontmatter dan keberadaan `$ARGUMENTS`
dengan kriteria buatan sendiri. Setelah itu saya muat skill `customize-opencode`
dan memvalidasi ulang keempatnya terhadap spesifikasi resmi: nama = nama file
(tanpa key `name`), key frontmatter hanya `description`/`agent`/`model`/
`variant`/`subtask`, body = template yang wajib terisi. **Keempatnya lolos,
tanpa key asing**, dan `agent: orchestrator` menunjuk agent `mode: primary`.
Sebelum dokumen ini, perintah `agent: build` yang dipakai sebagai contoh
adalah agent bawaan — `orchestrator` milik sendiri juga primary, jadi setara.

### 2c. Script audit deterministik

`~/.config/opencode/scripts/wb-audit.ps1` — read-only, exit 1 bila ada FAIL.
Memeriksa frontmatter, kutipan YAML-safe, pola "use when", **pasangan deskripsi
yang tumpang tindih tanpa batas**, ukuran `AGENTS.md`, parse + drift registry,
freshness registry, frontmatter command, dan **mojibake encoding** (bagian 3b).

Parameter `-Root` ditambahkan supaya script bisa menguji dirinya terhadap
folder fixture — itulah yang memungkinkan check encoding dibuktikan benar-benar
menembak, bukan sekadar ditulis.

Dua check ditambahkan setelah membaca spesifikasi resmi opencode
(`customize-opencode`, schema `opencode.ai/config.json`), bukan menebak:

1. **Format `name` skill** — wajib lowercase hyphen-separated, maks 64 karakter.
   Check lama hanya membandingkan `name` == nama folder; keduanya bisa sama
   dan tetap melanggar spesifikasi, sehingga loader melewatkan skill itu diam-diam.
2. **Key frontmatter command** — hanya `description`, `agent`, `model`,
   `variant`, `subtask`. Key asing membuat opencode gagal start, jadi ini FAIL,
   bukan WARN.

Keduanya diuji terhadap fixture (`bad_Name`, dan command bermeta `mode:`):
keduanya menghasilkan FAIL dan exit 1. Pada workbench asli keduanya bersih —
`0 FAIL`. Check lama yang sudah ada tidak saya ganti: `name` == folder,
frontmatter, kutipan YAML, `use when`, panjang >500 baris, pasangan tumpang
tindih, ukuran `AGENTS.md`, registry, dan `agents/` (yang terakhir sebenarnya
dicakup `verify.ps1` lewat baseline nama/mode/deskripsi — saya ukur dulu
sebelum menambah, dan tidak jadi menulis check duplikat).

Kalibrasi dijalankan sungguhan, bukan asumsi: threshold pertama (0.55) hanya
menangkap 1 dari 11 pasangan yang saya nilai confusable secara manual —
**terlalu buta**. Diukur ulang atas 1.225 pasangan: threshold 0.30 menangkap
12 pasangan, semuanya nyata; 0.55 hanya 1. Ambang akhir: `shared ≥ 5 AND ratio ≥ 0.30`,
ditambah syarat **salah satu sisi belum punya batas** (karena sahabat dekat
memang berbagi kosakata).

Hasil akhir audit: **0 FAIL, 2 WARN** (keduanya nyata, lihat bagian 4).

### 2d. Registry diperbarui

`capability-graph.json` v1.2.0 → `1.3.0-command-layer`: +4 entri `command`,
+1 entri tool `wb-audit.ps1` (dengan batas yang diketahui tertulis di entri
itu), JSON tervalidasi, 74 entri.

---

## 3. Kesalahan yang saya buat dan sudah dibatalkan

**Saya sempat mengira nama registry `security-skill` adalah defect** karena
folder di disk bernama `security`, lalu saya ubah jadi `security`.

Itu salah. `verify-truthfulness.ps1:164` memuat alias terdokumentasi
`@{ "security" = "security-skill" }` dan `v4/verify-v4.ps1:102-103` menyanggah
alias yang sama. Perubahan saya membuat suite itu gagal:

> `TOTAL: 87 PASSED: 86 FAILED: 1` — `T10 unregistered: security`

**Pemulihan:** rename dibatalkan (undo terkecil), `_note` registry dikoreksi,
dan `wb-audit.ps1` diberi alias yang sama agar audit workbench tidak
mendustakan suite project. Setelah itu `truthfulness` kembali **87/87**.

Pelajaran yang layak dicatat: klaim "registry menyebut nama yang tak punya
folder" adalah `OBSERVED` betul, tetapi **kesimpulannya defect salah** karena
saya tidak mencari dulu apakah nama itu disengaja. Menemukan selisih bukan
berarti selisih itu bug.

### 3b. Dua kesalahan teknis lain saat sesi ini

**(i) Cacat encoding di `design-engine`.** Deskripnya berisi em dash
ter-encode ganda (`00E2 20AC 201D`, tampil `â€”`), sementara 49 skill lain
memakai `2014` yang benar. **Saya tidak bisa memastikan** apakah cacat itu
mendahului sesi ini atau diperkenalkan oleh edit saya — kedua catatan
pra-perubahan (system prompt dan salinan pilot) sama-sama menampilkan em dash
yang benar, jadi keduanya tidak menyalahkan sesi ini. Yang pasti: sekarang
berkasnya `2014`, cocok dengan kedua catatan itu.

Saat memperbaikinya saya sempat menulis entitas HTML `&#8212;` alih-alih
karakter em dash — salah, dan langsung saya ganti.

**(ii) Detektor mojibake merusak script-nya sendiri.** Saya menambahkan check
baru ke `wb-audit.ps1` dengan menaruh karakter non-ASCII di dalam regex.
PowerShell 5.1 membaca file .ps1 dengan encoding host, sehingga karakter itu
ter-corrupt dan **seluruh script gagal parse** (`EXIT=1`, 5 error parser).

Pemulihan: ekspresi ditulis ulang memakai `[char]0xE2` / `[char]0x20AC` /
`[char]0x201D` sehingga file kembali **murni ASCII** (0 byte non-ASCII),
check diuji terhadap fixture sintetis — terbukti menangkap sample rusak
(`True`) dan **tidak** menyalahkan em dash yang benar (`False`), lalu script
dijalankan terhadap folder fixture lewat parameter `-Root` yang baru:
`FAIL encoding` muncul dan exit 1. Pada workbench asli: `0 FAIL`.

Pelajaran: file eksekusi workbench harus ASCII; non-ASCII hanya boleh ada di
data (JSON) yang dibaca dengan encoding eksplisit.



---

## 4. Yang TIDAK saya ubah — perlu keputusan manusia

### 4a. `AGENTS.md` 849 baris vs pedoman ≤150 baris — **DIPUTUSKAN 2026-10-06**

> Checkpoint (verbatim): **"Kompres bertahap (Recommended)"** — aturan tetap
> satu baris pendek + pointer ke skill yang memuat penjelasannya; `verify.ps1`
> pengawas tiap batch; batch terpisah. Rencana + peta blok:
> `agents-md-compression.PROPOSED.md`. Bagian di bawah ini adalah catatan
> asli yang mendasari keputusan itu.

**Ukuran teramati:** 849 baris / 46.123 karakter. `wb-check` menghitung
73.506 byte selalu termuat tiap giliran (floor + orchestrator), ±18.376 token
(kurang tokenisasi, **NOT MEASURED** — hanya proxy byte).

Pedoman publik: ≤150 baris, dan setiap baris dikirim dengan setiap prompt.

**Mengapa tidak saya kerjakan sendiri:** file ini adalah dokumen aturan yang
menampung Human Context Gate, klaim-disiplin, keamanan, dan delivery gate.
Merombaknya berisiko menghapus satu aturan yang tak terekam di mana pun, dan
AGENTS.md melarang menulis ulang dokumen manusia tanpa bertanya.

**Opsi:**
1. **(Direkomendasikan)** Pindahkan *penjelasan* ke skill yang sudah ada,
   pertahankan tiap aturan sebagai baris pendek + pointer. Ukuran turun, makna
   tidak berubah. Butuh peta aturan → skill dan tinjauan manusia per blok.
2. Biarkan seperti sekarang. Risiko: setiap giliran membayar ±18K token untuk
   aturan yang sebagian besar tidak relevan dengan tugas saat itu.
3. Pindahkan sebagian ke `instructions` terpisah yang dimuat kondisional.

Rekomendasi: **opsi 1**, dikerjakan sebagai batch tersendiri dengan guard
`verify.ps1` (599 check) sebagai pengawas, bukan campur dengan perubahan ini.

### 4b. Normalisasi alias `security-skill` — `PROPOSED`, bukan wajib

Ketidakcocokan nama itu nyata dan sekarang ditambal oleh alias di **dua** suite
plus kemungkinan `verification-map.json`. Menormalkannya = menyentuh minimal
3 titik guard sekaligus.

Rekomendasi: **biarkan dulu.** Biayanya kecil (satu alias), manfaat
normalisasinya kecil pula, sedangkan biaya salah ubah guard lebih besar.
Naikkan prioritasnya hanya bila ada suite ketiga yang ikut menyalin alias.

### 4c. Anggaran deskripsi bertambah — dicatat, bukan cacat

Total karakter deskripsi 50 skill = **12.775** (rata-rata 256/skill, hasil
`wb-audit`). Angka sebelum seluruh sesi ini **tidak saya catat**, jadi delta
pastinya `UNKNOWN`. Yang teramati: setelah 15 edit pertama = 12.052; setelah
sisa edit = 12.777; setelah perbaikan encoding `design-engine` (`â€”` 3
karakter → `—` 1 karakter) = 12.775.

Ini biaya nyata untuk progressive disclosure. Imbalannya: 11 pasangan
confusable turun menjadi 0. Bila kelak angka ini jadi masalah, pemangkasan
deskripsi adalah pekerjaan terukur — bukan pengurangan negative constraint.

### 4d. Tiga entri registry tanpa `lastObserved` — **SUDAH TERSELESAIKAN**

> Status diperbarui 2026-10-06 (sesi lanjutan): ketiga entri — `ux-mcp`,
> `database`, `external-integration` — kini punya `lastObserved: 2026-10-06`
> beserta `_note` yang menyebut apa yang diamati (mis. `ux-mcp`: server masih
> `enabled:false`; `database`: mysql CLI Laragon ada, tidak ada psql/sqlite3).
> Scan ulang atas seluruh 78 entri: **tidak ada satu pun yang kosong
> `lastObserved`**. Item ini ditutup; sisa catatan asli di bawah untuk riwayat.

Registry menyebut dirinya cache bukan oracle, dan `truthfulness` T10 melabeli
ketiadaan tanggal sebagai `UNVERIFIED` (peringatan, bukan gagal). Isi tanggal
saat benar-benar diprobe.

---

## 5. Verifikasi (bukti segar, dijalankan saat sesi ini)

```
wb-check.ps1 -Full   ->  TOTAL GREEN, 16/16 suite
  verify           599 passed, 0 failed
  truthfulness      87 passed, 0 failed
  outcome           77 passed, 0 failed
  reality           32 | design-v3 50 | decision-ui 19
  design-direction  18 | design-commitment 26 | track-belajar 21
  skills-spec       12 | evidence-ledger 16 | problem-brief 20
  solution-mvp      21 | anti-fabrication 3 | lifecycle-drills 14
  release-v15       64
wb-audit.ps1        ->  0 FAIL, 2 WARN (kedua WARN = bagian 4a dan 4d)
wb-audit fixture    ->  FAIL encoding terhadap sample mojibake, exit 1
                      (root asli tetap 0 FAIL / exit 0)
rollback dry-run    ->  20 WOULD, 0 diubah, timestamp 50 berkas identik
rollback + apply    ->  20 RESTORED; hasil == catatan pra-perubahan 20/20;
                      apply ke-2 changed=0 (idempoten)
AGENTS.md SHA256    ->  tidak berubah (mtime 2026-10-04, sesi ini tak menyentuhnya)
```

**Catatan jujur tentang kesegaran bukti:** run 16/16 pertama terjadi
*sebelum* perbaikan encoding `design-engine`. Karena berkas skill berubah,
bukti itu basi untuk suite yang membaca skill — jadi gerbang **dijalankan ulang
penuh setelah perbaikan**, dan angka 16/16 di atas berasal dari run kedua itu.
Run kedua juga memuat semua suite yang sama: `verify 599`, `truthfulness 87`,
`outcome 77`, `reality 32`, `design-v3 50`, `decision-ui 19`,
`design-direction 18`, `design-commitment 26`, `track-belajar 21`,
`skills-spec 12`, `evidence-ledger 16`, `problem-brief 20`, `solution-mvp 21`,
`anti-fabrication 3`, `lifecycle-drills 14`, `release-v15 64`.

Sela waktu: `truthfulness` sempat merah **karena** perubahan saya (bagian 3),
lalu hijau setelah undo. Itu run terpisah dari dua run 16/16 di atas.

---

## 6. Rollback — sudah dibuktikan, bukan sekadar ditulis

Rollback menyangkut **deskripsi 20 skill saja**. Berkas lain punya jalur
sendiri: hapus `command/` (4 file) dan `scripts/wb-audit.ps1`;
`capability-graph.json` direvert ke `capability-graph.json.pre-regupdate.bak`.

Untuk 20 deskripsi, nilai semula sebelumnya hanya ada di riwayat percakapan —
bukan memori proyek, jadi saya buatkan artefaknya:

- `~/.config/opencode/scripts/rollback-routing-v1.json` — 20 entri
  (`10 strip` + `10 replace`), tiap entri memuat `original` persis.
- `~/.config/opencode/scripts/rollback-routing-v1.ps1` — pemulih; default
  **dry-run**, menulis hanya dengan `-Apply`, dan `-Root` menerima salinan
  supaya bisa di-rehearse.

**Bagaimana tiap `original` diverifikasi.** Ada dua catatan independen atas
state sesi ini *sebelum* edit: daftar skill di system prompt sesi, dan salinan
`SKILL.md` yang tersebar di lab. Keduanya dibandingkan silang:

| Mode | Uji | Hasil |
| --- | --- | --- |
| `strip` (10) | `current − suffix == catatan system prompt` | 10/10 cocok |
| `replace` (10) | `oldString Edit == catatan system prompt`, **dan** `current ≠ original` (edit terbukti terjadi) | 10/10 cocok |
| salinan independen di disk | `original` vs semua `SKILL.md` untuk skill itu di lab | 10/20 cocok; 9/20 tak punya salinan; 1 (`mobile`) selisihnya terjelaskan — lihat bawah |

Silang-verifikasi penuh: **OK=20, FAIL=0.**

**Bukti eksekusi** (dijalankan sungguhan, bukan diperkirakan):

```
dry-run ke workbench asli -> 20 WOULD, 0 diubah
                              (timestamp 50 SKILL.md sebelum == sesudah)
-copy 20 skill ke folder sementara, -Apply
                              -> 20 RESTORED, exit 0
-cek hasil vs catatan pra-perubahan -> OK=20, FAIL=0
-Apply kedua (idempoten)     -> changed=0, skipped=20
```

**Catatan jujur soal `mobile`:** salinan independen di lab semuanya berbunyi
`responsive layouts`, sedangkan berkas hidup berbunyi `mobile-first or
responsive layouts`. Frasa `mobile-first or` itu **sudah ada sebelum sesi ini**
— terbukti dari system prompt sesi yang menampilkan frasa itu dan tidak
menampilkan klausa `NOT` yang saya tambahkan. Jadi salinan lab lebih tua dari
edit lokal yang mendahului sesi ini; rekonstruksi saya yang benar.

**Rollback mempertahankan perbaikan encoding `design-engine`** (bagian 3b).
Mode-nya `strip`, jadi hanya klausa `NOT` di belakang yang dibuang; awalan —
tempat em dash berada — tidak disentuh. Terbukti pada run di atas: hasil
restore `design-engine` cocok dengan catatan pra-perubahan, dan catatan itu
memuat em dash yang benar.

**Kenapa skrip rollback ini tidak saya daftarkan ke `capability-graph.json`
(`AI RECOMMENDED`):** graph dipakai sebagai daftar yang wajar diraih agent, dan
skrip ini menulis berkas konfigurasi. Mencatatnya berarti mengundang agent
menjalankan alat destruktif. Ia tetap terdokumentasi di sini dan di
`-WhatIf`-nya; masukkan ke graph hanya bila kelak memang diharapkan agent
menjalankannya.
