# PILOT FEEDBACK — distribution phase

Two kinds of input, kept apart on purpose. User experience and engineering
measurement lead to different work.

---

## A. PILOT USER — please fill this part

Name (optional):
Date:
Windows version:

### A1. Installation experience
Did installing work first time? Where did you get stuck? Which step was unclear?

### A2. First-use experience
After installing, did you know what to do next without asking anyone? If not,
what were you looking for?

### A3. Diagnose
Was the `diagnose` output understandable? Quote any line you did not understand.

### A4. Repair
If a repair happened: was it clear what changed, and did the explanation tell
you enough? Did any repair make you uncomfortable?

### A5. Decision UI / being asked
If the tool ever asked you a question: did the question read clearly? Were the
options understandable? Did the recommended option stand out? If you cancelled,
did the tool behave sensibly afterwards?

### A6. Errors
Anything that failed? Paste the exact message rather than describing it.

### A7. Confusing language
Which words or phrases were unclear, bureaucratic, or alarming?

### A8. Unexpected behaviour
Anything that happened which you did not expect or agree to? This is important —
please write it even if it seemed minor.

### A9. Performance and friction
Anything noticeably slow, noisy, repetitive, or tedious?

### A10. What should change before a wider pilot?
Your honest view. This is the question we most want answered.

---

## B. ENGINEERING OBSERVATION — release engineer fills this in

### B1. What was verified mechanically before distribution

| area | evidence |
| --- | --- |
| release artifact precheck | 22/22 |
| clean clone + remote content | 22/22 |
| consumer install + smoke | 31/31 |
| package integrity | pilot package 24/24, real lifecycle 45/45 |
| snapshot chain (D-02) | 27/27 |
| regression | 443/443, 204/204, 71/71, 25/25, 14/14, 19/19, 14/14, 27/27 |

### B2. Findings raised by the distribution run

| # | finding | class | resolution |
| --- | --- | --- | --- |
| 1 | pre-release runtime fell back to a developer-machine absolute path | DISTRIBUTION ISSUE | fixed; shipped runtime now refuses to run without its own core folder; clean-clone check fails closed on any build-machine path |
| 2 | `core.autocrlf` would rewrite LF→CRLF on clone, invalidating every manifest hash | DISTRIBUTION ISSUE | fixed; `.gitattributes` `* -text`, byte-exactness asserted |
| 3 | pre-release remote ref had to be replaced | DISTRIBUTION ISSUE | recorded in `PRE-RELEASE-REF-RECORD.txt`; no consumers existed |
| 4 | consumer assertion expected the warning heading for an integrity break | EVIDENCE GAP | fixed; integrity breaks are errors reported under "Problems", now asserted correctly |

Findings 1 and 2 were **silent failure modes**: on a developer machine both
look like success. A pilot would have received a package whose hash verification
fails, or code from a path they never received.

### B3. Not observed / not claimed

- No hosted private repository exists yet (human blocker: credentials).
- No pilot user has been invited (human blocker: identity unknown).
- No interactive menu was exercised on a consumer machine; this payload ships
  doctrine and diagnostics, not a full assistant runtime.
- Cross-OS untested (by decision D-01).
- Esc-level cancel is not machine-exercised.

### B4. Trust events during this phase

`NONE`. No chain break occurred during distribution operations. The chain
break paths exercised were intentional, injected faults, and all failed closed.