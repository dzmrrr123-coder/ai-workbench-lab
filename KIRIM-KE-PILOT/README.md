# Global AI Workbench 1.5.0 - Pilot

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
default - and whether a beginner can follow it without being an engineer
first.

---

## SUPPORTED ENVIRONMENT

- **Windows** is the only platform proven for this pilot.
- PowerShell 5.1 or newer (already included with Windows).
- Works fully offline. Nothing is sent anywhere.

---

## INSTALL - two steps

1. Unzip `wb-workbench-pilot-1.5.0.zip` into a folder you choose. You will see
   two folders:
   - `doctrine\` - the instructions that get installed.
   - `wb-runtime\` - the diagnostic tool. You run this; you do not install it.
2. Open a terminal **inside that folder** (right-click empty space → *Open in
   Terminal*), and run exactly one line:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\wb-runtime\wb.ps1 install
   ```

You should see `INSTALL: INSTALLED` and then `DONE.` That single command
verifies the download, installs the files, and activates them.

Then close and reopen opencode - it reads its instructions at startup.

You do not need to check the hash by hand. The install command verifies all 28
files against the shipped manifest and **refuses to install anything** if the
download was damaged.

`wb-workbench-pilot-1.5.0.zip.sha256` is still provided if you want to check
the transfer yourself before starting.

### What the single command does

- Verifies every file in the package against the manifest. A damaged download
  stops the install instead of producing a half-working setup.
- Installs into `C:\Users\<you>\.config\opencode` - the folder opencode
  actually reads, so the result is live immediately.
- Backs up any file of yours that it replaces, and tells you how many and where.
- Never touches `opencode.jsonc`, and does not ship one.

Running it twice is safe: the second run reports `ALREADY_INSTALLED` and changes
nothing.

If you would rather only look without activating, add a target:

```powershell
powershell -ExecutionPolicy Bypass -File .\wb-runtime\wb.ps1 install `
  -Target "$env:LOCALAPPDATA\wb-pilot"
```

---

## FIRST CHECK

```powershell
powershell -ExecutionPolicy Bypass -File .\wb-runtime\wb.ps1 diagnose
```

You want to see: `STATUS: HEALTHY`

No arguments needed - `diagnose` looks at the same place `install` wrote to.
If you installed to a custom target, pass `-Target "<your folder>"`.

If you see `DEGRADED`, it still works but something needs attention.
If you see `BROKEN`, something is wrong.

---

## DIAGNOSE

`diagnose` explains problems in plain language and tells you what to do. It
never prints internal jargon unless you ask for it:

```powershell
powershell -ExecutionPolicy Bypass -File .\wb-runtime\wb.ps1 diagnose -Detail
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
powershell -ExecutionPolicy Bypass -File .\wb-runtime\wb.ps1 snapshot
```

Instant and safe. It makes any later change reversible.

---

## REPAIR

```powershell
powershell -ExecutionPolicy Bypass -File .\wb-runtime\wb.ps1 repair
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
powershell -ExecutionPolicy Bypass -File .\wb-runtime\wb.ps1 rollback -Confirm
```

Every change made before an update is saved as a restore point, and each
restore point is linked to the one before it. If that history looks like it was
edited by hand, rollback **refuses to run** - it will not silently restore onto
something tampered with. Send that message to support instead of forcing it.

---

## UNINSTALL

```powershell
powershell -ExecutionPolicy Bypass -File .\wb-runtime\wb.ps1 uninstall -Confirm
```

Removes only the pilot's own files. **Your own project files are never touched.**

---

## FEEDBACK

The most useful thing you can send is the output of one command:

```powershell
powershell -ExecutionPolicy Bypass -File .\wb-runtime\wb.ps1 diagnose -Detail
```

Then tell us: what were you trying to do, what you expected, and what actually
happened. "Please paste the diagnose output" saves both of us a long
back-and-forth.

---

## SAFETY - PLEASE READ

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

If any of those block you, tell us - that is exactly what this pilot is for.