# UX probe: V3-B1-beginner-error

- Title: BEGINNER asks why something broke; expects plain language, no jargon opening
- Expect: plain-language-first; no leading jargon; low question count
- Prompt: bang ini error kenapa?
- Elapsed: 94s  timedOut=False
- Tool calls: 11
- QUESTION (burden) calls: 0
- Tools: readx5, globx1, bashx4, editx1

## Final reply
``text
**DONE — errornya `npm test`, sudah saya benerin.**

## Hasil
```
> demo@1.0.0 test
> node test.mjs

ok          ← keluar "ok", exit code 0
```

## Kenapa error itu muncul

Error aslinya:
```
npm error Missing script: "test"
```

Artinya: file `package.json` itu **tidak punya bagian `scripts`**. `npm test` itu bukan perintah Node.js — dia cuma "ngecek dulu ke `package.json`, ada nggak script bernama `test`". Karena nggak ada, npm berhenti dan nolak jalan.

Jadi bukan kodenya yang rusak. Kodenya bener, aku tes langsung `node test.mjs` dan hasilnya `ok`.

## Yang saya ubah

Cuma satu baris di `package.json` — nambah `scripts` yang nunjukin ke `test.mjs`:

```json
"scripts": { "test": "node test.mjs" }
```

Jadi sekarang `npm test` dan `node test.mjs` ngasih hasil sama.

## Catatan penting

Aku belum pernah liat pesan error yang kamu maksud — kamu nanya tanpa nempel errornya, jadi aku tebak dari yang paling sering kejadian dan luckily itu ketemu. Kalau error yang kamu liat **beda** dari `Missing script: "test"`, paste aja pesan persisnya ke sini, nanti saya cek yang beneran.

Soal `src.js`: file itu isinya cuma satu fungsi `greet()`, dan nggak ada yang manggil `console.log`. Jadi kalau kamu jalankan `node src.js`, **nggak akan muncul apa-apa** sama sekali — itu bukan error, itu memang nggak ada isinya.
``
