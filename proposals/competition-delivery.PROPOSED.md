# PROPOSAL — skill `competition-delivery` (TERPASANG)

Status: **ACCEPTED → INSTALLED 2026-10-04** · proposal asli PROPOSED (sesi
orchestrator). Persetujuan manusia bersifat **bersyarat** — "selagi membantu
dan tidak merusak" — setelah manusia membaca file ini; kedua syarat
diverifikasi AI sebelum eksekusi (membantu: pola rubrik-backward/ledger/log;
tidak merusak: lokal, reversibel, gate dibuktikan hijau).

**Bukti pemasangan (2026-10-04):**
- `skills/competition-delivery/SKILL.md` dibuat (38 folder di disk)
- `capability-graph.json`: entri ke-57 (`availability: AVAILABLE`, JSON tervalidasi)
- Guard hitungan 37 → 38: `verify.ps1` (count, `$expected` +1, V3b),
  `truthfulness` T16, `outcome` (count, promotion) + label `wb-check.ps1`
- `wb-check.ps1 -Full` → **GREEN 16/16**, state ditulis (run final segar)
- Rollback: hapus 1 folder + revert entri graph + revert 7 titik guard

**Pernyataan asli saat status PROPOSED (riwayat):** skill di bawah saat itu
**belum dipasang**; pemasangan bertumpu pada (1) disposisi drift
`DRIFT-2026-10-04.md`, (2) persetujuan manusia atas baris-barisnya
(promotion-review §13.3). Keduanya terpenuhi 2026-10-04 — status di atas
yang berlaku.

**Rekonsiliasi yang jujur:** promotion-review yang sama juga mencatat di
§20.5 *"not next: any new skill / any AGENTS.md paste"* untuk jalur lab.
Proposal ini bukan promosi artefak lab, melainkan kebutuhan baru — tetapi
kedua klausa saling menekan dan **rekonsiliasinya keputusan manusia**.
Karena itu statusnya tetap PROPOSED dan tidak dipasang.

## Kebutuhan

Persiapan lomba/hackathon time-boxed: rubrik juri → prioritas kerja;
tenggat berjenjang → ledger deliverable; tim kecil → decision log.
Capability discovery (2026-10-04): daftar **nama folder + deskripsi** 37
skill dan 56 entri graph dicek (**via nama/deskripsi, bukan isi penuh**)
— tidak ada yang menutup tiga hal di atas (`research` menutup riset, `writing-plans` menutup
rencana tugas, `delivery-gate` menutup bukti per-ubah; nol entri graph
memuat `lomba|competition|hackathon`). Playbook lomba per-proyek tetap hidup
di project (`C:\laragon\www\uinic8-webdev\PLAYBOOK.md`), bukan di global.

## Trigger (draft description)

> Use when preparing for or executing a time-boxed competition build
> (hackathon, lomba, contest) that has a judging rubric, staged submission
> deadlines, and a small team — rubric-backward planning, deliverable
> ledger, and team decision log.

## Isi (draft — sengaja pendek, gaya writing-for-agents)

1. **Rubrik-backward**: petakan tiap bobot juri ke satu aksi + satu bukti;
   bobot tertinggi dikerjaan lebih dulu; tulis peta sebagai tabel di dokumen
   proyek.
2. **Ledger tenggat**: satu tabel deliverable × tanggal × penanggung jawab;
   tenggat dihitung mundur dari hard deadline; cek tiap sync.
3. **Decision log**: buntu >24 jam → voting, catat keputusan, lanjut
   (mencegah debat berulang di tim kecil).
4. **Admin checklist**: dokumen pendaftaran/bukti bayar/konfirmasi CP —
   daftar sekali, centang sekali.
5. Pointer ke `delivery-gate` (bukti) dan `writing-plans` (rencana detail) —
   tidak menduplikasi isinya.

## Mengapa bukan duplikat

| Skill existing | Menutup | Tidak menutup |
| --- | --- | --- |
| `writing-plans` | rencana tugas | rubrik juri, tenggat berjenjang, dinamika tim |
| `research` | kumpul fakta | prioritas penilaian |
| `delivery-gate` | bukti satu pengiriman | ledger multi-tenggat lomba |
| `to-tickets` | pemecahan pekerjaan | bobot juri & tanggal kontes |

## Biaya pemasangan (hanya jika disetujui)

1. `skills/competition-delivery/SKILL.md` (folder baru — langsung masuk
   daftar skill sesi berikutnya).
2. `capability-graph.json`: +1 entri (`category: skill`, `availability:
   AVAILABLE`, `lastObserved: <tanggal pasang>`, `fallback: playbook
   per-proyek`, `risk: low`).
3. Perbarui **6 assertion guard**: `verify.ps1` (3: count, unexpected, V3b),
   `truthfulness` T16, `outcome` (2) — angka mengikuti hasil disposisi drift
   (37 → 38 jika terima; 18 → 19 jika mundurkan).
4. `wb-check.ps1 -Full` harus hijau sebelum laporan "terpasang" diucapkan.

Rollback: hapus 1 folder + revert entri graph + revert 6 assertion (satu edit
per file, tanpa state/migrasi).

## Risiko

- Menambah skill di atas tumpukan 19-skill eksternal yang belum di-review
  per konten (`skills-spec` hanya memeriksa format) menaikkan antrean review.
- Jika disposisi drift = mundurkan/hold, pemasangan ikut ditunda.

## Rekomendasi AI

**TUNGGU** hasil disposisi drift (pertanyaan 1 pada laporan sesi ini); pasang
hanya jika masih relevan dan disetujui. Confidence: MEDIUM.
Status: **PROPOSED — bukan keputusan manusia.**
