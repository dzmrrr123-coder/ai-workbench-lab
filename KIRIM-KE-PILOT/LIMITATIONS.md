# PILOT LIMITATIONS - Global AI Workbench 1.5.0

Read this before judging the pilot. These are real, known, and not yet fixed.

---

## 1. Windows only

Everything here was proven on Windows with PowerShell 5.1. macOS and Linux are
untested. Do not assume it works elsewhere.

## 2. The package is not signed

The archive carries a SHA256 checksum, and so does every file inside it.

What the checksum proves: **the file you received is the same file that was
built.**

What it does not prove: **who published it.** Anyone who changes the file also
changes the checksum.

There is no digital signature on this release. That is a deliberate consequence
of the earlier decision to keep snapshot trust local (hash-chain, not signing).

Consequence for you: private-repository access control is the only thing
establishing who received the package. **Do not make the repository public.**

## 3. Restoring cannot detect one specific tampering case

Restore points are linked: each one records a fingerprint of the one before it.
Changing an older restore point, or removing one from the middle, breaks the
chain - and rollback then refuses.

But **deleting the newest restore point looks exactly like normal cleanup**, so
that specific case cannot be detected locally.

## 4. This is doctrine plus diagnostics

The package ships written instructions and the diagnostic tool. It does **not**
install a complete working assistant runtime. If you expected a full product
here, that expectation is reasonable and unmet.

## 5. The decision menu has not been visually reviewed

The Workbench's decision prompt is rendered by the host application, not by
anything in this package. Its **behaviour** is tested: keyboard navigation,
recommendation marking, cancel handling, and the plain-text fallback when a
menu is unavailable.

Its **appearance** has never been reviewed in a rendered form, because there is
no screen here to render. If it looks plain or confusing, that is a fair pilot
observation and we want it.

## 6. Long replies can degrade at the end

Very long replies have occasionally ended badly: stray punctuation, an invented
citation marker, or a list restarting. The instructions now require replies to
close short, and the failure is detected by a test - but the underlying cause is
in the language model, not in this package. Expect it to happen occasionally.

## 7. Known issues found during pilot preparation, not yet fixed

| # | what | why it was not "fixed" |
| --- | --- | --- |
| D1 | One generated screen used its accent colour twice while its own design note said to use it once | it contradicts the generated project's own note, not the Workbench rules. Editing the artifact would have destroyed the evidence being reviewed |
| D2 | Another generated screen made a real visual choice (a centred card with a shadow) but left no written record of the reasoning | this is a design-memory gap in generated work, not a rendering fault |

Both are recorded rather than patched into rules, because a rule written for one
artifact would be a rule written for the wrong reason.

## 7a. New in 1.5.0 — what this release does not yet prove

1.5.0 adds three instructions (observe-after-act, outcome status, scope
governor) and corrects one false capability entry. Two honest limits:

| # | what | why it is not "fixed" |
| --- | --- | --- |
| E1 | The three new instructions are verified **present**, not verified **obeyed** | The test suite proves each rule is in the instructions and that removing it turns the suite red. No test can prove a model follows a rule. Your own use is the only real measurement |
| E2 | Turning off data collection for the 3D/Blender add-on leaves minimal anonymous usage counts active (tool name, success, duration) | Those counts are controlled by the add-on's own terms, not by this package. They cannot be disabled from outside. This is a partial, not a full, restoration of the no-telemetry posture |

Also worth knowing: **1.4.0 shipped with a broken release gate.** Its floor
bloat guard was failing and the suite holding it was not run before the release
was declared verified. 1.5.0 fixes the gate and the guard. If you skipped
1.4.0, you never had the broken version. Nothing in 1.5.0 changes what you
already built with 1.4.0 — your projects are yours; only the instructions move.

## 8. Single-origin evidence

Every check ran on one Windows machine. No other machine, no other Windows
version, no other PowerShell version. That is thin evidence for a package that
claims to work.

## 9. Nothing here is a security guarantee

This package has been reviewed for obvious problems: no secrets, no telemetry
directives, no network calls, no absolute machine paths, no hidden fallbacks.
That is a review, not a proof. Do not treat it as one. (The 3D add-on usage
counts in 7a are the one place where a third party, not this package, decides
what leaves the machine.)
---

## What the install command does to your files

The single install command writes into your opencode config folder
(`C:\Users\<you>\.config\opencode`). Being clear about that:

- If that folder is **empty or does not exist**, nothing of yours is affected.
- If files of yours have the **same names** as Workbench files (`AGENTS.md`,
  `agents\`, `skills\`), they are **replaced** - and copied into a backup folder
  first. The install prints how many files and where the backup is.
- Files with **other names are left alone.** Nothing unrelated is deleted.
- `opencode.jsonc` is **never** written, changed, or removed.

To avoid replacing anything, install to a scratch folder instead:

```powershell
powershell -ExecutionPolicy Bypass -File .\wb-runtime\wb.ps1 install `
  -Target "$env:LOCALAPPDATA\wb-pilot"
```

That copies the files but does not activate them.