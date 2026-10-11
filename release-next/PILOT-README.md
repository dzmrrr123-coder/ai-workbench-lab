# Global AI Workbench 1.2.0 — Pilot

Thanks for trying this. This page is written for a first-time user. You do
not need to read anything else before you start.

---

## WHAT

Global AI Workbench is a set of written instructions ("doctrine") that makes an
AI coding assistant work consistently: how it plans, how it decides what needs
a human, how it checks its own work, and how it refuses to guess.

This pilot gives you those instructions, plus a small diagnostic tool so you
can check what is installed and ask for help when something is wrong.

It is **not** a product to depend on day to day yet. It is a pilot.

---

## WHY

Because an assistant that behaves consistently should not depend on which
person is asking. The point of this pilot is to find out whether the
instructions produce a calmer, clearer experience than what people get by
default — and whether a beginner can follow it without being an engineer
first.

---

## SUPPORTED ENVIRONMENT

- **Windows** is the only platform proven for this pilot.
- PowerShell 5.1 or newer (already included with Windows).
- Works fully offline. Nothing is sent anywhere.

---

## INSTALL

1. Unzip `wb-workbench-pilot-1.2.0.zip` into a folder you choose. You will see
   two folders:
   - `doctrine\` — the instructions that get installed.
   - `wb-runtime\` — the diagnostic tool. You run this; you do not install it.
2. Check the download is intact (optional but recommended):

   ```powershell
   Get-FileHash .\wb-workbench-pilot-1.2.0.zip -Algorithm SHA256
   ```

   Compare it with the number in `wb-workbench-pilot-1.2.0.zip.sha256`.
   `RELEASE-CHECKSUMS.txt` also lists a hash for every single file inside.
3. Install:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\wb-runtime\wb.ps1 install `
     -Source .\doctrine -Target "$env:LOCALAPPDATA\wb-pilot"
   ```

You should see `INSTALL: INSTALLED`.

If the tool refuses and tells you the `wb-runtime\core` folder is missing,
stop and report it. That means the download was damaged — do not work around it.

---

## FIRST CHECK

```powershell
powershell -ExecutionPolicy Bypass -File .\wb-runtime\wb.ps1 diagnose `
  -Target "$env:LOCALAPPDATA\wb-pilot" -Source .\doctrine
```

You want to see: `STATUS: HEALTHY`

Keep `-Source .\doctrine` in the command. Without it the tool compares your
install against its own built-in sample and warns about a version difference
that does not exist.

If you see `DEGRADED`, it still works but something needs attention.
If you see `BROKEN`, something is wrong.

---

## DIAGNOSE

`diagnose` explains problems in plain language and tells you what to do. It
never prints internal jargon unless you ask for it:

```powershell
... wb.ps1 diagnose -Target "<your folder>" -Source .\doctrine -Detail
```

If a problem exists, `diagnose` says either "Workbench can fix this safely" or
"needs your decision". Only the second kind needs you.

One thing worth knowing: if the tool finds a file it does not recognise, it will
**not** delete it. Something unfamiliar to the tool might be something you added
on purpose. That is why it appears under "Need your decision" rather than as a
warning to ignore.

---

## SAVE A RESTORE POINT

If you plan to experiment, save one first:

```powershell
... wb.ps1 snapshot -Target "<your folder>"
```

Instant and safe. It makes any later change reversible.

---

## REPAIR

```powershell
... wb.ps1 repair -Target "<your folder>" -Source .\doctrine
```

- Safe repairs happen automatically: a missing file, a file whose contents
  changed, a config file that stopped being readable. These are reversible and
  are backed up first.
- Risky repairs **stop and ask**. You will see `NEEDS_APPROVAL` and an
  explanation. Nothing risky happens without you.

---

## ROLLBACK

If a repair made things worse, go back to an earlier verified state:

```powershell
... wb.ps1 rollback -Target "<your folder>" -Confirm
```

Every change made before an update is saved as a restore point, and each
restore point is linked to the one before it. If that history looks like it was
edited by hand, rollback **refuses to run** — it will not silently restore onto
something tampered with. Send that message to support instead of forcing it.

---

## UNINSTALL

```powershell
... wb.ps1 uninstall -Target "<your folder>" -Confirm
```

Removes only the pilot's own files. **Your own project files are never touched.**

---

## FEEDBACK

The most useful thing you can send is the output of one command:

```powershell
... wb.ps1 diagnose -Target "<your folder>" -Source .\doctrine -Detail
```

Then tell us: what were you trying to do, what you expected, and what actually
happened. "Please paste the diagnose output" saves both of us a long
back-and-forth.

---

## SAFETY — PLEASE READ

- This is a **pilot, not production**. Do not depend on it for work that
  matters.
- **Do not use real secrets** (passwords, API keys, production credentials)
  while testing this.
- Prefer a disposable or non-critical workspace for your first try.
- Automatic repairs stay within a safe, bounded set. Anything ambiguous stops
  and asks you.
- Nothing is sent over the network. No telemetry, no analytics, no automatic
  update.

---

## WHAT IS STILL UNFINISHED

Being straight with you about the pilot's edges:

- **Windows only.** Not tested on macOS or Linux.
- **The download is not digitally signed.** The checksum tells you the file is
  the same one we sent; it does not prove who published it. Access to the
  private repository is the only such control, which is why it stays private.
- Deleting the newest restore point cannot be told apart from normal cleanup.
- This pilot delivers instructions plus diagnostics. It does not yet install a
  full working assistant runtime.

If any of those block you, tell us — that is exactly what this pilot is for.