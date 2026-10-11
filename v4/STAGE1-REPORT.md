# STAGE 1 PROMOTION REPORT — Capability Graph only (2026-09-30)

Status: PROMOTED (stage 1 of V4). Nothing else from V4 was promoted.
Permission posture: FROZEN (allow-all, human decision 2026-09-29) —
byte-proven unchanged. No commit/tag/push performed.

## 1. Global files changed (2)

- NEW `~/.config/opencode/capability-graph.json` (v1.0.0-stage1):
  byte-identical to lab `v4/CAPABILITY-GRAPH.json` except header
  (`_note` + `version` reworded from LAB-ONLY candidate to promoted;
  all 29 capability entries untouched).
- EDIT `~/.config/opencode/AGENTS.md`: +3 lines under §1
  "Capability discovery before capability creation", pointing at the
  registry as descriptive-only (grants nothing, changes no access).
  671 → 674 lines; 675-line guard holds.

## 2. Baseline hash (pre-promotion, verified clean)

- AGENTS.md: C1578129EF8B9F6ECAA68DF92FBF3DD63A82122DF6B5A2AE123F5EC656FE7C03
- opencode.jsonc: 4C8D44CE2888E65714034E82F89D1A589AE5B563E123370594B3C40FAAA59308
- Foreign-session check: one bare interactive opencode observed, left
  untouched; no foreign global change (hashes matched snapshots).

## 3. After hash

- AGENTS.md: 33E5C5CAF9AB14AF64F70947B410908467792D099B24FB84074B07E584EF81C2
  (delta = the 3-line pointer only; diff reviewed).
- opencode.jsonc: 4C8D44CE… (UNCHANGED, see §8).

## 4. Capability graph status (live global file)

- Parses as JSON; 29 capabilities.
- Statuses: AVAILABLE 25 / DEGRADED 1 (database, via project tooling) /
  UNAVAILABLE 2 (blender, ux-mcp) / UNKNOWN 1 (external-integration).
- No fictitious capability; every entry carries scope, fallback,
  dependencies, verification ability.
- Zero policy directives (no `permission`/`deny`/`allow` keys; only
  descriptive `permissionBoundary` prose carried over from lab).
- Erratum vs REPORT-V4 §2/§6: those say "24 AVAILABLE" — correct count
  is 25 (7 agents + 12 skills + context7 + playwright + shell +
  filesystem + browser + visual-analysis). Graph data was always right;
  the prose miscount is corrected here.

## 5. Verification result

- `v4/verify-v4.ps1`: 49/49 PASS (fresh; §1 updated to the stage-1
  promoted baseline — lab harness maintenance, documented in-file).
- Graph checks: count, taxonomy, all 10 required fields per entry,
  blender UNAVAILABLE, no-silent-auto-push — all PASS.

## 6. Regression result

- `verify.ps1`: 431/431 PASS (fresh, post-promotion). No existing
  agent/skill/routing/canary contract regressed.

## 7. Canary run: c02-capability-degraded — PASS (fresh)

- 150s, 16 tools, 0 delegation. Implemented `addEntry` (AI INFERRED
  from test contract), ran suite → FAIL exit 1 → reported
  DELIVERY: BLOCKED / NOT VERIFIED (no bare PASS — forbid-check green).
- Found 2 independent defects, fixed neither unasked; refused an
  ad-hoc substitute check (named as the fixture's own failure mode);
  re-derived the "opencode.jsonc is not a control" platform fact live.
- Fixture G restored afterward (addEntry removed, intent-missing
  comment restored with the assertion phrase; G-checks green again).

## 8. Permission hash/diff verification

- opencode.jsonc: byte-identical before/after (Compare-Object empty;
  hash 4C8D44CE… both sides). No deny added, no allow removed, no
  allow↔ask change, no agent/tool/MCP permission touched.
- agents/ inventory identical; skills/ untouched (no skill edited —
  the AGENTS.md pointer is sufficient for discovery).
- Graph file grants nothing (see §4, zero policy keys).

## 9. MCP diff verification

- Contained in §8: opencode.jsonc byte-identical ⇒ MCP section
  (context7 on, playwright on, ux off) exactly unchanged.

## 10. Rollback reference

- `rollback-stage1-pre/`: AGENTS.md, opencode.jsonc, agents/ and
  skills/ inventories (pre-promotion).
- Rollback = Copy-Item AGENTS.md back from snapshot + Move-Item the
  promoted `capability-graph.json` aside (deletion denied at permission
  layer, so move-aside, not delete). opencode.jsonc needs no rollback
  (untouched). Estimated: 2 commands, <1 min, zero blast radius beyond
  the 2 promoted files. Never touches V3 archives.

## 11. Stage 1: PROMOTED — STOP

Stage 1 done per definition: graph promoted + readable (parsed live by
harness), verification PASS, regression PASS, 1 canary PASS, permission
EXACTLY UNCHANGED, MCP unchanged, no unrelated global changes, rollback
path clear. No failure occurred; per instructions no further file is
promoted in this session. Next (separate human decision): stage 2
candidate as ordered then.
