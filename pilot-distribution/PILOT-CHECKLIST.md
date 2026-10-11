# PILOT CHECKLIST (distribution phase)

Two parts: what we already proved, and what only the real pilot can tick.

Legend: `[x]` verified by evidence · `[ ]` requires a real pilot machine

---

## PART 1 — PROVED BY THE DISTRIBUTION RUN (evidence on file)

- [x] Release artifact prechecked before publishing — 22/22
- [x] Archive checksum matches the recorded release artifact
- [x] No secrets, `.env`, keys, credentials, logs, lockfiles, or harness files
- [x] `doctrine/` (installable) contains no executable content
- [x] Runtime layout intact after packaging and after cloning
- [x] No build-machine absolute path in any shipped script
- [x] Shipped runtime refuses to run if its `core` folder is missing
- [x] One clean release commit; working tree clean
- [x] Annotated tag `v1.1.0` peels to the release commit; remote refs agree
- [x] Remote content verified from a **fresh clone**, not from push success — 22/22
- [x] Byte-exact checkout (`.gitattributes`); no line-ending rewrite
- [x] Consumer install from the clean clone — 31/31
- [x] `diagnose` → `HEALTHY`, result-first, plain language; `-Detail` adds depth
- [x] Safe repair restored a damaged file, byte-identical
- [x] Unknown file routed to "Need your decision", not "can wait"
- [x] Rollback refuses without `-Confirm`
- [x] **Rollback fails closed on a broken chain**; allowed again after an honest restore
- [x] Chain break reported as `BROKEN` + needs your decision, in plain language
- [x] Uninstall refuses without `-Confirm`, then completes; user file preserved
- [x] Global `AGENTS.md`, `opencode.jsonc`, orchestrator byte-identical
- [x] No global registration, install artifact, or pilot install created
- [x] Disposable targets cleaned up; 0 pilot temp dirs remain

## PART 2 — REQUIRES A REAL PILOT USER

- [ ] Hosted **private** repository created and visibility confirmed PRIVATE
- [ ] Pilot named and invited with read-only access only
- [ ] Pilot clones the repository themselves
- [ ] Pilot verifies the checksum and it matches
- [ ] Pilot installs without hand-copying files
- [ ] Pilot runs `diagnose` and sees `HEALTHY`
- [ ] Pilot reports whether the output was understandable in plain language
- [ ] Pilot creates a restore point before experimenting
- [ ] Pilot tries a rollback and confirms the wording made sense
- [ ] Pilot uninstalls and confirms their own files survived
- [ ] Pilot submits `PILOT-FEEDBACK.md`

## PART 3 — PILOT SAFETY REMINDERS

- Pilot is not production. Do not depend on it for important work.
- Do not use real secrets or production data during the trial.
- Prefer a disposable or non-critical workspace for the first attempt.
- Destructive operations stay bounded; `rollback` and `uninstall` require `-Confirm`.
- If the checksum does not match, **do not install** — report the two hashes.
- If the tool says "needs your decision", do not force it. That is the tool
  behaving correctly.