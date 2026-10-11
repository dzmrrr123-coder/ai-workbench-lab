# PROPOSAL — skill `game-development` (global workbench)

Status: **ACCEPTED → INSTALLED 2026-10-06.** Proposal asli PROPOSED (sesi
orchestrator); manusia menyetujui pemasangan via checkpoint pertanyaan
("Pasang sekarang") pada sesi yang sama, setelah draft & dampak guard
tertulis di file ini.

**Bukti pemasangan (2026-10-06):**
- `skills/game-development/SKILL.md` dibuat (39 folder di disk; frontmatter
  name=disk, description ada — diverifikasi pra-gate)
- Guard count 38 → 39 di 6 titik: `verify.ps1` (`$expected` + nama,
  `39 skill folders exactly`, V3b), `verify-truthfulness.ps1` T16,
  `verify-outcome.ps1` (2 assertion); label `wb-check.ps1` → `skills/ (39)`
- `capability-graph.json`: entri ke-58 (JSON tervalidasi, backup
  `.pre-regupdate.bak` disegarkan)
- `wb-check.ps1 -Full` → **TOTAL GREEN, 16/16 suite** (run segar 2026-10-06:
  verify 566/0 · truthfulness 87/0 · outcome 77/0; state ditulis hijau)
- Floor `AGENTS.md` global TIDAK disentuh (849 baris, SHA sama) → guard
  bound tidak tumbuh
- Rollback: pinggirkan 1 folder skill → revert 6 titik guard + entri graph
  ke-57 → `wb-check -Full` hijau

**Validasi manusia (2026-10-06, conversation):** prototipe demo
`game-development-demo/` ("HENTI!") dinilai user **"cukup seru"** — konsep
timing-micro-game-nya mendapat penilaian positif manusia (bukan lagi sekadar
AI RECOMMENDED; status konsep: **ACCEPTED-by-human** untuk dipakai sebagai
baseline konsep game berikutnya).

Disusun: 2026-10-06, sesi orchestrator. Permintaan manusia (conversation):
"kembangkan global workbench agar membuka keahlian baru yaitu buat game —
mulai dengan riset tren game ringan di HP dan laptop yang berpotensi rame."

Ikut jalur preseden `competition-delivery.PROPOSED.md` (proposal → manusia
baca → approval → pasang → guard 38 → 39 → `wb-check -Full` hijau).

## Kebutuhan

Workbench punya 38 skill, nol di antaranya membantu membuat game. Permintaan
manusia: buka keahlian bikin game, mulai dari arah tren game yang ringan
cross-device (HP + laptop) tapi berpotensi banyak dimainkan. Riset tren dan
pilihan stack dilakukan sesi ini (ringkasan di bawah); skill yang memakai
hasil riset itu adalah artefak yang diproposalkan.

## Riset (OBSERVED — hasil websearch sesi 2026-10-06)

Klaim berasal dari halaman yang di-fetch search provider; angka pasar/tren
adalah laporan pihak ketiga, belum diverifikasi silang.

**Tren game ringan & viral (2026):**
- Browser games instant-play: tanpa download, load <1,5 detik di 4G, mobile-first
  (weeklyarcade.games — 29+ game diuji, rerata <50KB); pasar browser game
  diproyeksi $9,07 miliar pada 2030.
- Hypercasual masih hidup: 29,1% instal game, sesi +31% YoY, rerata sesi
  21,56 menit (Adjust 2026 via businessofapps/gamedevreports) — tapi model
  menang 2026 = **hybrid-casual**: core loop instan + meta progression.
  Retention rerata D1 27% / D7 8% / D30 2%; top title target D30 ≥5%.
- Formula viral 2026 (meliorgames): mekanik kebaca dalam beberapa detik dan
  bisa dijelaskan satu kalimat; terlihat bagus di klip 10 detik (TikTok/
  Shorts); reward di 20-30 detik pertama; siklus sangat pendek; momen
  shareable (skor, kegagalan konyol, humor); kontrol satu sentuh; tanpa
  tutorial wajib; lintas perangkat.
- Contoh nyata: Brush Jjaemu (kucing, Apr 2026) viral karena aturan langsung
  + reaksi lucu + skor layak dibagikan; Italian Brainrot Clicker menumpang
  meme; Taipei GTA (browser, vibe-coded) 1,2 juta concurrent dalam 3 hari
  (tomshardware 2026-10-04).
- Mekanik dengan prototipe potensial (vexillogic 2026): merge/drop physics,
  puzzle parkir/sorting, one-touch runner, loop cleaning/ASMR, stacking,
  micro-game timing (Ticktock), clicker bertema meme, arcade remake.
- .io multiplayer: tetap genre instant-play yang kuat untuk retensi sosial
  (CrazyGames/Poki: Bloxd.io, Smash Karts, Hexanaut) — tapi butuh server,
  jadi di luar slice pertama.

**Stack ringan lintas perangkat (OBSERVED):**
- Vanilla Canvas 2D: 0KB overhead library, ~15ms cold start, 60fps di HP
  mid-range, keandalan kode-AI tertinggi; default untuk game 2D ringan
  (hookin.io benchmark 2026-03).
- Phaser 3 + Vite: ~400-980KB, physics/tilemap bawaan — pakai HANYA saat
  butuh physics sungguhan. Phaser 4 belum stabil (openreplay 2026-04).
- 3D: Three.js (~660KB) untuk lean; Babylon.js/PlayCanvas untuk fitur penuh;
  jaga low-poly agar 45-60fps di HP mid-range.
- Godot/Unity web export: 12,3MB gz vs Phaser 1,8MB (pixelgamecraft 2026-09,
  benchmark asli) — cocok kalau target utama BUKAN web mobile; mati di
  first-load untuk target "ringan di HP".
- Teknik perf wajib: texture atlas (1 draw call vs puluhan), object pooling,
  partikel dikurangi di mobile, ukur FPS sebelum optimasi
  (generalistprogrammer Phaser perf guide 2026-03).

## Apa yang berubah (jika disetujui)

- **TAMBAH** `~/.config/opencode/skills/game-development/SKILL.md` (draft
  lengkap ada di bagian "Draft skill" bawah) → count skill 38 → 39.
- **UPDATE guard count** (persis pola runbook D4 di DRIFT-2026-10-04):
  - `verify.ps1`: `$expected` +1 nama, `38 skill folders exactly` → 39,
    assertion V3b (daftar nama yang lolos).
  - `truthfulness-hardening\verify-truthfulness.ps1` T16: `skill count 38` → 39.
  - `outcome-engineering\verify-outcome.ps1`: `still exactly 38 skills` → 39,
    `promotion did not add a subsystem` (7 agent / 39 skill).
  - Label informatif `wb-check.ps1` bila menyebut count skill.
- **TAMBAH** entri ke-58 di `capability-graph.json` (category skill,
  availability AVAILABLE, lastObserved 2026-10-06).
- **TIDAK disentuh**: `AGENTS.md` global (floor tidak tumbuh → guard bound
  aman), folder skill lain, agents (tetap 7), MCP, permission.

**Gate wajib setelah pemasangan:** `wb-check.ps1 -Full` TOTAL GREEN 16/16
(state sebelumnya hijau 16/16 — diverifikasi sesi ini lewat
`wb-check-state.json`), atau klaim "selesai" tidak diucapkan.

**Rollback** (konvensi `Move-Item`, tanpa hapus permanen): pinggirkan folder
`skills\game-development` → revert 5 titik guard count + entri graph ke-57 →
re-run `wb-check -Full` hijau.

## Draft skill (dipasang 2026-10-06, isi di bawah = isi file di disk)

```markdown
---
name: game-development
description: Use when building or planning a game - browser/HTML5 games,
  hypercasual or .io prototypes, clicker/runner/puzzle/arcade mechanics, game
  jam entries - or when asked what game to make, which game stack to choose
  (Canvas vs Phaser vs Three.js), or to research trending lightweight games.
---

# Game Development

Stance: **lightweight cross-device first**. The same URL must load and play
on a mid-range phone and a laptop. Budget before features.

## 1. Pick the stack (one decision, then commit)

- 2D, no real physics -> **vanilla Canvas + JS, one HTML file** (0 KB library
  overhead, 60fps budget, most reliable AI-generated code). Default.
- 2D needing physics/tilemaps -> **Phaser 3 + Vite** (never Phaser 4, not
  stable). Confirm bundle stays ~2MB gzipped before adding assets.
- 3D -> **Three.js** (lean) or **Babylon.js** (batteries); low-poly only,
  target 45-60fps on mid-range mobile.
- Godot/Unity web export: only when the primary target is NOT mobile web
  (payload 5-40MB kills first load).

## 2. Design the loop (10-second rule)

- Mechanic explainable in ONE sentence; first action clear in seconds.
- First win within 30 seconds; instant feedback (motion + sound + score);
  fair failure; retry in under 2 seconds -> the "one more try" cycle.
- Short cycles beat long ones. Reward early (first 20-30 seconds).
- Load under 1.5s, works from 320px, touch-first controls with generous
  targets; keyboard/mouse on desktop.

## 3. Make it shareable

- A score/result worth screenshotting; a funny or unexpected moment.
- The whole game legible in a 10-second clip (the watchability test).

## 4. Performance levers (measure first)

- One texture atlas per scene; object-pool anything that spawns often;
  cap particles/effects on mobile; render at reduced resolution if FPS
  drops. Target a steady 60fps on a mid-range phone.

## 5. Verify before done

- Play a full round in the browser at desktop viewport AND at 375px
  mobile viewport; zero console errors; FPS visibly stable.
- Load `mobile` for touch/layout, `designing-user-experience` for states,
  `ui-quality` for polish, `accessibility` for contrast/focus.

## Reference: trend snapshot (dated 2026-10; re-research per game)

- Hypercasual = 29.1% installs, sessions +31% YoY; winners now hybrid-casual
  (instant core + light meta progression). D1 27% / D7 8% / D30 2% average.
- Viral pattern: one-sentence mechanic + funny/shareable moment + instant
  retry; meme-driven themes; timing micro-games; merge/sort/runner mechanics.
- Instant-play browser portals (no download) are the distribution; .io
  multiplayer adds stickiness but needs a server (later slice).
- Trends decay: run the `research` skill before starting a new game.
```

## Mengapa rute ini - dua batasan yang ditemukan (OBSERVED)

1. Guard count (`verify.ps1:141` dan dua file verify lain) mengharap tepat
   38 skill — menambah skill TANPA update guard membuat gerbang merah,
   persis akar A insiden DRIFT-2026-10-04. Review + guard update + gate
   hijau adalah satu paket, bukan langkah terpisah.
2. promotion-review §20.5 tercatat "not next: any new skill" (dikutip di
   DRIFT) — keputusan itu dijawab ulang oleh manusia per-skill
   (competition-delivery lolos lewat proposal ini juga), jadi skill baru
   tetap lewat jalur proposal → pembacaan → persetujuan.

## Alternatif yang DITOLAK (bukan keputusan yang disetujui)

- **Bikin game demo langsung** tanpa skill: tidak membuka keahlian di
  workbench seperti diminta; capability hilang antar-sesi.
- **Agent `gamedev` baru**: over-engineering — yang dibutuhkan adalah
  reference (stack, pola, budget), bukan sub-agent (T16 anti-bureaucracy
  juga menjaga 7 agent).
- **Skill riset tren saja** (tanpa build guidance): tren basi cepat;
  yang awet adalah budget + decision ladder; snapshot tren diletakkan sebagai
  reference ber-dated di dalam skill.

## Integritas bukti (dijujur, bukan dirapikan)

- Riset = OBSERVED dari hasil websearch sesi ini; angka pasar berasal dari
  laporan pihak ketiga, **belum diverifikasi silang**.
- State gate: `wb-check -Full` dijalankan SEGAR setelah pemasangan →
  TOTAL GREEN 16/16 (verify 566/0 · truthfulness 87/0 · outcome 77/0),
  state ditulis; 0 suite non-PASS.
- Skill belum di-load opencode sebagai skill aktif — config dimuat saat
  startup, jadi sesi berjalan baru mengenalnya SETELAH restart. Kualitas
  runtime-nya `UNVERIFIED` sampai restart + pemakaian pertama. Yang sudah
  terverifikasi: struktural (frontmatter valid, lolos loop `verify.ps1`
  per skill) dan gate agregat hijau dengan skill di disk.

## Rollback

Pinggirkan `skills\game-development` (konvensi Move-Item) → revert guard
count (verify ×3, truthfulness ×1, outcome ×2) → revert entri graph ke-57 →
`wb-check -Full` hijau. Sama persis pola rollback competition-delivery.
