# PROPOSAL — Aturan pemilihan instruction file pada `/setup-matt-pocock-skills`

Status: **ACCEPTED → DITERAPKAN 2026-10-06** (manusia memilih "Terapkan
pengecualian" via checkpoint pertanyaan sesi lanjutan; perubahan diterapkan
pada sesi yang sama).

Disusun: 2026-10-06, sesi orchestrator. Diperbarui: 2026-10-06, sesi lanjutan.

## Mengapa proposal ini ada

Sesi ini membuktikan perilaku command di tiga sandbox, lalu menjalankannya di
proyek nyata `C:\laragon\www\sistem-pengaduan` (dipilih manusia). Sandbox tidak
memiliki `CLAUDE.md` yang dikelola mesin, jadi cacat ini baru muncul di proyek
nyata — persis guna menjalankan uji di proyek nyata.

## Temuan (OBSERVED)

`command/setup-matt-pocock-skills.md` bagian 4 berkata:

> Pick the instruction file:
> - If `CLAUDE.md` exists, edit it.
> - Else if `AGENTS.md` exists, edit it.

Di `sistem-pengaduan` keduanya ada, jadi aturan itu memilih `CLAUDE.md`.
Tetapi `CLAUDE.md` di repo itu berisi satu blok tunggal
`<laravel-boost-guidelines>…</laravel-boost-guidelines>` yang dibuat dan
ditulis ulang oleh `php artisan boost:install`. `AGENTS.md` (170 baris) adalah
project overlay yang ditulis tangan, dan §11-nya sendiri menyebut:

> This file is the project overlay.

Menambah blok `## Agent skills` ke dalam wrapper Boost berarti menaruh
konvensi proyek di file yang akan ditimpa oleh install ulang Boost, dan di
file yang tidak dibaca opencode.

## Yang dikerjakan pada sesi ini (AI RECOMMENDED, reversibel)

Blok `## Agent skills` ditulis ke **`AGENTS.md`**, bukan `CLAUDE.md` —
deviasi disengaja dari aturan bagian 4, alasannya temuan di atas. Diff-nya
persis 10 baris tambahan di akhir file, tanpa menyentuh konten lama, dan
`CLAUDE.md` tidak diubah sama sekali.

## Perubahan yang diterapkan (2026-10-06, sesi lanjutan — manusia menyetujui)

Bagian 4 command sekarang membedakan `CLAUDE.md` tulisan tangan dari
wrapper yang dihasilkan mesin:

> - If `CLAUDE.md` exists **and is hand-written**, edit it.
> - If `CLAUDE.md` exists but is a **machine-managed wrapper** - a single
>   tagged or generated block such as `<laravel-boost-guidelines>`, or text
>   that says it is regenerated - do not edit it: edit `AGENTS.md` instead,
>   because a block written into the wrapper is overwritten on the next
>   generator run. Say so in your report so the deviation is visible.
> - Else if `AGENTS.md` exists, edit it.
> - If neither hand-written file exists, ask which one to create.

Kalimat "never create AGENTS.md when CLAUDE.md exists" dipersempit menjadi
berlaku hanya untuk `CLAUDE.md` tulisan tangan, supaya tidak bertentangan
dengan pengecualian baru. Jika kandidat satunya-satunya adalah wrapper mesin,
command tetap bertanya, tidak memilih sendiri.

**Bukti (dijalankan setelah edit):**

```
wb-audit.ps1        ->  0 FAIL, 0 WARN (check frontmatter command lolos)
opencode debug config ->  command "setup-matt-pocock-skills" tetap ter-resolve
```

## Item ADJACENT pertama yang SUDAH diterapkan (AI RECOMMENDED)

Pada bagian 1 (Explore) command ditambahkan satu butir: cek ketersediaan
`gh` / `glab` sebelum mengusulkan tracker yang cocok dengan `git remote`.
Ditemukan karena mesin ini tidak punya `gh`, sedangkan Section A akan
menulis `docs/agents/issue-tracker.md` yang menyuruh skill memanggil `gh` —
konfigurasi yang tidak bisa dieksekusi. Diverifikasi: `wb-audit` tetap
0 FAIL / 0 WARN, dan `opencode debug config` masih me-resolve command-nya
dengan bullet baru di dalam template.

## Opsi yang tidak dipilih

Manusia menolak (secara tidak langsung, dengan memilih opsi lain) pilihan
"biarkan aturan CLAUDE.md menang". Konsekuensi yang tercatat bila opsi itu
dipilih: pada repo yang `CLAUDE.md`-nya dihasilkan generator, blok ini akan
ditimpa, dan pengguna harus memindahkannya sendiri.
