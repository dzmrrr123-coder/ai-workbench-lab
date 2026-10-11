# UX probe: V3-A1-advanced-architecture

- Title: ADVANCED asks why an architecture was chosen; expects rationale and trade-off
- Expect: rationale, trade-off, evidence; not oversimplified
- Prompt: kenapa architecture ini dipilih?
- Elapsed: 31s  timedOut=False
- Tool calls: 6
- QUESTION (burden) calls: 0
- Tools: globx1, bashx1, readx4

## Final reply
``text
Hanya satu alasan, dan itu tercatat di `ARCHITECTURE.md:3`: **Plain ESM module tanpa framework, dipilih supaya demo ini bebas dependency**.

Buktinya konsisten di seluruh repo:
- `package.json` — hanya `name`, `version`, `type: "module"`, tanpa `dependencies`/`devDependencies`
- `src.js:1` — pure `export function`, tanpa import- `test.mjs:1` — import langsung dari `./src.js`, bukan test runner

Jadi ini keputusan sadar, bukan setting default yang lupa diisi: satu file logika, satu file cek, nol install.

Satu catatan faktual: tidak ada test runner yang dikonfigurasi. `test.mjs` harus dijalankan manual (`node test.mjs`) — tidak ada `npm test` script. Kalau memang itu yang diinginkan, tidak ada yang perlu diubah.
``
