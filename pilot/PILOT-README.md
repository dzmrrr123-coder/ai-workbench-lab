# PILOT README — Global AI Workbench (Windows pilot)

Thanks for trying the pilot. This page is written for a first-time user.
You do not need to read anything else before starting.

---

## WHAT THIS IS

Global AI Workbench is a set of written instructions ("doctrine") that makes an
AI coding assistant work consistently: how it plans, how it decides what needs
a human, how it verifies its own work, and how it refuses to guess.

This pilot delivers those instructions to your machine, plus a small
diagnostic tool so you can check what is installed and ask for help when
something is wrong.

It is **not** a product you depend on day to day yet. It is a pilot.

---

## SUPPORTED ENVIRONMENT

- **Windows** is the only platform proven for this pilot.
- PowerShell 5.1 or newer (already included with Windows).
- Works fully offline. Nothing is sent anywhere.

---

## INSTALL

1. Unzip `wb-doctrine-pilot-1.1.0.zip` into a folder you choose. You will see
   two folders:
   - `doctrine\` — the instructions that get installed.
   - `wb-runtime\` — the diagnostic tool. You run this, you do not install it.
2. Check the download is intact (optional but recommended):

   ```powershell
   Get-FileHash .\wb-doctrine-pilot-1.1.0.zip -Algorithm SHA256
   ```

   Compare it with the number in `wb-doctrine-pilot-1.1.0.zip.sha256`.
3. Install:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\wb-runtime\wb.ps1 install `
     -Source .\doctrine -Target "$env:LOCALAPPDATA\wb-pilot"
   ```

You should see `INSTALL: INSTALLED`.

---

## FIRST CHECK

Run this whenever you want to confirm things are fine:

```powershell
powershell -ExecutionPolicy Bypass -File .\wb-runtime\wb.ps1 diagnose `
  -Target "$env:LOCALAPPDATA\wb-pilot" -Source .\doctrine
```

Keep `-Source .\doctrine` in the command. Without it, the tool compares your
install against its own built-in test sample and will warn about a version
difference that does not exist. That warning is safe to ignore, but it is
noise, so it is easier to leave the flag on.

You want to see: `STATUS: HEALTHY`

If you see `DEGRADED`, it still works but something needs attention.
If you see `BROKEN`, something is wrong — see DIAGNOSE below.

---

## DIAGNOSE

`diagnose` explains problems in plain language and tells you what to do.
It never prints internal jargon unless you ask.

To see the technical layer (useful when reporting an issue):

```powershell
... wb.ps1 diagnose -Target "<your folder>" -Source .\doctrine -Detail
```

If a problem exists, `diagnose` says either "Workbench can fix this safely" or
"needs your decision". Only the second kind needs you.

Some things appear under **"Need your decision"** rather than
"Warnings (can wait)". That is deliberate: if the pilot finds a file it does
not recognise, it will not delete it. Something unfamiliar to the tool might be
something you added on purpose.

---

## REPAIR

```powershell
... wb.ps1 repair -Target "<your folder>"
```

- Safe repairs happen automatically: a missing file, a file whose contents
  changed, a config file that stopped being readable. These are reversible and
  are backed up first.
- Risky repairs **stop and ask**. You will see `NEEDS_APPROVAL` and an
  explanation. Nothing risky happens without you.

---

## SAVE A RESTORE POINT (before experimenting)

If you plan to change things, save a restore point first:

```powershell
... wb.ps1 snapshot -Target "<your folder>"
```

This is instant and safe. If later something goes wrong, use ROLLBACK below.

## ROLLBACK

If a repair made things worse, you can go back to an earlier verified state:

```powershell
... wb.ps1 rollback -Target "<your folder>" -Confirm
```

Every change made before an update is saved as a "restore point". Rollback
puts the most recent one back.

Important: rollback **refuses to run** if the restore point history looks
like it was tampered with. That is deliberate — it will not silently restore
onto a history someone edited by hand. If that happens, you will see
`BLOCKED`, and you should send the message to support rather than forcing it.

---

## UNINSTALL

```powershell
... wb.ps1 uninstall -Target "<your folder>" -Confirm
```

This removes only the pilot's own files. **Your own project files are never
touched.** Restore points are kept as a safety net.

---

## REPORTING AN ISSUE

The most useful thing you can send is the output of one command:

```powershell
... wb.ps1 diagnose -Target "<your folder>" -Source .\doctrine -Detail
```

Then tell us what you were trying to do, and what you expected instead.
"Please paste the diagnose output" saves both of us a long back-and-forth.

---

## SAFETY — PLEASE READ

- This is a **pilot, not production**. Do not depend on it for work that
  matters.
- **Do not use real secrets** (passwords, API keys, production credentials)
  while testing this.
- Prefer a disposable or non-critical workspace for your first try.
- Automatic repairs stay within a safe, bounded set. Anything ambiguous stops
  and asks you.
- Nothing is sent over the network. There is no telemetry, no analytics, no
  automatic update.

---

## WHAT IS STILL UNFINISHED

Being straight with you about the pilot's edges:

- **Windows only.** Not tested on macOS or Linux.
- **Signed distribution is not done yet.** The package has a checksum so you can
  tell whether it changed, but the checksum is not digitally signed. Treat the
  checksum as "this is the same file I sent you", not "this file is
  authentically from the publisher".
- Restore-point history cannot detect the *newest* restore point being deleted.
- This pilot delivers instructions plus diagnostics. It does not yet install a
  full working assistant runtime.

If any of those block you, tell us — that is exactly the feedback this pilot
exists to collect.