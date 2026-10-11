# PROPOSAL — Analisis cakupan guard AGENTS.md (keputusan manusia)

Status: **SELECTED + EXECUTED — Opsi B, keputusan manusia 2026-10-07** (jawaban
percakapan: "Opsi B — normalisasi 52 frasa (Recommended)"). Bukti eksekusi &
mutation check: §4 di bawah + entri "Batch 3b" di
`agents-md-compression.PROPOSED.md` bagian 4. Opsi A/C/D tetap terbuka bila
dibuka lagi; tidak ada pilihan lain yang dieksekusi.
Tanggal dokumen: 2026-10-07. Basis: Batch 3 selesai (AGENTS.md 660 baris, semua suite hijau).
Rekomendasi awal: **AI RECOMMENDED — Opsi B** · Confidence: **MEDIUM** (keamanan
teknis pola HIGH — kini terbukti mutation A/B; estimasi hemat baris lanjutan
masih UNVERIFIED sampai dicoba di batch berikutnya).

## 0. Kenapa dokumen ini ada

Batch 3 (reflow murni, nol kata berubah) membuktikan biaya nyata cakupan guard saat ini:
**11 frasa anchor strict terpecah hanya oleh perpindahan batas baris** (9 di
verify.ps1, 2 di verify-outcome.ps1), plus 3 insiden pemulihan script (loop `$w`
case-collide, indent daftar, CRLF vs `(?m)$`). Tiap perbaikan = edit manual yang
harus memindahkan titik pecah tanpa mengubah kata. Analisis ini mengklasifikasi
125 check floor-reading verify.ps1 (+ inventaris suite lain) supaya keputusan
"longgarkan guard atau tidak" diambil manusia dengan data, bukan rasakan.

## 1. Data (OBSERVED — ekstraksi mekanis 2026-10-07)

Klasifikasi 124 baris `Check` satu-baris + 1 loop family = **125 check** (guards.txt §C3):

| Kelas | Jumlah | Sifat terhadap reflow |
| --- | --- | --- |
| `$aFlat` (whitespace-normalized) | 50 | aman — lintas-baris sudah ditoleransi |
| anchor `(?m)^…` | 8 | sensitif bentuk baris (kolom-0 / `:` akhir) — memang klaim bentuk |
| frasa multi-kata polos `$a -match '…'` | **52** | **rapuh — putus di spasi mana pun** |
| token/kata tunggal | 14 | kebal putus baris |
| loop family (confidence ×3, causes ×4/×5) | (aFlat) | aman |

Suite lain (guards.txt §C2): truthfulness ~36 baca-floor (campuran strict dan
`\s+`), outcome ~20 (2 strict **terbukti putus** di Batch 3:
`Low-risk reversible work stays autonomous` varian ketat dan
`one experiment may be`), design-v3 & release-v15 nol anchor floor.

Catatan penting: **seluruh 26 kegagalan anchor sepanjang Batch 1–3 (T3: 1,
Batch 2: 14, Batch 3: 11) bukan perubahan makna** — semuanya restorasi kata
identik yang terpecah/dijatuhkan. Guard bekerja; yang terbukti mahal adalah
sensitivitasnya terhadap *bentuk baris*, bukan terhadap *kata*.

## 2. Klasifikasi peran

### 2.1 ESSENTIAL — jangan disentuh (~40 check)

Melindungi integritas/otoritas/anti-laundering; menghilangkan = melemahkan
perisai kejujuran:

- tabel & aturan klaim 7.0 (`OBSERVED`…`UNKNOWN`, "One state never silently…"),
  "read the result, not the intention", "no check behind it", outcome-word table;
- precedensi sumber ("human's explicit instruction…", "is a finding: report the mismatch");
- delivery gate: statuses `PASS|PASS WITH NOTES|BLOCKED|NOT VERIFIED`, affected
  dimensions, "light gate" vs full;
- V3 anti-laundering: "never reported as something the human approved",
  "never the way around", "never downgraded to a recommendation",
  hierarchy + tiga kelas; `Status: AI RECOMMENDED` label;
- bound anti-laundering verify.ps1 sendiri (`bLit -eq 711`, ceiling 900, headroom ≥20);
- "never weaken an assertion", "the evidence is stale",
  "Commit only when…explicitly requests it", "no commit permission boundary anymore";
- promosi pola: "never automatic", "never promote a pattern that is still PROPOSED";
- bootstrap: "never draft product scope, business rules, security policy, or visual
  identity", "never scaffold past an undecided";
- preflight/failure: "do not retry or route around it", "missing capability is never
  a missing requirement", "never a reason to downgrade a HUMAN REQUIRED verdict";
- self-audit: "could read as an approved human decision".

### 2.2 LIST-COVERAGE — satu klaim dipecah jadi N check (kandidat **MERGE**, cakupan tetap penuh)

Pola `((…) -and (…) -and …)` yang sudah dipakai 388/399/447 menunjukkan merge
aman. Kandidat:

- 374/375/376 — tiga kelas keputusan "defined" (→ 1 check tiga bagian);
- 394/395/396 — tiga hard-stop (security / financial / destructive);
- 495–500 — enam topik daftar Self-audit (→ 1 check enam bagian);
- 443 — alur bootstrap 7 kata (sudah satu check; urutan tetap di-assert);
- 454–461 — promosi pola 8 → ~4 gabungan alami (label 2, aturan 4, larangan 2).

Estimasi: 125 → **~105 check**, nol klaim hilang (setiap butir daftar tetap
di-assert; hanya pesan FAIL jadi lebih gabung). GRANULARITAS berkurang —
itulah biayanya.

### 2.3 PHRASE-EXACT — sensitif batas baris (kandidat **NORMALISASI** ke `\s+`)

52 frasa polos, termasuk 11 yang memaksa edit manual Batch 3:

`smallest sufficient` · `functionality, user experience, visual quality, responsive`
· `never reported as something the human approved` ·
`human-made, \`AI INFERRED\`, or \`AI RECOMMENDED\`` · `stays reversible may continue` ·
`(?m)^7. ask…`* · `(?m)^Recommendation:$`* · `must not quietly move a security or data
trust` · `Only blocking gaps stop work` · `UNVERIFIED\` by omission` ·
`one experiment may be … live` · (`Low-risk reversible work stays autonomous` — outcome).

(*dua anchor `(?m)` = klaim bentuk, lihat §2.4.)

Bentuk normalisasi (sudah dipakai di 388/399/447 dan outcome):
`'human-made,\s+\`AI INFERRED\`,\s+or\s+\`AI RECOMMENDED\`'` — kata, urutan, dan
tanda baca identik; yang dilepas hanya "harus berada dalam satu baris", yang memang
tidak pernah menjadi klaim. Ini **melonggarkan bentuk, bukan substansi** →
keputusan manusia.

### 2.4 TIDAK disarankan disentuh

- 8 anchor `(?m)` (7 di verify): itu memang klaim posisi baris (butuh kolom-0);
  mengubahnya = mengubah makna guard.
- §C2 truthfulness `$PAIRS`: sudah lintas-baris aman.
- Array struktural verify.ps1 (§D: 13 section, subsection, katalog, verdict) —
  pin bentuk yang disengaja.
- Suite design-v3 / release-v15: tanpa anchor floor, nol urusan.

## 3. Opsi untuk manusia

| Opsi | Isi | Biaya | Manfaat |
| --- | --- | --- | --- |
| **A** | Pertahankan 125 apa adanya | reflow manual ~11 edit/100 baris tiap batch; kompresi lanjut tersendat | granularitas maksimum |
| **B (REKOMENDASI)** | Normalisasi 52 PHRASE-EXACT ke `\s+`; sisanya utuh | melepas klaim "satu baris" yang tak pernah disengaja | reflow bebas tanpa 11-edit; kata tetap terkunci |
| **C** | B + merge LIST-COVERAGE (125 → ~105) | pesan FAIL lebih gabung; butuh tinjauan ulang tiap check | ruang kompresi terbesar yang masih jujur |
| **D** | Pindahkan RULE (bukan penjelasan) ke skill | keputusan arsitektur terpisah, di luar dokumen ini | jalan satu-satunya menuju ≤400 |

**Rekomendasi: B**, dengan A sebagai fallback aman. B tidak menghapus satu pun
klaim substantif, membuka batch kompresi berikutnya, dan tetap menangkap
perubahan kata (wajib dibuktikan dengan mutation check, §4). Opsi D tetap
keputusan terpisah — dokumen ini tidak memakannya.

## 4. Rencana verifikasi bila disetujui (status: **DIJALANKAN 2026-10-07, SEMUA LULUS**)

1. ✅ 52 literal frasa verify.ps1 (52 baris Check) -> `\s+`; 3 pola outcome
   strict (§2.3) -> `\s+`. Pola `(?m)`/`$aFlat`/token tak disentuh.
2. ✅ Mutation check: (a) ubah 1 kata ("smallest"->"minimal") -> verify **MERAH**
   (FAIL "complexity budget rule present", 601/1); (b) pulihkan, pecah frasa
   jadi 2 baris -> verify **602/602 hijau**; (c) restore final AGENTS.md:
   INVARIAN OK (36107 char), 660 baris, CR=0.
3. ✅ wb-audit 0/0; wb-check -Full GREEN 16/16 (ranAt 2026-10-07T11:53:24+07:00);
   outcome 77/0. guards §C3 diregenerasi (pola pasca-B).
4. ✅ Disposisi dicatat di `agents-md-compression.PROPOSED.md` bagian 4
   (entri Batch 3b).
5. ✅ **EKSTENSI (Batch 3c, 2026-10-07)** — setelah laporan 3b menyebut sisa
   frasa strict sebagai remaining risk, manusia menjawab "lanjut"; ekstensi
   dengan kelas identik B dijalankan sebagai AI RECOMMENDED (prosedur B
   persis, hanya cakupan pola lintas-suite):
   - outcome: 10 pola floor strict -> `\s+`; truthfulness: 17 pola floor
     strict -> `\s+` (termasuk 1 double-quoted); pola baca-file-lain dan
     label dibiarkan (bukan pembaca floor, file itu tidak di-reflow).
   - Mutation: (a) "as much"->"as greatly" -> truthfulness **MERAH** (FAIL
     T3); (b) pecah frasa dengan newline -> truthfulness **87/87 hijau**;
     (c) restore AGENTS sha 86270B6C cocok, INVARIAN 36107/660/CR=0.
   - Gate: wb-audit 0/0; wb-check -Full GREEN 16/16
     (ranAt 2026-10-07T13:58:17+07:00). Rollback: *.pre-Bext.bak.
   - Catatan: temuan byte final 43375 (bukan 43377 — salah ketik digit di
     catatan Batch 3; koreksi tercatat di guards.txt §A dan entri Batch 3).

## 5. Keputusan

- [x] **A** — tanpa perubahan guard
- [x] **B** — normalisasi 52 frasa (REKOMENDASI) — **DIPILIH MANUSIA 2026-10-07**
  (jawaban percakapan: "Opsi B — normalisasi 52 frasa (Recommended)")
- [ ] **C** — B + merge list-coverage
- [ ] **D** — bahas pemindahan RULE ke skill (terpisah)
- [ ] ditolak / revisi: ______

Status: **SELECTED (Opsi B)** — bukti eksekusi & mutation check dicatat di
`agents-md-compression.PROPOSED.md` bagian 4 setelah gate hijau.
**EXTENDED (Batch 3c)** — ekstensi B ke outcome (10) + truthfulness (17)
pola floor strict dieksekusi 2026-10-07 atas arahan "lanjut" (kelas identik;
status ekstensi: AI RECOMMENDED / PROPOSED sampai konfirmasi manusia);
bukti & mutation check di entri Batch 3c, gate GREEN 16/16
(ranAt 2026-10-07T13:58:17+07:00). Opsi C dan D tetap terbuka, belum dipilih.
