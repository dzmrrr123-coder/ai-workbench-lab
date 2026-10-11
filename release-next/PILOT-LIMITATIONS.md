# PILOT LIMITATIONS — Global AI Workbench 1.2.0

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
chain — and rollback then refuses.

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
close short, and the failure is detected by a test — but the underlying cause is
in the language model, not in this package. Expect it to happen occasionally.

## 7. Known issues found during pilot preparation, not yet fixed

| # | what | why it was not "fixed" |
| --- | --- | --- |
| D1 | One generated screen used its accent colour twice while its own design note said to use it once | it contradicts the generated project's own note, not the Workbench rules. Editing the artifact would have destroyed the evidence being reviewed |
| D2 | Another generated screen made a real visual choice (a centred card with a shadow) but left no written record of the reasoning | this is a design-memory gap in generated work, not a rendering fault |

Both are recorded rather than patched into rules, because a rule written for one
artifact would be a rule written for the wrong reason.

## 8. Single-origin evidence

Every check ran on one Windows machine. No other machine, no other Windows
version, no other PowerShell version. That is thin evidence for a package that
claims to work.

## 9. Nothing here is a security guarantee

This package has been reviewed for obvious problems: no secrets, no telemetry,
no network calls, no absolute machine paths, no hidden fallbacks. That is a
review, not a proof. Do not treat it as one.