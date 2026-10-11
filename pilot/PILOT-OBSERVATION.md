# PILOT OBSERVATION PACKAGE

What we watch while the pilot runs, and how findings get recorded. This is
observation only — nothing here collects data from your machine or sends
anything anywhere.

## 1. What "active observation" means in this pilot

This pilot has **no telemetry**. Observation consists of:

- the output of commands **you** run (`diagnose`, `repair`, `rollback`);
- what you choose to write in `PILOT-FEEDBACK.md`;
- any trust event we detect in our own test runs.

We do not watch your machine. We only see what you send us.

## 2. Status states used in this pilot

| state | meaning |
| --- | --- |
| `PACKAGE_READY` | built, verified, checksum recorded |
| `DISTRIBUTION_READY` | a channel is chosen and the channel artifact is prepared |
| `DISTRIBUTED` | the package actually reached a pilot machine |
| `INSTALLED` | installed on a pilot machine, manifest written |
| `PILOT_VERIFIED` | install + diagnose + rollback chain all confirmed |
| `PILOT_ACTIVE` | a real user is using it and feedback is being collected |
| `PILOT_BLOCKED` | waiting on a human decision or external access |
| `PILOT_FAILED` | something genuinely broke |

A later state is never claimed without evidence for it.

## 3. Events we record

### TRUST EVENT

Raised whenever a restore-point chain check fails during pilot operation.

Required recording:

- when: date/time
- which operation: `diagnose` / `rollback` / `repair`
- what the tool said (exact message)
- what we did next
- classification: expected behavior (fail-closed working) or bug

**Fail-closed is the desired behavior.** A chain break must result in:

1. `rollback` refusing to run;
2. `diagnose` reporting it as a problem needing your decision;
3. `repair` **not** silently "fixing" history.

If a chain break ever results in a successful silent rollback, that is a
critical pilot finding.

### Ordinary findings

Anything confusing, failing, or surprising goes in `PILOT-FEEDBACK.md` with a
classification from the list in Part 3 of that file.

## 4. Snapshot trust during this pilot

The chain is implemented and tested. We are **not** introducing signing, an
external trust anchor, or certificates during the pilot — that would be an
undeclared change to the trust model.

So during the pilot we observe the existing chain behavior only:

- no chain break observed in test runs: `NONE`;
- chain break observed and correctly fail-closed: `TRUST EVENT - CONTAINED`;
- chain break with silent rollback: `TRUST EVENT - CRITICAL`.

## 5. What we will not silently change

If the pilot appears to require any of these, we stop and classify rather than
change it:

- the developer machine's global configuration;
- the permission model;
- the auto-repair authority set (X4);
- the gate that decides what needs a human;
- anything that would send data outward.