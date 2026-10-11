# AUDIT KIT — "Audit kode proyek" (Rp50.000 · 3 pertama gratis)

Track: layanan jasa (lihat `proposals/monetization-path.PROPOSED.md`,
disetujui manusia 2026-10-06). File ini bahan kerja, bukan bagian dari skill
workbench. Tidak ada gate yang membacanya.

## 1. Ringkasan layanan

- **Yang dijual:** satu laporan audit tertulis untuk satu proyek
  (tugas, portofolio, atau app kecil yang mau di-deploy).
- **Harga:** Rp50.000 / proyek. 3 klien pertama **gratis** (imbal
  testimoni + contoh laporan).
- **Turnaround:** 2–3 hari kerja sejak repo/link diterima lengkap.
- **Keluaran:** laporan berprioritas (tabel di bawah) + daftar perbaikan
  berurutan. Patch kecil opsional, dihitung terpisah kalau diminta.

## 2. Checklist — apa yang benar-benar dicek

Dikerjakan berurutan, berhenti di mana pun waktu habis, dan **bagian yang
tidak sempat dicek ditulis apa adanya di laporan** (lihat §4).

| # | Bidang | Yang dicari |
| --- | --- | --- |
| 1 | **Salah pakai / rusak** | error yang muncul saat dijalankan, endpoint/route mati, form tidak mengirim, state salah |
| 2 | **Keamanan & otorisasi** | data/endpoint tanpa cek login, rahasia tertanam di kode (API key, password), input yang tidak divalidasi server-side, upload bebas |
| 3 | **Data** | query N+1, tulis tanpa transaksi bila harus atomik, hapus tanpa aman, struktur tabel yang memaksa duplikasi |
| 4 | **Deploy & dependensi** | apa yang bikin gagal di server (env, path, versi), dependensi usang/konflik, `node_modules`/`.env` masuk git |
| 5 | **Performa** | aset besar tanpa kompresi, query tanpa batas, blocking utama di halaman pertama |
| 6 | **Uji & kebersihan** | ada/tidaknya test untuk bagian penting, duplikasi kode, dead code |

Skala prioritas:

- **P0** — merusak keamanan/data atau membuat fitur inti tidak jalan. Perbaiki
  sebelum siapa pun memakai.
- **P1** — harus selesai sebelum di-deploy atau dikumpulkan.
- **P2** — perbaikan kualitas; boleh menyusul.

## 3. Template laporan (yang diterima klien)

```markdown
# Audit: <nama proyek> — <tanggal>

## Ringkasan (3 kalimat maksimum)
<paling penting, dalam bahasa awam: apa yang rusak, apakah aman dijalankan/dikumpulkan>

## Temuan

| # | Prioritas | Lokasi (file/baris) | Masalah | Cara memperbaiki | Bukti |
|---|-----------|---------------------|---------|------------------|-------|
| 1 | P0 | auth/login.php:12 | Password dikirim tanpa hash | pakai password_hash() | dibaca |
| 2 | P1 | api/posts.php:8 | Semua orang bisa hapus post | tambah cek sesi sebelum delete | belum dijalankan |

**Kolom "Bukti" wajib diisi salah satu dari:**
`dijalankan` (aku menjalankannya dan melihat hasilnya) ·
`dibaca` (aku membaca kodenya, tidak dijalankan) ·
`belum diverifikasi` (indikasi kuat, perlu kamu cek).

## Perbaikan berurutan
1. <langkah 1, paling kecil yang menutup P0>
2. ...

## Yang tidak sempat dicek
<apa adanya — daftar bidang di §2 yang belum disentuh, atau "semua dicek">
```

Kolom **Bukti** adalah pembeda: klien dibayar jujurnya, bukan yakinnya.
Jangan pernah menulis `dijalankan` kalau tidak dijalankan.

## 4. Alur kerja per klien

1. **Terima** — repo/link + cara menjalankannya. Kalau tidak bisa
   dijalankan, audit tetap jalan, kolom Bukti turun ke `dibaca`.
2. **Audit** — checklist §2, catat temuan sambil jalan (bukan di akhir).
3. **Kirim** — laporan §3 + tawarkan patch terpisah. Minta izin memakai
   hasil sebagai contoh (anonim) sebelum memakainya untuk klien berikutnya.

Batas jujur yang harus ikut di pesan penawaran: **audit menemukan masalah,
bukan jaminan bebas masalah.**

## 5. Draft pesan penawaran (WhatsApp — pilih satu, jangan kirim tiga)

**Varian A (khusus, untuk yang sedang mengerjakan tugas):**
> ada tugas project yang belum kelar / error? aku bisa audit kodenya —
> kasih laporan mana yang rusak, mana yang penting duluan, plus cara
> benerinnya. 3 orang pertama gratis, sisanya Rp50k. kirim link repo aja.

**Varian B (umum, untuk kelas/adik kelas):**
> lagii nyari yang bisa bantu cek-coding project portofolio? aku buka audit
> kode proyek: Rp50k, jadi laporan berprioritas (P0/P1/P2) + langkah
> benerinnya. 3 slot pertama gratis. yang mau, DM ya.

**Varian C (singkat, untuk grup):**
> open jasa audit kode proyek — 2-3 hari jadi laporannya, Rp50k
> (3 pertama gratis). cocok buat yang mau deploy / submit tapi ragu kodenya.

## 6. Setelah 3 gratis selesai

- Kumpulkan: testimoni (2–3 kalimat) + 1 laporan yang boleh ditampilkan
  (data di-blur/anonim).
- Laporan berbahasa Inggris dari hasil yang sama → bahan naik ke pasar
  luar ($29), tunduk pada cek A-001 (usia/KYC) dan A-002 (bahasa) di
  proposal.
