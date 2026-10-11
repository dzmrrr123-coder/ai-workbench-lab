# LAB INVENTORY (generated, read-only)

74 top-level items. Nothing was moved or deleted; this file only records what is
there, so an archive decision can be made from evidence instead of from a hunch.

| kind | items | bytes |
| --- | --- | --- |
| `REVIEW` | 36 | 21843252 |
| `BASELINE` | 4 | 12374 |
| `LIVE` | 11 | 31223895 |
| `SNAPSHOT` | 23 | 3456764 |

**SNAPSHOT** — pre-change copies taken before a promotion. Kept because they are
the rollback path, and a snapshot with no record of what it protected is just
clutter. Each one names its phase (ollback-reality-pre, ollback-outcome-pre)
except ollback-canary, which mixes 20+ runs and is the largest at 1.5 MB.

**SUPERSEDED** — `dist-v1.0.0` through `dist-v1.4.0` and `payload-v1.0.0`
through `payload-v1.4.0`. Each is byte-reproducible from its source, so they are
rebuildable rather than unique evidence. `dist-v1.5.0` is NOT superseded.

**REVIEW** — 36 items, 21.8 MB, mostly generated evidence. Largest offenders are
the `raw.json` probe transcripts. Nothing here is classified automatically as
safe to delete; that is a human call.

**Why nothing was moved:** moving a directory can silently break a suite that
reads it. `verify.ps1` references `baseline`/`baseline-v2`, and the release
verifiers reference `dist-v1.5.0`/`payload-v1.5.0`. An archive that is not
re-verified afterwards is a regression wearing a tidiness costume.
