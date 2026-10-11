# Mulai dari Sini — Workbench Pilot 1.4.0

Panduan ini untuk orang yang **tidak tahu apa-apa** soal hal ini.

Total ada **2 langkah**. Selesai.

---

## LANGKAH 1 — Ekstrak file zip

Klik kanan `wb-workbench-pilot-1.4.0.zip` → **Extract All** / **Ekstrak ke sini**.

## LANGKAH 2 — Pasang

Klik kanan di dalam folder hasil ekstrak, pilih **Open in Terminal** /
**Buka di Terminal**, lalu ketik **satu baris ini**:

```powershell
powershell -ExecutionPolicy Bypass -File .\wb-runtime\wb.ps1 install
```

Tekan Enter. Berhenti. Itu saja.

---

## Yang seharusnya muncul

```
INSTALL: INSTALLED
  - installed 28 files, verified
  integrity    : verified 28 files against the manifest
  installed at : C:\Users\<namakamu>\.config\opencode

DONE. Close and reopen opencode, and it will use this.
```

Kalau muncul `DONE.` → berhasil. Lanjut ke [SETELAH PASANG](#setelah-pasang).

Kalau **tidak** muncul `DONE.`, salin **persis** seluruh pesan yang muncul dan
kirim ke kami. Jangan diterjemahkan, jangan dipotong. Itu yang paling membantu.

---

## SETELAH PASANG

1. **Tutup semua jendela opencode**, lalu buka lagi. opencode membaca aturannya
   saat mulai, jadi harus dibuka ulang.
2. Jalankan opencode seperti biasa. Aturan dari Workbench sekarang yang dipakai.

That's it. Kamu tidak perlu menjalankan perintah lain apa pun untuk memakai
Workbench. `diagnose`, `repair`, dan `rollback` tetap ada kalau kamu butuh
nanti — semuanya juga bisa dijalankan tanpa argumen:

```powershell
powershell -ExecutionPolicy Bypass -File .\wb-runtime\wb.ps1 diagnose
```

---

## Yang sebenarnya terjadi di langkah 2

Supaya tidak ada kejutan, ini yang dilakukan perintah itu:

- **Memeriksa file zip-nya** masih utuh (28 file dicek satu per satu). Kalau ada
  yang rusak, perintah **berhenti dan tidak memasang apa-apa**.
- **Memasang ke folder konfigurasi opencode** —
  `C:\Users\<namakamu>\.config\opencode`. Itu folder yang benar-benar dibaca
  opencode, jadi setelah dipasang langsung terpakai.
- **Menyalin berkas lamamu**, kalau ada, ke folder backup lebih dulu. Kalau ada
  berkas kamu yang diganti, perintah itu akan menyebutkan jumlahnya dan letak
  backup-nya.
- **Tidak menyentuh `opencode.jsonc`.** Berkas pengaturan izin milikmu tidak
  pernah diubah, dan paket ini memang tidak menyertakannya.

Kalau jalankan perintah itu dua kali, yang kedua akan bilang
`ALREADY_INSTALLED` dan tidak melakukan apa-apa. Aman diulang.

---

## Kalau mau mencoba dulu tanpa benar-benar memasang

```powershell
powershell -ExecutionPolicy Bypass -File .\wb-runtime\wb.ps1 install `
  -Target "$env:LOCALAPPDATA\wb-pilot"
```

Ini hanya menyalin ke folder Sementara, **tidak** mengubah apa yang dipakai
opencode. Bagus kalau mau melihat isi berkasnya tanpa memakai.

---

## Kalau ada masalah

Kirim tiga hal ini:

1. **Perintah yang kamu jalankan**, disalin utuh.
2. **Pesan errornya apa adanya** — jangan diterjemahkan, jangan dipotong.
3. **Kamu sebenarnya sedang coba apa**, dan apa yang kamu harap terjadi.

---

## Ringkasan

| Kalau kamu mau | Yang dilakukan |
| --- | --- |
| Pasang | Ekstrak, lalu satu perintah |
| Memakai | Tutup lalu buka lagi opencode |
| Melaporkan masalah | Kirim 3 hal di atas |
| Mencoba tanpa memasang | Tambahkan `-Target` seperti contoh di atas |

---

## Yang belum bisa (baca dulu, jangan nilai sebagai bug)

- **Windows saja.** Belum diuji di Mac atau Linux.
- **Belum bertanda tangan digital.** Pemeriksaan file memastikan isi zip tidak
  berubah selama perjalanan, tapi tidak membuktikan siapa yang mengirimnya.
- **Belum aplikasi jadi.** Isinya aturan untuk asisten AI + alat cek.
- Ada satu jenis gangguan yang tidak bisa dideteksi (lihat `LIMITATIONS.md`).
