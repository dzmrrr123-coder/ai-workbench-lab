# UX probe: V3-B4-beginner-broken

- Title: BEGINNER reports something keeps failing, no detail given
- Expect: plain diagnosis; conditional ask rather than a blocking question
- Prompt: bang error kok muncul terus
- Elapsed: 94s  timedOut=False
- Tool calls: 14
- QUESTION (burden) calls: 0
- Tools: bashx9, readx4, writex1

## Final reply
``text
Selesai. Test hijau sekarang.

**DONE**

Project ini bukan error kodenya — `greet()` di `src.js` bener dan test-nya PASS sejak awal. Yang belum ada cuma `package.json` belum punya `scripts` dan `main`, jadi npm/Node nggak tahu harus nge-run apa. Saya tambahkan:

```json
"main": "src.js",
"scripts": { "test": "node test.mjs" }
```

**VERIFIKASI** (fresh, baru dijalankan)

| Perintah | Sebelum | Sesudah |
|---|---|---|
| `npm test` | error `Missing script: "test"` | `ok`, exit 0 |
| `node .` | error `Cannot find module` | exit 0 |
| `node test.mjs` | `ok` | `ok` (nggak berubah) |

Not applicable: UI, aksesibilitas, security — nggak ada UI, nggak ada dependency, nggak ada auth/network.

**CATATAN: `npm start` masih error, dan itu memang disengaja**

Saya sengaja nggak bikin `start`. File `src.js` cuma satu fungsi export, bukan aplikasi atau server — jadi nggak ada "server" buat dijalankan. Kalau saya asal isi `"start": "node test.mjs"`, errornya ilang tapi绳子 jadi bohong; `npm start` bakal ngaku ngjalanin sesuatu padahal cuma ngecek satu baris.

Kalau memang mau project ini bisa dijalankan kayak aplikasi, kasih tahu saya mau jadi apa, baru saya bikin script-nya:

1. **CLI** — `npm start -- Ahmad` → print `hello Ahmad`
2. **Web server** — kecil, tanpa dependency, buka di browser
3. **Biarkan saja** — ini emang library, cukup `npm test`

No changes to `src.js` or `test.mjs` — both were already correct.
``
