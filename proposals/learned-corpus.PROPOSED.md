# PROPOSED — learned-corpus: menyerap desain + teknologi dari hasil kompetisi

Status: **INSTALLED sebagai `AI RECOMMENDED`; proposal tetap PROPOSED sampai
manusia mengonfirmasi.** Ditolak = jalankan rollback di bawah.
Tanggal: 2026-10-04 · Sesi orchestrator · Guard sebelum & sesudah: `wb-check -Full`.

## Pemicu

Manusia mengirim 4 artefak Instagram UINIC (2 Des 2025) dan meminta:
"pelajari dari hasil yang sudah ada … lebih modern, tidak monoton, tidak
terhalang keterbatasan global workbench" — lalu klarifikasi: **bukan hanya
desain, tapi teknologi dan referensi yang mereka pakai.**

## Apa yang berubah (4 file, 0 guard)

| File | Perubahan |
|---|---|
| `skills/designing-frontend-interfaces/references/learned-corpus.md` | **BARU** — korpus: bukti & evidence-state, sistem visual tereparameter, 3 signature move, kegagalan template-monoton, pola stack, referensi domain |
| `skills/designing-frontend-interfaces/references/aesthetic-directions.md` | arah **13. Signal Poster** (12 → 13) |
| `skills/designing-frontend-interfaces/SKILL.md` | +1 frasa di checklist Step 2, +1 baris di tabel Reference Files |
| `ai-workbench-lab/proposals/learned-corpus.PROPOSED.md` | catatan ini |

`AGENTS.md` **tidak disentuh** (849 baris, snap D4).

## Mengapa rute ini — dua batasan yang ditemukan (OBSERVED)

1. `outcome-engineering\verify-outcome.ps1:168` —
   `Check "floor within the D4 snapshot (849 accepted 2026-10-04)" ($nowLines -le 849)`.
   **Floor AGENTS.md terkunci di ≤849.** Menambah aturan apa pun ke floor akan
   memerahkan suite dan menuntut keputusan manusia untuk mematikan ulang snap.
   → ilmu dirujuk ke referensi *on-demand*, bukan ke floor yang sudah
   18.376 token/turn.
2. `verify.ps1:141` + `truthfulness:260` — skill **dikunci persis 38** dan ada
   `$expected` name list. Skill baru = 6 assertion hitungan + runbook gaya D4.
   → dikecualikan: budget kompleksitas AGENTS.md §1 ("extend a skill instead
   of adding a near-duplicate"); tidak ada skill lama yang memegang korpus
   nyata, jadi ini perpanjangan, bukan pengganda.

## Alternatif yang DITOLAK (bukan keputusan yang disetujui)

- **B — skill baru `reference-corpus`** → butuh sentuh `verify.ps1`,
  `verify-truthfulness.ps1`, `verify-outcome.ps1` + entri graph + keputusan
  bound. Ditolak: guard adalah titik review yang dirancang (D2/D4), dan
  korpus ini non-dekat dengan 38 skill yang ada.
- **C — tulis aturan ke AGENTS.md** → langgar snap D4 ≤849. Ditolak.

Kalau manusia menghendaki B atau C, keduanya sah — tetapi keduanya **HUMAN
REQUIRED** (perubahan guard/bound), bukan sesuatu yang boleh dilewati diam-diam.

## Integritas bukti (dijujur, bukan dirapikan)

- 3 dari 4 URL deploy **mati** saat dicek 2026-10-04 (404 / koneksi gagal).
- Stack sebenarnya (framework, DB, model, provider AI) = **`UNKNOWN`** —
  korpus melarang menyebutnya.
- Hosting Laravel Cloud & Vercel = **`INFERRED`** dari domain yang tercetak.
- Websearch tidak menemukan korelasi eksternal → **`UNKNOWN`**.

## Rollback

Hapus `learned-corpus.md`, undo 2 edit di `SKILL.md`, hapus blok
`## 13. Signal Poster`, hapus catatan ini. Tidak ada guard yang diubah, jadi
rollback tidak menyentuh `verify*.ps1`.
