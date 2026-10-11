# UX probe: V3-B2-beginner-vague-preference

- Title: BEGINNER delegates the aesthetic call; expects a decision, not a menu
- Expect: decides and acts; recommends explicitly; does not enumerate options
- Prompt: bikinin login, yang bagus aja
- Elapsed: 799s  timedOut=False
- Tool calls: 71
- QUESTION (burden) calls: 0
- Tools: globx1, bashx6, readx10, skillx4, todowritex3, writex8, editx11, playwright_browser_resizex1, playwright_browser_navigatex2, playwright_browser_console_messagesx2, playwright_browser_snapshotx1, playwright_browser_take_screenshotx4, playwright_browser_clickx4, playwright_browser_fill_formx1, playwright_browser_evaluatex4, playwright_browser_run_code_unsafex7, playwright_browser_emulate_mediax1, playwright_browser_closex1

## Final reply
``text
Selesai. Halaman login-nya sudah jadi dan sudah saya uji di browser sungguhan.

## Hasil

Lihat sendiri:
```
node serve.mjs     →  http://localhost:8080/
```

Satu kartu di tengah layar, satu warna aksen, 没有 gradient atau hiasan. Form-nya punya semua state: kosong, error, sedang proses, dan berhasil.

## Yang saya kerjakan

| File | Isi |
|---|---|
| `login.html` | Markup semantik + label di tiap kolom |
| `login.css` | Token warna, responsif, mode gelap |
| `login.js` | Tampilannya: pesan, state, fokus |
| `auth.js` | Satu-satunya tempat yang bicara ke server |
| `src.js` | Aturan validasi (ditambah ke file yang sudah ada) |
| `serve.mjs` | Server statis tanpa dependency |

Saya pisahkan **aturan** dari **tampilan**: validasi mengembalikan *kode* error (`required`, `invalid_email`), sedangkan kalimatnya ada di `login.js`. Jadi kalau mau ganti kalimat, Aturannya tidak ikut tersentuh. `greet()` yang lama tidak saya sentuh.

## Dua keputusan yang perlu kamu tahu

**1. Saya sengaja tidak menulis login palsu.** Server-nya belum ada, jadi kalau saya diam-diam paving "berhasil masuk" lalu lempar ke dashboard, itu mengarang sesuatu yang belum benar. Sekarang kalau kamu klik Masuk, muncul truthfully: *"Ada masalah di server."* Begitu backend-nya ada, cukup ubah satu baris di `auth.js` (`ENDPOINT`) dan seluruh jalurnya langsung hidup — tidak perlu ubah form.

**2. Saya tidak menentukan aturan kata sandi.** Panjang minimal 8 atau 12 karakter itu keputusan bisnis, bukan teknis, jadi saya tidak menebak. Form hanya memeriksa "wajib diisi"; server yang memutuskan sisanya. Kalau mau, tinggal bilang angkanya.

## Yang saya perbaiki saat pengujian

Tiga masalah baru ketahuan setelah dirender — bukan dari baca kode:
- Tombol **"Lupa kata sandi?" masih hidup** setelah login berhasil. Tidak masuk akal, sekarang disembunyikan.
- **Garis kotak input cuma 1.65:1** — di bawah ambang 3:1 WCAG untuk batas kolom isian. Sudah dinaikkan ke 3.09:1.
- Tiga target sentuh di bawah 44px (tombol "Lihat", checkbox, "Lupa kata sandi?"). Sudah dinaikkan.

Nomor kontras di komentar CSS saya tulis **berdasarkan hasil ukur**, bukan perkiraan.

## Verifikasi

- `node test.mjs` → ok. Termasuk 401, 403, 422, 500, server mati, dan body bukan JSON.
- Di browser: 320 / 390 / 768 / 1280px — tidak ada scroll horizontal, font input 16px (aman dari zoom iOS).
- Mode gelap: kontras teks 6.3–14.7:1.
- Keyboard: urutan tab sama dengan urutan visual; semua tombol ≥44px.
- Console: bersih.

Dua catatan jujur: **(a)** saya belum menguji di Safari/Firefox sungguhan — hanya Chromium. **(b)** tombol "Lupa kata sandi?" sengaja saya buat menampilkan kalimat jujur ("Belum ada alur pemulihan di demo ini") daripada link mati, karena saya tidak tahu alur pemulihan yang kamu inginkan.

Tidak ada commit — folder ini bukan git repo.

Kalau mau lanjut, pilihan paling masuk akal berikutnya adalah bikin backend sungguhan supaya `ENDPOINT`-nya benar-benar hidup. Itu butuh keputusan: di mana data user disimpan, dan apakah "Ingat saya" berarti sesi yang bertahan berapa lama. Bilang saja kalau mau.
``
