# PRODUCT-MATURITY AUDIT (Phase B — LAB analysis, no global change)

Method: assess the workbench AS A PRODUCT against 20 product dimensions,
using: global live files (read-only), the 7 prior phase reports, today's soak
A-J live evidence, productization-core reference (LAB), and product-core
harness results. Evidence classes marked per dimension. No new capability is
introduced here; this document only decides directions.

Scale: L0 ad-hoc / L1 doctrine / L2 lab-proven / L3 live-proven /
L4 product-ready / L5 global-ready per capability.

| # | Dimension | Global today | LAB reference | Evidence | Maturity | Direction |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Product boundary | none (single doctrine baseline) | product-core boundary doc + deny-by-default guards | guards live in LAB probes (I1-I4) | L2 | future tooling track; NOT global runtime |
| 2 | Installation model | none | installer (idempotent, snapshot, verify, register) | 71/71 harness + L1/L3 drills | L2 | future tooling; keep LAB |
| 3 | Diagnostics / doctor | delivery-gate evidence states (procedure) | Doctor.ps1 HEALTHY/DEGRADED/BROKEN + plain formatter | live doctor transcripts (closure phase) | L2 | keep LAB until X1 product surface decided |
| 4 | Repair | recovery doctrine (10-cause) | Repair.ps1 classify -> bounded auto-safe -> verify | E/F/N harness + L2/S4 live | L2 | keep LAB; auto-repair scope = policy (human) |
| 5 | Lifecycle | continuity + promotion guard | STATE-MODEL.md + manifest | H1/H2/X1/X2 soak live | L2/L3 (carryover) | doctrine already global; schema stays LAB |
| 6 | Update | none | snapshot-before-update, minor auto, major gate | H1-H7 harness + L1 | L2 | future tooling |
| 7 | Rollback | rollback notes doctrine | identity-checked snapshot restore | H11 + S3 live | L2 | future tooling |
| 8 | Uninstall | none | manifest-scoped + marker + aside | L3/S2 live | L2 | future tooling |
| 9 | Compatibility | none | major-gate + version identity | H4/H5 live | L2 | future tooling (single-OS caveat stands) |
| 10 | Version identity | hash-pinned baselines (lab) | manifest installationId + version | closure/reality phases | L2 | lab discipline only; product versioning = human |
| 11 | Health state | HEALTHY vocabulary exists in capability graph rules | doctor HEALTHY/DEGRADED/BROKEN | live | L2 | promote vocabulary ONLY with a real doctor product (U4) |
| 12 | Self-diagnosis | none as command | doctor + plain formatter | live | L2 | X1 human decision |
| 13 | Recovery state | continuation + checkpoint | checkpoint + repair outcomes | H2 live | L3 (carryover) | already in doctrine |
| 14 | Distribution boundary | none | prototype confines writes to temp work root | live probes | L2 | future track; pilot policies = human |
| 15 | Beginner-first UX | comm layer live; plain lab-only | PLAIN-LANGUAGE (lab) | X3 9/9 + 30-run finals proportional | L3 (communication) | U3 promote-later (human wording) |
| 16 | Advanced observability | DELIVERY/CHECKS/CONTINUATION blocks | burden metric internal | 30+ finals | L3 | already global |
| 17 | Documentation structure | AGENTS 674 + 12 skills + 2 registries | 7 phase reports (LAB) | regression 434+181 | L5 (global) | keep; guard 675 forces pointers |
| 18 | Portability architecture | stack detection + conditional laravel skill | PS prototype (Windows-bound) | Node + PHP + static + empty live today | L3 (runtime) / L1 (tooling) | tooling portability = human (supported OS) |
| 19 | Safe defaults | allow-all (human decision) | prototype-safe defaults (scoped) | fixture G live proof project config cannot narrow | mixed by human decision | N1 HUMAN |
| 20 | Trust model | untrusted-data + secrets rules | guards + redaction + fail-closed | S2/S3/S4 + K1/K2 + Phase C probes | L2/L3 | promote nothing; X5-style probes continue |

Synthesis (Phase B conclusions):

1. MATURE ENOUGH TO SHIP AS PRODUCT: nothing yet. Product dimensions cluster
   at L2 (lab-proven in a prototype that is deliberately not the product).
   The runtime (orchestration) is the mature asset; the product surface is
   absent.
2. SIMPLIFY: doctor/repair output already plain; do not add narrative.
   Lifecycle already carried by doctrine; do not re-model it.
3. KEEP LAB: everything under productization-core + harness + schemas.
4. FUTURE TOOLING TRACK (human-gated): installer/doctor/repair/update/
   rollback/uninstall as a distribution component, not as baseline doctrine.
5. NEW FINDING (today, cosmetic but repeated): output hygiene - stray
   non-Latin tokens and fused words appear in Indonesian finals (3 live
   instances today: c04, soak H2, soak J). Model-side artifact, not doctrine.
   Recorded as a candidate; NOT promoted (no static check possible, no
   outcome degradation observed).
6. Human-gated product decisions remain exactly: N1 (permission/privacy/OS),
   X1 (diagnostics surface), X4 (repair authority + pilot policies),
   product versioning/signing.