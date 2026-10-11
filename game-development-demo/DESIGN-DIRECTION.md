# DESIGN-DIRECTION — "HENTI!" (demo game untuk skill `game-development`)

Status: PROPOSED (draft arahan, dibuat sebelum markup — boleh diganti manusia).
Bukti konsep: pola tren dari riset `proposals/game-development.PROPOSED.md`
(micro-game timing = salah satu mekanik viral 2026).

## Task shape

Satu layar, satu input: hentikan garis bergerak di dalam zona hijau.
Zona mengecil + laju naik tiap hit → tekanan naik, skor naik.
Siklus: tap → hit/miss → retry instan. Potret (HP dulu), desktop = landscape lebar.

## Skeleton

```
[ BEST 128            ]        logical canvas 420×720,
[        1240         ]        scale-to-fit, DPR-aware
[   ┌ rail vertical ┐ ]        rail y170→610, x-center 210
[   │  zona hijau    │ ]        zona + inti amber
[   │  ▬ marker      │ ]        marker ayun konstan
[   └────────────────┘ ]
[        x7           ]        combo besar, mono
[ tap / spasi …       ]        hint satu baris
```

## Numeric scales

- Zona: 130px → min 36px (−7/hit); inti amber = 30% zona (min 14px).
- Laju marker: 300 → max 760 px/s (+28/hit).
- Skor: hit +12, perfect +30; best di localStorage.
- Tipografi: skor 64px mono bold; combo 28px; label 14px; hint 15px.
- Radius rail 13px; input = tap di mana pun (tanpa tombol).

## Palette roles

| peran | warna |
| --- | --- |
| bg ink | `#0B0E13` |
| surface rail | `#1A2029` |
| go (zona) | `#35E08A` |
| perfect (inti) | `#FFC53D` |
| danger (miss) | `#FF4757` |
| marker | `#FF5C5C` |
| text / muted | `#E8EDF5` / `#6E7889` |

## Signature anchor

Satu glance = satu cerita: **zona hijau yang mengecil di rail gelap dengan
angka skor mono besar**. Bukan kartu, bukan hero — rail-nya yang jadi wajah game.

## Three defaults to refuse

1. Gradient ungu/biru + headline tengah (bentuk AI generik).
2. Ikon emoji sebagai dekorasi/hiasan.
3. Modal tutorial / carousel onboarding — cukup satu baris hint
   (aturan 10 detik: langsung main).
