# PILOT CHECKLIST - Global AI Workbench 1.5.0

Work top to bottom. Every box is something you can actually verify. If a box
cannot be ticked, write down what you saw instead of guessing - that is
valuable pilot feedback.

Legend: `[x]` done · `[!]` blocked or failed (write what happened)

---

## PRE-INSTALL

- [ ] Windows machine, PowerShell 5.1 or newer
- [ ] I am not using real secrets or production data for this trial
- [ ] I know installing puts files in my opencode config folder

## INSTALL

- [ ] Unzipped; both `doctrine\` and `wb-runtime\` present
- [ ] I ran ONE command with no arguments: `wb.ps1 install`
- [ ] Output said `INSTALL: INSTALLED` and then `DONE.`
- [ ] It said `verified 28 files against the manifest`
- [ ] It said `installed at: ...\.config\opencode`
- [ ] If it replaced any file of mine, it told me how many and where the backup is
- [ ] It did NOT create or change `opencode.jsonc`
- [ ] Running it a second time said `ALREADY_INSTALLED` and changed nothing

## POST-INSTALL

- [ ] `diagnose` prints a status line
- [ ] Status is `HEALTHY`
- [ ] Reported version is `1.5.0`
- [ ] `AGENTS.md`, `agents\`, `skills\` present in the config folder
- [ ] `skills\design-engine\` contains `DESIGN.md` and `SOUL.md`

## SMOKE

- [ ] `wb diagnose` explains things in plain language, no jargon dump
- [ ] `-Detail` adds the technical layer on request
- [ ] A decision that could be delegated was not interrupted by a menu
- [ ] A genuinely human decision would be raised for me, not guessed
- [ ] Reading `AGENTS.md` section "Human Context Gate" was clear to me

## REPAIR

- [ ] `repair` on a healthy install reports nothing to do
- [ ] A deliberately damaged file is restored
- [ ] A risky case is refused with `NEEDS_APPROVAL`, not silently changed
- [ ] A backup of the original file existed before the overwrite

## ROLLBACK

- [ ] `wb snapshot` creates a restore point
- [ ] `rollback` without `-Confirm` is refused
- [ ] `rollback -Confirm` restores the earlier state
- [ ] If restore-point history were edited by hand, rollback refuses (I tried this)

## UNINSTALL

- [ ] `uninstall` without `-Confirm` is refused
- [ ] `uninstall -Confirm` removes the pilot files
- [ ] A file I created nearby survived
- [ ] No unrelated file was deleted

## FEEDBACK

- [ ] `diagnose -Detail` output attached
- [ ] Confusing wording noted
- [ ] Anything unexpected noted, even if it seemed minor
- [ ] Anything that blocked you noted

---

## WHAT I FOUND (my notes, not the engineer's)

The engineer's evidence lives in `NEXT-RELEASE-REPORT.md`. This section is
yours. Write plainly; there is no wrong answer.

- The clearest thing about this experience was:
- The most confusing thing was:
- I expected the tool to decide more often, and it stopped me instead:
- I expected the tool to explain more, and it told me too much:
- A decision point I could not answer without guessing:
- One thing I would change before this goes to more people:
- I would (or would not) keep using this, because: