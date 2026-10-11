# PROPOSAL — skill `designing-canvas-art` (global workbench)

Status: **ACCEPTED → INSTALLED 2026-10-06.** Proposal asli PROPOSED (sesi
orchestrator); manusia menjawab **"Buat skill designing-canvas-art"** pada
checkpoint di sesi yang sama, setelah isi janji dokumentasi dan biaya guard
tertulis di file ini.

**Bukti pemasangan (2026-10-06):**
- `skills/designing-canvas-art/SKILL.md` dibuat — 51 folder di disk;
  frontmatter `name` = nama folder, description **600 char** (batas 1024),
  116 baris (batas rekomendasi 500), tanpa `DRAFT-OK`
- Bundle **dipindah** dari `assets/canvas-fonts/` ke
  `skills/designing-canvas-art/canvas-fonts/` — 37 TTF, 6,2 MB, plus
  `MANIFEST.md` (path dan catatan di dalamnya ikut diperbarui); folder
  `assets/` dihapus karena kosong
- Guard count 50 → 51 di **8 titik**: `verify.ps1` (array `$expected` +
  dua `Check` + komentar kebijakan), `verify-truthfulness.ps1:260`,
  `verify-outcome.ps1:92` dan `:210`, label `wb-check.ps1:276`
- `capability-graph.json`: entri ke-75 — parse JSON valid, **6 literal
  `\u0027` dipertahankan** (disisipkan sebagai teks, bukan round-trip),
  `skill entries` 50 → 51, semua entri skill punya `lastObserved`
- `wb-audit.ps1` → **0 FAIL, 2 WARN** (keduanya persis baseline),
  `skills=51`, `total-description-chars=13375`
- `wb-check.ps1 -Full` → **TOTAL GREEN, 16/16 suite**, exit 0
  (verify **602/0** · truthfulness 87/0 · outcome 77/0)
- `AGENTS.md` global TIDAK disentuh (849 baris, SHA `2130FCD2CC5687BA`)
- Rollback: hapus folder skill → revert 8 titik guard + hapus entri graph
  → `wb-check -Full` kembali hijau

**Pelajaran dari run pertama (ditulis agar tidak terulang):**
1. `wb-audit.ps1` ternyata **mewajibkan tiap skill terdaftar** di
   `capability-graph.json` — pencarian awal hanya menelusuri `.ps1` di lab,
   padahal check-nya ada di `scripts/wb-audit.ps1`. Run pertama: 1 FAIL.
2. Check `T11b` (truthfulness) me-resolve path `.md` dalam backtick relatif
   ke tiga root; referensi `references/typography.md` yang saya tulis tidak
   ada di ketiganya. Run pertama: truthfulness 86/87 → RED. Diperbaiki
   menjadi path penuh `designing-frontend-interfaces/references/typography.md`
   (bukan test-nya yang diubah).

Disusun: 2026-10-06, sesi orchestrator. Jalur preseden:
`game-development.PROPOSED.md` (proposal → manusia baca → approval →
pasang → naikkan guard → `wb-check -Full` hijau).

## Celah yang ditemukan (OBSERVED, sebelum sesi ini)

Tiga rujukan menunjuk skill yang tidak ada:

1. `skills/designing-frontend-interfaces/references/typography.md:34`
   menjanjikan: *"The `designing-canvas-art` skill bundles ~40 open-licensed
   TTFs under `canvas-fonts/`"* — beserta daftar 17 keluarga font bernama.
2. `skills/applying-themes/SKILL.md:124-125` memuat **path kode hidup** yang
   akan gagal saat dijalankan:

   ```python
   pdfmetrics.registerFont(TTFont("Display", "../designing-canvas-art/canvas-fonts/YoungSerif-Regular.ttf"))
   pdfmetrics.registerFont(TTFont("Text",    "../designing-canvas-art/canvas-fonts/WorkSans-Regular.ttf"))
   ```

3. Folder `canvas-fonts/` tidak ada; jumlah berkas `.ttf` di workbench maupun
   lab sebelum sesi ini = 0.

## Yang sudah dikerjakan (aman, tidak kena guard)

- **Bundle dipasang di `~/.config/opencode/assets/canvas-fonts/`**
  — lokasi top-level, bukan di bawah `skills/`, sehingga guard jumlah skill
  tidak tersentuh.
- **37 berkas TTF, 17 keluarga, 6,2 MB**, seluruhnya keluarga yang memang
  disebut nama di `typography.md`. Setiap berkas diverifikasi magic bytes
  (`00010000` / `4F54544F` / `74727565`) dan ukuran > 10 KB.
- Sumber: repo `google/fonts`, jalur `ofl/`, lisensi SIL OFL 1.1.
- **`assets/canvas-fonts/MANIFEST.md`** dibuat otomatis dari daftar berkas
  nyata (bukan ditulis tangan): tabel per keluarga/berkas/ukuran/jalur hulu,
  cara pakai web (woff2 + subset) dan PDF (ReportLab), catatan font variable,
  serta satu peringatan teknis (lihat "Insidental" di bawah).
- Kedua rujukan di atas diperbarui ke lokasi baru. Setelah penyegaran penuh:
  **rujukan sisa ke `designing-canvas-art` = 0**.
- `AGENTS.md` global tidak disentuh (849 baris, SHA sama).

## Mengapa skill-nya sempat ditahan (HUMAN REQUIRED — dijawab 2026-10-06)

Folder ke-51 di bawah `skills/` membuat gerbang merah. Inventaris titik guard
yang menyebut jumlah 50 (**diamati langsung sesi ini**):

| # | Berkas:baris | Asersi |
| --- | --- | --- |
| 1 | `verify.ps1:148` | `50 skill folders exactly (idempotent)` (`$skillDirs.Count -eq 50`) |
| 2 | `verify.ps1:533` | `V3b: no new skill folder added` (`$skillDirs.Count -eq 50`) |
| 3 | `truthfulness-hardening/verify-truthfulness.ps1:260` | `T16 no new standalone subsystem skill (skill count 50)` |
| 4 | `outcome-engineering/verify-outcome.ps1:92` | `still exactly 50 skills` |
| 5 | `outcome-engineering/verify-outcome.ps1:210` | `$agentFiles.Count -eq 7 -and $skillDirs.Count -eq 50` (juga mengunci jumlah agent = 7) |
| 6 | `wb-check.ps1:276` | label `skills/ (50, on demand)` |

Plus komentar kebijakan di `verify.ps1:256`: *"any folder beyond 50 still
fails and forces another explicit decision."*

`wb-check.ps1:42-43` memanggil kedua suite (truthfulness dan outcome), jadi
angka 50 diperiksa di tiga berkas berbeda.

Mengubah asersi test agar lolos dilarang tanpa persetujuan manusia — itulah
persis fungsi guard ini. Sesi ini menahan semua titik sampai manusia
menjawab; setelah jawaban **"Buat skill designing-canvas-art"**, **8 titik**
diubah: 6 asersi/label pada tabel di atas, plus array `$expected` di
`verify.ps1:126` yang juga wajib memuat nama folder (tanpa itu check
`no unexpected skill folders` gagal), plus komentar kebijakan
`verify.ps1:256`. Array `$expected` ditemukan saat eksekusi — tidak
terdeteksi dari pencarian "jumlah skill" saja, jadi hitungan awal "6 titik"
kurang lengkap.

## Keputusan yang diminta (DIJAWAB: "Buat skill designing-canvas-art")

**Apakah membuat skill ke-51 `designing-canvas-art` dan menaikkan guard
50 → 51 di enam titik di atas?**

Jawaban manusia 2026-10-06: **ya** — checkpoint memilih "Buat skill
designing-canvas-art". Opsi yang diambil adalah cabang "Jika **ya**" di
bawah; cabang "Jika **tidak**" menjadi tidak berlaku (bukan REJECTED).

- Jika **ya**: buat `skills/designing-canvas-art/SKILL.md` (nama folder =
  nama `name:` di frontmatter, description ≥ 120 karakter), pertimbangkan
  memindahkan isi `assets/canvas-fonts/` ke `skills/designing-canvas-art/canvas-fonts/`
  agar path relatif historis di `applying-themes` kembali berlaku (lalu
  perbarui keduanya ke bentuk final), perbarui enam titik guard, jalankan
  `wb-check.ps1 -Full` sampai 16/16 hijau.
- Jika **tidak**: status proposal menjadi **REJECTED**, dan bundle tetap di
  `assets/canvas-fonts/` — keadaan yang sudah berfungsi hari ini.

## Rekomendasi (AI RECOMMENDED) — SUPERSEDED

Rekomendasi di bawah ini **digantikan** oleh jawaban manusia "Buat skill
designing-canvas-art". Tetap dicatat agar tidak diusulkan diam-diam lagi.

**Pertahankan bundle di `assets/canvas-fonts/` (keadaan sekarang).**
Alasan: sudah memenuhi isi janji dokumentasi tanpa menyentuh guard, rujukan
sudah 0 sisa, dan lokasi top-level cocok karena bundle dipakai dua skill
sekaligus (`typography.md` dan `applying-themes`), bukan milik satu skill.
Keputusan pembuatan skill ke-51 tetap terbuka dan **milik manusia**.

Confidence: MEDIUM. Reversibel: ya (hapus folder + revert 8 titik guard).

## Insidental yang ditemukan (dicatat, bukan diperbaiki)

- **`reportlab` dan `fonttools` tidak terpasang** di Python workbench
  (`C:\laragon\bin\python\python-3.13\python.exe`, Python 3.13). Karena itu
  snippet ReportLab di `applying-themes` **tidak pernah dieksekusi** —
  statusnya `UNVERIFIED`. Konversi woff2 yang didokumentasikan di MANIFEST
  juga `UNVERIFIED` (butuh `fonttools` + `brotli`).
- **Google Fonts sudah variable-only** untuk beberapa keluarga. Work Sans,
  Crimson Pro, Geist Mono, JetBrains Mono, Lora, National Park, Outfit, Big
  Shoulders, Bricolage Grotesque dan Tektur hanya punya berkas `[wght]` /
  multi-aksis — tidak ada `WorkSans-Regular.ttf` sama sekali, bahkan di hulu.
  Itu sebabnya contoh `applying-themes` dipindah ke wajah statis
  `IBMPlexSerif-Regular.ttf` (teks) + `YoungSerif-Regular.ttf` (display),
  dengan komentar alasan di dalam kode.
- Struktur `WorkSans[wght].ttf` diperiksa dengan Python murni: 21 tabel,
  seluruh tabel inti (`glyf`, `loca`, `cmap`, `hmtx`, `head`, `hhea`, `maxp`,
  `post`, `name`) ada. Pemeriksaan ini **bukti struktural, bukan bukti
  runtime** — apakah ReportLab memakannya tidak diuji.
- **Insidental teknis untuk pengelola bundle:** nama berkas mengandung `[` `]`,
  dan `Invoke-WebRequest -OutFile` PowerShell memperlakukannya sebagai
  wildcard sehingga gagal dengan *"Unable to find the specified file"*.
  Bukan masalah jaringan (bukti: URL yang sama berhasil ke nama berkas pola).
  Solusi: unduh ke nama pola lalu `Move-Item -LiteralPath`.

## Rollback

Untuk membatalkan pemasangan ini:

1. Hapus `~/.config/opencode/skills/designing-canvas-art/` (berisi `SKILL.md`
   dan `canvas-fonts/` dengan 37 TTF + `MANIFEST.md`).
2. Revert **8 titik guard** kembali 51 → 50: array `$expected`, dua `Check`,
   dan komentar di `verify.ps1`; `verify-truthfulness.ps1:260`;
   `verify-outcome.ps1:92` dan `:210`; label `wb-check.ps1:276`.
3. Hapus entri `designing-canvas-art` dari `capability-graph.json`
   (kembalikan `capabilities` 75 → 74). Sisipkan sebagai **teks**, jangan
   parse-dan-tulis-ulang, agar 6 literal `\u0027` tidak ikut berubah.
4. Kembalikan rujukan di `typography.md:34` dan `applying-themes/SKILL.md`
   — atau arahkan ke `assets/canvas-fonts/` bila bundle dipindah kembali ke
   top level.
5. Jalankan `wb-check.ps1 -Full` sampai 16/16 hijau.

`AGENTS.md` global tidak pernah disentuh (849 baris, SHA sama), jadi floor
guard tidak ikut berubah.
