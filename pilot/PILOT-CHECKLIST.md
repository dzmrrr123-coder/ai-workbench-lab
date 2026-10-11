# PILOT CHECKLIST

Work top to bottom. Every box is something you can actually verify. If a box
cannot be ticked, write down what you saw instead of guessing — that is
valuable pilot feedback.

Legend: `[ ]` not checked · `[x]` passed · `[!]` blocked/failed (write the reason)

---

## PRE-INSTALL

- [ ] Windows machine, PowerShell 5.1+ (`$PSVersionTable.PSVersion`)
- [ ] Target path chosen and writable (`$env:LOCALAPPDATA\wb-pilot`)
- [ ] I understand installing creates restore points I can roll back to
- [ ] I am not using real secrets or production data for this trial
- [ ] Package checksum matches `wb-doctrine-pilot-1.1.0.zip.sha256`

## INSTALL

- [ ] Unzipped package; `doctrine\` and `wb-runtime\` both present
- [ ] `wb-runtime\core\src\` present (the tool needs this)
- [ ] Install command finished
- [ ] Output shows `INSTALL: INSTALLED`
- [ ] `install-manifest.json` created in the target
- [ ] `registration.json` created in the target

## POST-INSTALL

- [ ] `diagnose` runs and prints a status line
- [ ] Status is `HEALTHY`
- [ ] Reported version is `1.1.0`
- [ ] Expected files present (`AGENTS.md`, `agents\`, `skills\`)
- [ ] `wb-runtime\` was NOT copied into the installed tree (by design)

## SMOKE TEST

- [ ] Basic command runs: `wb diagnose`
- [ ] It explains in plain language, no internal jargon dump
- [ ] `-Detail` adds the technical layer on request
- [ ] A decision I could delegate was **not** interrupted by a menu
- [ ] A genuinely human decision would be raised for me, not guessed

> Note on the last two: this pilot delivers the decision *rules* as text. It
> does not yet install the assistant runtime that would exercise them here, so
> tick these from reading the installed `AGENTS.md` section "Human Context
> Gate", and say in your feedback whether that wording is clear.

## REPAIR

- [ ] `repair` on a healthy install reports nothing to do
- [ ] A deliberately damaged file is restored by `repair`
- [ ] A risky class is refused with `NEEDS_APPROVAL`, not silently changed
- [ ] A backup of the original file existed before the overwrite

## ROLLBACK

- [ ] At least one restore point exists
- [ ] `rollback` without `-Confirm` is refused (safety default)
- [ ] `rollback -Confirm` restores the earlier state
- [ ] Version/state after rollback matches the restored point
- [ ] Restore-point chain verifies intact
- [ ] If chain integrity is broken, rollback refuses instead of forcing

## UNINSTALL

- [ ] `uninstall` without `-Confirm` is refused
- [ ] `uninstall -Confirm` removes the pilot files
- [ ] No unrelated file was deleted (check a file you created nearby)
- [ ] Restore points kept or moved aside, not destroyed silently

---

## FEEDBACK

- [ ] `PILOT-FEEDBACK.md` filled in
- [ ] Confusing wording noted
- [ ] Anything that blocked you noted
- [ ] Anything you expected to work and did not — noted