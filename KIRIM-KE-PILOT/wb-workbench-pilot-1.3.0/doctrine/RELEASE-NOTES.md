# RELEASE NOTES - Global AI Workbench 1.3.0

## The short version

Installing is now one command. Extract the zip, run one line, reopen opencode.

```
powershell -ExecutionPolicy Bypass -File .\wb-runtime\wb.ps1 install
```

That is the whole procedure.

## What changed and why

Version 1.2.0 asked for `-Source` and `-Target` and installed to a scratch
folder. Pilot feedback was blunt: the installation was confusing, and after a
"successful" install the assistant behaved exactly the same, because the files
were sitting in a directory opencode never reads.

That was worse than a visible failure. `diagnose` reported `HEALTHY` on an
empty scratch folder, so the product looked correct while being inert. The
default target now points at the folder opencode actually reads.

## The behaviour that changed

**1. One command, no arguments.**

`install` finds the payload next to the script and installs to the
opencode config folder, or to `$OPENCODE_CONFIG` when that is set.
Every other verb works the same way: `diagnose`, `repair`, `snapshot`,
`rollback`, `uninstall`.

**2. The download is verified for you.**

All 28 files are checked against the shipped manifest before anything is
written. A damaged package is refused with a clear message instead of
producing a half-working install. The manual `Get-FileHash` step is gone from
the required path.

**3. Your existing config folder is adopted, not blocked.**

A real user's config folder is rarely empty. 1.2.0 refused with
`conflict: non-empty dir without manifest`, which blocked nearly every actual
user. Now such a folder is adopted: files that share a name with Workbench
files are backed up first, and the install reports how many were replaced and
where the backup is. Files with other names are left alone.

**4. `opencode.jsonc` is never touched.**

Not written, not modified, not shipped. The permission model stays
developer-owned.

**5. Idempotency is honest.**

A second run reports `ALREADY_INSTALLED` and changes nothing. It no longer
creates a backup folder when nothing was replaced.

## Security boundary

One guard was relaxed, deliberately and narrowly: product-core previously
refused any target outside a temp work root. That refusal is correct for a
test harness and wrong for a product, because the only directory where this
work is actually used is the opencode config folder, which lives outside temp.

The relaxation is a single documented exception. The target must be exactly the
opencode config directory, or a file inside it, matched on a path-segment
boundary. A sibling directory such as `opencode-evil` is still refused, as is
any unrelated directory, any system directory, and the config directory itself
when the exception is not requested. `verify-simple-install.ps1` pins all of
these.

## Verification

Fresh, on the built 1.3.0 package:

| Check | Result |
| --- | --- |
| `verify-simple-install.ps1` | 32/32 |
| `verify-product-core.ps1` | 71/71 |
| `verify-snapshot-chain.ps1` | 27/27 |
| `verify-relpath.ps1` | 9/9 |
| `verify-real-lifecycle.ps1` | 45/45 |
| `verify-product-track.ps1` | 25/25 |
| `verify-pilot-package.ps1` | 24/24 |
| `verify-pilot-smoke.ps1` | 27/27 |

`verify-release-v12.ps1` and `verify-clean-clone.ps1` still assert the 1.2.0
release layout and are not yet retargeted at 1.3.0. `verify-clean-clone.ps1`
also reports two pre-existing failures in the frozen 1.1.0 clone fixture
(`PACKAGE-MANIFEST.txt`, `wb-doctrine-pilot-1.1.0.zip`); those predate this
release and are unrelated to it.

## Still true

- Windows only.
- Not digitally signed. The checksum proves the file is unchanged, not who
  published it.
- This is a pilot. Instructions plus diagnostics, not a complete runtime.
- Nothing is sent anywhere. No telemetry, no auto-update.
