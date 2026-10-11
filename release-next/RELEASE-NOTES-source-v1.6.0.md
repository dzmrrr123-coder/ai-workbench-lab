# Global AI Workbench 1.6.0 - RELEASE NOTES

Shipped 2026-10-04. Upgrades from 1.5.0.

---

## 1. Six skills existed but never shipped

1.5.0 shipped 12 skills. The global workbench had 18. The six missing ones are
the `antislop` family:

```
antislop            antislop-code        antislop-copywriting
antislop-human      antislop-layoutmobile antislop-ui
```

They were present on disk and registered nowhere, so nothing noticed: the
capability registry listed `anti-slop` (the old, separate skill) and no check
ever asked the filesystem what was actually there.

1.6.0 ships all 18.

## 2. The capability registry now reports when it was checked

The registry's own rule says an `AVAILABLE` entry with no observation date is
`UNVERIFIED` - a cache is not an oracle. That rule was printed on every run and
evaluated by nothing: 25 of 32 `AVAILABLE` entries carried no date at all, and
the rule meant to catch it did not mention the field that would have caught it.

Every `AVAILABLE` entry now carries a real `lastObserved`, dated only where the
observation actually happened. Entries probed on 2026-10-04:

- the seven agent directories, read from disk
- every skill directory, read from disk
- `shell` and `filesystem`, exercised during this session
- `context7`, resolved `/microsoft/playwright` for a live query
- `playwright-browser`, ran `page.goto` and read back the snapshot
- `browser-native`, exercised through the same call (it depends on playwright)
- `visual-analysis`, read an actual screenshot and reported its contents

Undated `AVAILABLE` entries: **0**. Registry warnings: **25 -> 0**.

## 3. The registry now notices skills it has never heard of

A new check asks the filesystem directly: *is every skill directory registered?*
It caught the six above on first run, and it caught a probe directory planted
for the purpose (`unregistered: _tmp-unregistered-probe`, exit 1). It does not
maintain a list of expected skills, so a future addition cannot hide.

Registry size: **29 -> 35 entries**.

## 4. 1.5.0 is frozen, not rebuilt

1.5.0 shipped to the pilot and is no longer rebuilt from the current global.
It stays on disk byte-for-byte as the artifact the pilot holds. 1.6.0 is a new
payload directory; it does not overwrite 1.5.0.

---

## Verification

| Check | Result |
| --- | --- |
| truthfulness | 87 passed, 0 failed, 0 warnings |
| workbench gate | 16/16 green |
| evidence | 37 passed, 0 failed, 0 not-verified |
| payload 1.5.0 | unchanged (tree SHA256 `31AD5BA4...ACD9DE`) |
