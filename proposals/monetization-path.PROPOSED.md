# PROPOSAL — Jalur monetisasi pertama (target pembeli + penawaran)

Status: **PAUSED — keputusan manusia 2026-10-06**: fokus ke pengembangan
workbench dulu.

Persetujuan manusia atas bagian 4 (verbatim): > "hmm cocok laa, lanjut"

Pemutusan pause (verbatim): > "kyk nya aku mau fokus ngembangin workbench
dlu lah"

Semua isi di bawah tetap berlaku saat track ini dibuka lagi: target pembeli,
harga, kit (`audit-service/AUDIT-KIT.md`), dan asumsi A-001/A-002/A-004 tidak
dibatalkan — hanya ditunda. Tidak ada yang dikerjakan pada track ini sampai
manusia membukanya kembali.

## 1. Keputusan manusia (dari percakapan, verbatim)

> "target pembeli paling karna aku siswa smk jurusan rpl mungkin kawan kawan
> ku atau adik kelas bisa menjadi target pembeli, umkm itu lumayan susah ya
> karna lagi layu di indonesia jadi kebanyakan buat modal aja harus mutar otak
> lagi tapi kalau kau punya saran bagus ya boleh lahh, kalau realistis ya
> mungkin aku nargetin para vibe coder dan orang asing atau orang luar indonesia"

- **Kawan sejurusan & adik kelas SMK RPL** → target utama.
- **Vibe coder & pembeli luar Indonesia** → target realistis kedua.
- **UMKM** → diturunkan prioritas oleh manusia (alasan: klien lagi layu,
  modal ketat).

Status: **ACCEPTED** (diberi langsung oleh manusia di percakapan).

**Posisi AI atas UMKM: SETUJU DIHAPUS.** Bukan cuma alasan makro —
kebutuhan UMKM (website/landing page/etalase) didominasi harga mikro
(Rp99.000 di Sribu, Rp100.000 di Fastwork) dan di situ yang menang adalah
volume, bukan kekuatanmu. Kekuatanmu adalah *memverifikasi kode*; UMKM tidak
punya kode untuk diverifikasi. → **DROPPED**.

## 2. FACT — harga pasar yang teramati (websearch, dicek 2026-10-06)

### Luar negeri (vibe coder / audit kode AI)

| Penawar | Bentuk | Harga terbit |
| --- | --- | --- |
| Valletta Software | audit tetap, <5k LOC, 3 hari kerja | dari **$199** → $799 → $1.499 |
| VibeCodeBlue | review $249 · security $399 · fix $299 · darurat 24h $499 | |
| Ian Lackey | review dari **$225** (call $75) | |
| Vibecoding.app (via AxonBuild) | cek cepat $500 · audit+laporan $1.500 · audit+fix $3–5k · paket penuh $5–8k | |
| AxonBuild (kompilasi) | rentang terbit **$299–$40.000**, mayoritas paket $1.500–$8.000 | |
| Delivvo (agregat) | audit tetap $2.500–$5.000 · hourly **$150–250** · rebuild $30–80k | |
| Redwerk | lantai satu-kali termurah yang terbit: **$4.799** | |

Konteks permintaan (dikutip Delivvo dari Stack Overflow Developer Survey 2025):
84% developer memakai/akan memakai AI coding tool; kepercayaan pada akurasi AI
turun ke 29%; 45% menyebut debug kode AI lebih berat daripada menulisnya.

### Indonesia (harga mikro jasa coding)

- Fastwork: perbaikan bug **mulai Rp100.000**
- Sribu: web/coding **mulai Rp99.000**
- Yorsha: per-bug **Rp560.000**
- Maintenance website starter: **Rp250.000/bulan**

## 3. ANALISIS (penilaian — bukan fakta)

- Semua harga luar negeri dijual oleh **agensi/senior**. Lantai $199 adalah
  harga *kredibilitas*, bukan biaya kerja. Celah untuk pemula jujur: artefak
  yang sama (laporan tertulis berprioritas) di lapisan **$29–49**.
- Untuk kelas: **Rp50.000** ≈ 1–2x makan siang, di atas lantai Fastwork,
  wajar untuk "audit proyek tugas/portofolio". Risiko jujur: banyak yang
  minta gratis — maka 3 audit pertama GRATIS sebagai pembuktian, baru
  penjualan ke-4 dst berbayar.
- Satu penawaran, dua harga: pekerjaan identik, bahasa dan kanal berbeda.

## 4. PENAWARAN — **ACCEPTED** (manusia, 2026-10-06)

Bahan kerja penawaran ada di **`audit-service/AUDIT-KIT.md`**
(checklist P0–P2, template laporan dengan kolom Bukti, alur 3 langkah,
3 draft pesan WhatsApp).

**"Audit kode proyek"** — harga tetap, tanpa retainer, keluaran =
laporan temuan berprioritas + daftar perbaikan (+ patch kecil opsional).

- **Domestik (kawan/adik kelas): Rp50.000**, bahasa Indonesia, via WhatsApp.
  3 pertama gratis untuk testimoni + contoh laporan.
- **Luar (vibe coder): $29**, bahasa Inggris, artefak sama.

**Urutan (rekomendasi): DOMESTIK DULU 1–2 minggu.** Distribusi gratis
(grup kelas), umpan balik cepat, 3 penjualan → bukti + testimoni + contoh
laporan berbahasa Inggris untuk naik ke pasar luar. Yang benar-benar langka
bukan bikin penawarannya, tapi pembeli asing pertama — itu pekerjaan
nyatanya.

Draft copy (ID, untuk di-review manusia sebelum dipakai):

> **Audit kode proyek — Rp50.000.** Kamu kirim repo/link project-nya, aku
> kasih laporan: apa yang rusak, mana yang penting duluan, dan cara
> memperbaikinya. Cocok buat project tugas, portofolio, atau yang mau
> di-deploy tapi ragu. Turnaround 2–3 hari. 3 slot pertama gratis buat
> testimoni.

## 5. Risiko & asumsi

- **A-001 | jalur bayar luar negeri | KYC platform butuh 18+ | confidence
  MEDIUM | impact HIGH | reversible ya (jual lokal dulu)** — kalau usiamu di
  bawah 18, PayPal/Payoneer bermasalah. Cek dulu sebelum menjanjikan apa pun
  ke pembeli luar; jalur domestik (QRIS/transfer bank) bebas masalah ini.
  **Status: perlu konfirmasi manusia.**
- **A-002 | bahasa Inggris laporan | asumsi cukup untuk laporan tertulis |
  confidence MEDIUM | reversible** — konfirmasi manusia sebelum pasar luar.
- **A-003 | distribusi = pekerjaan sebenarnya** — membuat penawaran butuh
  sehari; pembeli asing pertama bisa berminggu-minggu. Ini jasa berbentuk
  produk, bukan passive income.
- Tidak ada skill/gate/workbench yang diubah oleh proposal ini.

## 6. Langkah berikut

1. ~~Manusia menyetujui arah & harga (bagian 4)~~ — **SELESAI 2026-10-06**
   ("hmm cocok laa, lanjut").
2. **Bahan siap, tinggal kirim (milik manusia):** pilih satu draft di
   `audit-service/AUDIT-KIT.md` §5, kirim ke 3 kawan → kerjakan audit
   sesuai kit §2–§4 → kumpulkan testimoni → mulai Rp50.000.
3. Setelah ada bukti: terjemah ke EN + naik ke pasar luar (Reddit
   r/vibecoding, X, Fiverr) — tunduk pada cek A-001 (usia/KYC) dan
   A-002 (bahasa).

**Rollback:** hapus file proposal ini dan `audit-service/`. Tidak ada
skill, agent, atau konfigurasi workbench yang diubah oleh track ini.
