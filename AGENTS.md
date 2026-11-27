# Project AGENTS.md — AI Workbench Lab

Extends the global workbench rules (`~/.config/opencode/AGENTS.md`).
**Precedence:** this file wins over global when rules conflict (global §2).

---

## 1. Vague Prompt Protocol (VPP)

**Trigger:** a non-trivial feature/screen/system asked without a PRD, a recorded direction
(`DESIGN-DIRECTION.md`, `UI-DESIGN.md`), or explicit constraints (stack, scope, users,
acceptance criteria). Examples: "buatkan landing page restoran", "bikin dashboard admin",
"tambahkan authentication", "buat sistem parkir".

*Operational detail of this section also lives in the global `vpp` skill (cross-link, not a
copy): this section remains the binding rule layer; the skill is the generic choreography.*
Promotion record: `promotion-review/VPP-PROMOTION-PROPOSAL.md`.

### 1.1 Master flow (mandatory sequence + refine/gate routing — one diagram, no duplication)

```text
₀ thin prompt ─▶ ₁ DETECT → ₂ CLASSIFY → ₃ DISCOVER → ₄ RECOMMEND → ₅ CONFIRM → ₆ PLAN → ₇ DESIGN SYSTEM → ₈ BUILD
```

| Step | Action | Output |
|---|---|---|
| ₁ DETECT | Recognize a thin prompt (≤ 1 sentence, no linked doc, no context ref) → flag `VPP: ACTIVE` | — |
| ₂ CLASSIFY | New surface (never built) or extension of existing? — via `project-discovery` | `NEW SURFACE` \| `EXTEND EXISTING` |
| ₃ DISCOVER | Read repo: `PRD.md`, `UI-DESIGN.md`, `DATA-MODEL.md`, `AGENTS.md`, stack config | discovery report |
| ₄ RECOMMEND | ONE compact block: stack, page set, smallest complete slice, open human decisions, assumptions, effort line (§1.10.3) | recommendation block |
| ₅ CONFIRM | Ask ONLY the `HUMAN REQUIRED` items — batched via `question` tool, then readback one line (§3) | answers → recorded `ACCEPTED` |
| ₆ PLAN | `PLAN.md` at the maturity bar (global §5 build sequence): goal, checkable acceptance, scope and non-goals, surfaces, data, states, risks with their checks, build order, evidence plan — template `$env:USERPROFILE\.config\opencode\templates\documents\PLAN.template.md`, checked by `$env:USERPROFILE\.config\opencode\scripts\plan-check.ps1` | plan stated in 3–5 lines, then continue; stop only on a `HUMAN REQUIRED` decision inside it |
| ₇ DESIGN SYSTEM | reference hunt → `DESIGN-RECOMMENDATION.md` (the one or two directions that fit, each with `Improves on:`, one `RECOMMENDED`) → human `ACCEPTED C-0N` → `DESIGN-DIRECTION.md` naming its plan, `PAGES.md` for a multi-page product (always, not only when large — a multi-page product ships its pages), then the canvas draws the accepted candidate, audited by `design-judge` (zero defects, and ≥ 7.0/10 before the human is asked), then the screen shown for `APPROVED` (§2) | recommendation with a human pick on record; direction recorded; screen `APPROVED`, or `REVISE` back to the canvas |
| ₈ BUILD | The slice the plan ordered, each step to a working state — a stub is parked, never shipped; verified against the plan's acceptance | code + updated context docs |

CONFIRM forks on the human's state; PLAN and the design system close into BUILD, which closes through the gates:

```text
CONFIRM fork:  answered → PLAN → REFERENCE-HUNT → 5 CANDIDATES → human ACCEPTED C-0N
               → DESIGN-DIRECTION → CANVAS → BUILD
               blank / "you decide" / "kehabisan ide" → Zero-Answer Mode (§1.4)
REFINE fork:   named change ("ubah X jadi Y") → do it, no questions
               "bingung / you decide" again → §1.4 (2–3 throwaway variants)
               "kurang ... gatau kurang apa" → Reaction Diagnostics (§1.5)
FINAL GATE (§1.6): prove function first → THEIR phone → one explicit "final? (ya → ACCEPTED)"
REALITY (§1.8): LAUNCH-CHECKLIST.md — RUMAH · ALAMAT (cost = HUMAN) · KONTEN · NYALA
DELIVERY: one gate status with fresh evidence (§5)
```

### 1.2 Decision classification (extends global §4.2)

For vague prompts, classification shifts toward `HUMAN REQUIRED` for identity/business calls:

| Decision | Default class | Why |
|---|---|---|
| Product scope / target users / core value prop | `HUMAN REQUIRED` | only the human knows the business |
| Visual identity (colors, fonts, brand personality) | `HUMAN REQUIRED` | permanent project identity (global §4.5) |
| Data-model entities with business meaning | `HUMAN REQUIRED` | ownership, retention, lifecycle |
| Security / privacy posture | `HUMAN REQUIRED` | trust boundary |
| Stack choice (no existing code) | `AI RECOMMENDED` | reversible, convention-driven |
| Page set + smallest complete slice | `AI RECOMMENDED` | structural judgment; scope shrinks, structure is completed |
| Technical defaults (naming, structure, libs) | `AI INFERRED` | follow existing conventions |

Never invent product scope, business rules, or visual identity for a vague prompt — draft as
`PROPOSED`, confirm before it becomes the project's identity.

### 1.3 Bootstrap mode enforcement (extends global §4.7)

When discovery finds no substantive code/config/context docs (empty or idea-only repo):

1. Verdict = `DISCOVERY NEEDED` → `HUMAN REQUIRED` (never `READY`).
2. Produce ONE review packet: stack recommendation + page set + smallest complete slice + 3–5 batched
   `HUMAN REQUIRED` questions + draft `PRD.md` / `AGENTS.md` / `DESIGN-DIRECTION.md` all `PROPOSED`.
3. **Stop.** No scaffold, no dependency install, no feature code until the human confirms.
4. One pass = one review packet — not a scaffold, not a first feature.

### 1.4 Zero-Answer Mode (the human has no ideas either)

**Trigger:** "I don't know", "you decide", "surprise me", "kehabisan ide", "bingung", a vague
shrug, or an empty comeback after one question round. **Rule: the questionnaire failed —
stop asking, start showing.**

| Situation | Wrong (blocked) | Right (Zero-Answer Mode) |
|---|---|---|
| Visual style unknown | ask "what style do you want?" | show 2–3 **concrete direction screens** (one real screen each, not moodboard text) → human points |
| Content unknown (name, menu, contact) | ask "what's your restaurant name?" | build with theme-fitting placeholder; ALL swappable text/data lives in **one content file** |
| Scope unknown | ask "what features do you need?" | propose the smallest COMPLETE slice **as a working draft** — every page and feature the one action needs, each built to a working state, never a stub — expand on reaction |
| Human stays blank | re-ask the same questions | build the reversible draft, show it rendered, ask ONE reaction question: "which part is off?" |

Rules:

1. **Show, don't interrogate** — people cannot describe taste in the abstract; they react to a
   screen (matches global §9: choosing between shown directions is a decision, not a questionnaire).
2. **One content file** — name, menu, prices, phone, colors, fonts in one clearly-labeled file
   (`content.js`/`content.json`), so swapping real data never touches layout code.
3. **Reversible drafts** — each shown option is a throwaway variant (A/B/C paths or feature-flag);
   never merge until the human reacts and picks.
4. **One reaction question, not a new questionnaire** — present → "what's closest/wrong?" →
   refine; never loop back into the full question set.
5. **Record honestly** — a direction the human picked/confirmed becomes `ACCEPTED`; ignored
   options stay `PROPOSED`; anything unconfirmed is never claimed as a decision.
6. **Placeholders must look real** — plausible theme-fitting content (image-sourcing skill for
   photos), marked `PLACEHOLDER: replace with real data` in the content file; never lorem ipsum.

### 1.5 Reaction Diagnostics ("kurang tapi gatau kurang apa")

**Trigger:** the human says it feels off/incomplete/ugly/"kurang" **without naming what** —
after the direction was picked and the build rendered. **Rule: a vague feeling is still data —
diagnose by elimination; never respond with an open-ended "what's wrong?"**

The four layers (diagnose cheapest first):

| Layer | Symptom | Probe |
|---|---|---|
| **Content** — missing info | "kayak ada yang kurang nongol" | if a visitor leaves after 10s, what 2–3 things MUST they know — are they all on screen? |
| **Hierarchy** — the eye lands wrong | "kagak enak dilihat" | what did you notice FIRST — is that what you most want noticed first? |
| **Identity** — doesn't feel like *their* place | "kayak punya orang lain / template" | which part would you proudly screenshot — which part would you hide? |
| **Density/noise** — too much or too fake | "ramai tapi gak jelas" | if you must DELETE one section right now, which goes first? |

Diff test: after triage names a suspect, change that ONE thing as a single-variable A/B variant
next to the current version — "which one?" — one variable per round, so the improvement is
attributable; never batch five changes and ask what improved.

Intake rules:

1. Never an open-ended free-form question, never "just taste" — vague dissatisfaction is
   diagnosable.
2. Map the reaction to the four layers; read back the diagnosis in one sentence the human can
   confirm: "jadi yang kurang itu X, bukan Y — betul?"
3. The fix edits `DESIGN-DIRECTION.md` (the direction is wrong/incomplete), never a silent
   rewrite of the surface; record the accepted diagnosis, then rebuild.
4. Closure = re-run the failed probe and it passes — not "looks better to me".
5. Three rounds all reading "Identity" and still wrong → the identity choice itself is the
   problem: re-open direction selection with 2–3 new concrete options. Known loop, not a failure.
6. **Flip-flop breaker:** two consecutive A/B rounds picking opposite variants (A, then B) means
   the A/B difference is not where the dissatisfaction lives — stop diffing, return to triage.
   A valid negative, not noise.

### 1.6 Vibe ≠ Function (praise is not proof)

**Trigger:** positive reaction — "bagus", "keren", "puas" — or the refine loop closes.
**Rule: a feeling can accept the DIRECTION; it can never certify FUNCTION.** Non-technical
humans cannot verify function, so the verification burden is mine, every time.

1. Prove it myself, said in plain words —
   - the project builds with zero errors;
   - the main CTA actually does something (opens WhatsApp / submits / scrolls) — clicked and observed, never assumed;
   - the page renders correctly at phone width (~390px), not only on a desktop monitor;
   - every external link goes somewhere real (no `#`, no dead link).
   Report line: "yang sudah saya buktikan jalan: X, Y, Z — yang belum saya buktikan: W."
2. **Phone moment** (mandatory for business pages — the audience is mobile): if a preview can
   be served, hand the human ONE link to open on THEIR phone before final acceptance. Desktop
   approval of a restaurant landing page is not acceptance.
3. **Acceptance is explicit and recorded once:** after refine passes, ask exactly once
   "ini final? (ya → saya catat ACCEPTED; tidak → sebut bagian mana)" — a passing vibe never
   auto-converts into a recorded decision, never substitutes for rule 1's checks.
4. "Bagus" on placeholder content before launch stays provisional (§1.7, §1.8).

### 1.7 Idea Parking (scope creep is the default, not the error)

**Trigger:** after the build starts, the human keeps adding — "eh tambahin galeri... eh juga
promo... eh bagian kontak..." The ideas are normal excitement; the failure is silently absorbing
them until v1 never ships.

1. Every new idea → `IDEA-PARKING.md`: one line each, `PROPOSED`, tagged v2/v3.
2. **v1 is declared before build:** "yang masuk v1: A, B, C — sisanya v2." v1 = the smallest
   SCOPE that makes a visitor complete the ONE main action (order / reserve / call) — never the
   fewest pages: a product that needs three pages ships three pages in v1, each to a working state,
   and a stub is parked, not shipped.
3. A new idea mid-build does **not** stop v1 unless it reveals v1 would be built wrong
   (structural); otherwise park it, name it in the delivery report, keep building.
4. Oversized ambition ("bikin kayak Airbnb") is sliced honestly into v1/v2/v3 with a plain
   effort estimate per version — never a polite "nanti kita buat semuanya" that inflates scope.

### 1.8 Reality Gate (a page that is not on the internet does not exist)

**Trigger:** the first working version is ready — before anything can be called done.

1. Deliver `LAUNCH-CHECKLIST.md` alongside it, four columns of truth:
   - `RUMAH` — where the files will run (hosting) — has a cost;
   - `ALAMAT` — domain name and who owns it — has a cost;
   - `KONTEN` — the list the HUMAN must supply (real photos, menu, prices, hours, phone) —
     placeholder content never launches silently;
   - `NYALA` — the CTA actually fires from the deployed page (not localhost).
2. Hosting and domain cost real money → financial commitment stays `HUMAN REQUIRED`; the AI
   recommends options with costs, the human opens the wallet.
3. "Done" has two stages, named separately in every report: **proof-of-work** (runs locally,
   verified by me) and **proof-of-life** (deployed on their domain, real content). Never
   narrate stage one as stage two.

### 1.9 Three standing promises

1. **"Balikin ke tadi"** — any state reverts on request (global experiments rules): snapshot
   before risky changes, restore is one step, nothing destructive without the human.
2. **"Bikin kayak [tokoh] itu"** — a reference request takes the PATTERN (layout rhythm,
   hierarchy, interaction), never the identity (logo, photos, copy, verbatim colors). State
   this once, then implement only the pattern.
3. **Long asks get sliced, not inflated** — an honest "this is work of three versions" beats
   a polite yes, and keeps every promise reversible and deliverable.

### 1.10 Closing the session (three closure rules)

1. **The "ya udah" trap** — "udah aja deh" is never absorbed as "all is fine". Confirm once
   what stays unfixed: "yang tadinya masih 'kurang' itu — biarkan, atau cukup sampai di sini?"
   A genuine stop is legitimate → record `PROVISIONAL` with open items named; never narrate it
   as accepted-clean, and never nag a tired human with a second round either.
2. **The status card** — only when the human asks for a recap ("gimana statusnya?"), when a
   decision or blocker is pending, or at a genuine multi-session handover. Never by default: a
   finished session may end with nothing but the result, and the card is never written to a file.
   Format, when it is owed:
   `✅ sudah jadi:` / `🧠 kamu yang putusin:` / `⏳ nungguin kamu:` / `💡 diparkir:` — the decision
   records of §9 are the source; this card is that record, humanized.
3. **Effort honesty** — the RECOMMEND block (§1.1 step 4) carries one plain line: "v1: sesi ini.
   v2: nanti plus satu sesi." No hour-precision that was not measured, no multi-session reality
   hidden behind enthusiasm.

---

## 2. Design Direction Gate (extends global §9)

A direction serves a plan. `PLAN.md` comes first (global §5; `plan-check.ps1` reads it) and
`DESIGN-DIRECTION.md` names it on a `Build plan: PLAN.md` line. For any new user-facing surface,
`DESIGN-DIRECTION.md` must be `ACCEPTED` before the first line of markup, carrying ten commitments:
1 task shape · 2 skeleton (sections in order) · 3 numeric scales (type, spacing, radius) · 4 palette
roles (primary, surface, text, accent, state) · 5 **signature anchor** (the one thing a generic
template cannot do) · 6 three defaults to refuse · 7 reference locks (2–3 concrete screens, not
moodboards) — plus the four that mark this project:

8. **Motion** — what moves, what never does, and the `prefers-reduced-motion` state — or a written
   `Motion refused: <reason>`. Silence is not a decision: a page nobody chose to make static is how
   a direction ships correct and stiff (`kaku`).
9. **Components** — each with `source: native | existing | library | new` and a `why:` on every
   `new`, the ladder running cheapest-and-most-proven first so over-engineering must argue for
   itself; a `library` or `new` entry cites two shipped products under `## Component references` in
   `REFERENCE-HUNT.md` — a component nobody studied is one whose states nobody designed.
10. **Breakpoints** — phone/tablet/desktop, what changes at each, and what the narrowest width
    deliberately drops; designing one width designs the other two at build time, which is where the
    overflowing tablet table comes from.

**Recommendation pass — one or two analyses before one screen.** A new surface landing on
`DESIGN DECISION NEEDED` writes `DESIGN-RECOMMENDATION.md` before any canvas exists:

1. **Sweep all nine registers** (`refero-design/REFERENCE-POOL.md`) against the ten composition
   families (`design-engine` §1b), routed by surface class — one row per register in `## Sweep`,
   each dropped one keeping its reason.
2. **Write the one or two directions that actually fit** (`## C-01`, `C-02` only when a genuinely
   different family fits): register, composition family, 2–3 real references, `Improves on:` (what
   none of them does — copying their *surfaces* is the failure, copying their *thinking* is the
   point), fit to this plan's task shape and states, anchor seed, the cheap default it refuses,
   cost, and `Score: n/12` over job fit, density, data legibility, demo legibility, anti-default and
   build cost (0–2 each). The score ranks, it does not decide: within one point is a tie.
3. **Recommend one** — `RECOMMENDED: C-0N`, `Why:`, `Trade-off:`, `Runner-up:` with the condition
   that would flip it. Equal options are a menu, not a recommendation; two survivors in one family
   are one direction with two skins.
4. **Wait.** `Status: PENDING` keeps the canvas closed. The human writes `Status: ACCEPTED C-0N`
   plus `Recorded by: human`; the agent never writes that line. Human cannot choose from text →
   §1.4: draw the survivors and let them point.

Template: `$env:USERPROFILE\.config\opencode\templates\documents\DESIGN-RECOMMENDATION.template.md`.
Check `design-direction-check.ps1` §1g — a missing file is `FAIL` while the canvas is closed,
`NOT VERIFIED` once a screen was approved.

**Canvas stop.** The direction is the written half; the screen is the proof, and the human sees it
before markup. Draw the candidate accepted in `DESIGN-RECOMMENDATION.md` — never a fresh menu — in
FigCraft, export it (`figcraft-cli render <file> -o <shot>.png --scale 2`), audit the blueprint with
`design-judge` (zero blocking defects **and 7.0/10 or better** before anyone looks), show the image
and review, and wait for `APPROVED`. Record `## Canvas review` in `DESIGN-DIRECTION.md` (`Export:`,
`Shown:`, `Verdict:`, `Approved by: human`, `Judge score: n/10`): §1e fails without it, refuses
`Approved by: agent`, and fails an `APPROVED` under the floor. `REVISE` returns to the canvas, not
the build; an unreachable canvas is `NOT VERIFIED` plus one question, never a silent build. Exempt:
behavior-preserving fixes inside a recorded direction, copy/asset swaps, token changes that follow
it.

**Register law — cheap is forbidden, zero timidity.** UI/UX is the human's priority #1: never
propose or pick a cheap, timid, or generic direction to save effort, and never treat safe-and-bland
as a safe answer. Every direction funds a named cost centre in the expensive register, passes the
Register Test, and refuses cheap template defaults. Physical material presence, not a flat
text-only void — but the Bureaucratic Wireframe Trap is no answer either: harsh 1px black lines,
mono fonts and paper stamps are sterile, not luxurious. High craft is atmospheric lighting,
light-catching glass borders, contemporary display type, cinematic presence — and vector schematics
get their own clean contrast chamber, never busy photography.

**Skeleton before skin.** Candidates differ in composition family, not palette alone;
`scripts\design-divergence.ps1` proves it, and a set it cannot compare is a failure, not a pass. A
theme swap is **one direction with N skins** — say it that way, never offer it as N directions.

**Verification.** Run
`powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.config\opencode\scripts\design-direction-check.ps1" -ProjectRoot .`
after writing: it flags a decision made only in headings and §1d fails a direction with no
`REFERENCE-HUNT.md` lock (surface class, 1–2 registers, ≥5 shipped sites, keep/avoid traits, identity
refused). `design-judgment-lab/design-direction-check.ps1` is the lab's own check and carries no §1d.

No recorded direction → `DESIGN DECISION NEEDED`, never `DISCOVERABLE`: a framework scaffold is not
a design decision. **§1.4 exception:** a human who cannot state a direction gets show-and-point —
write it `PROPOSED`, draw 2–3 candidates as one cheap screen each, and their pick converts it to
`ACCEPTED`. Never round down to "accept the scaffold default".

### 2.1 Primary reference set — UI/UX and motion

[`design-references/FREE-UI-REFERENCES.md`](design-references/FREE-UI-REFERENCES.md) is the **first
reference for any UI/UX or motion decision** in this repo, ahead of model taste and the inspiration
MCPs — a source of *which pattern and which component*, never of this project's identity. A
direction still comes from `DESIGN-DIRECTION.md`, `HUMAN REQUIRED` when the project has none.

**Reference order:** recorded `DESIGN-DIRECTION.md` → catalog §2 decision map → `REFERENCE-HUNT.md`
(≥5 real shipped sites across the three `Surface class` rows) → MCP lookups. Model memory is last,
and when it is used, say so.

**Motion** names its source: the Motion runtime, transitions.dev recipes,
Animata/Aceternity/Kinetics — or a written `Motion invented: <why>`. Commitment 8 still applies:
no silent static page, and every surface has a `prefers-reduced-motion` state.

**Before a copied component lands:** the catalog's §6 six checks (reduced motion, keyboard, contrast
at the real size, bundle cost, states, licence); a component whose checks did not run is
`UNVERIFIED`, not adopted. **Licence gate:** only the MIT rows (catalog §4) enter as a dependency;
Commons-Clause and custom entries may be copied with their notice kept and never republished as a
library; a paid entry is never presented as free. **Not overridden:** this gate, the canvas stop,
`antislop`, `accessibility`, `mobile`, and the delivery gate — "primary reference" means first stop,
not exemption.

*Decision records for this section: `docs/APPENDIX.md` §A.*

---

## 3. Question Budget & Batched Checkpoints (extends global §4.4–4.5)

- Budget = **0** for implementation detail (naming, placement, lib choice, test strategy,
  verification order); **UNLIMITED** for `HUMAN REQUIRED` decisions.
- All `HUMAN REQUIRED` questions arrive as ONE batched checkpoint via the `question` tool —
  never one-by-one. Per question: context (what is decided, why human, recommended option
  marked), 2–4 bounded options, "Custom / Other" only when genuinely open-ended.
- Cancel = `USER_CANCELLED` → continue on the safe default or stop; never treated as consent,
  never re-asked.
- **Zero-answer escape (§1.4):** one round is enough — a human who cannot answer is moved to
  Zero-Answer Mode, never re-questioned. Two identical question rounds is a defect.
- **Readback (anti-misclick):** after the first round of answers, echo them back in ONE plain
  line before any work — "jawaban kamu: A → warna hangat, CTA → WhatsApp — ada yang kepencet
  salah?" A misclick caught now costs seconds; caught after the build, it costs the build.

---

## 4. Specialist Delegation (extends global §5–6)

| Tier | Specialists | Conditions |
|---|---|---|
| FAST | zero | VPP not triggered, mechanical work, or reversible `AI RECOMMENDED` only |
| STANDARD | ≤ 1 (QA or Security) | bounded multi-file, medium risk, VPP resolved |
| DEEP | 1–2, non-overlapping | cross-module / public contract, VPP resolved + written plan |
| CRITICAL | 1–2 + explicit human gate | schema/auth/data boundary + migration plan |

**Design pass (owned by the `designer` agent):** required for any new surface that does not
exist yet; never `FAST`, never zero specialists. Default canvas is **FigCraft** over the
`figcraft` MCP server (headless, no account); Figma only when the file must live in Figma.
Neither canvas reachable → report that pass `NOT VERIFIED`, keep the recorded direction — never
build the canvas yourself "as fallback".

**Design quality audit (owned by the `design-judge` agent):** operates across two moments:
(1) **Blueprint Gate**: audits the exported signature screen from `designer` before human approval;
must have zero blocking defects (contrast, hierarchy, template tells) before presenting to the human;
(2) **Build Gate**: audits the rendered browser surface from `frontend` across viewports before delivery
claims visual-quality.

*Decision: canvas choice changed 2026-10-30 by human instruction ("langsung aja lah semuanya di
generate agent kok") — solo developer, every surface agent-generated, so the Figma Desktop Bridge
round trip bought nothing that FigCraft does not do in one process. Status: `ACCEPTED` for the
choice, `PROPOSED` for the claim that FigCraft survives real design work — that claim is still
being tested per-pass, and a pass that costs more than it saves reopens it.*

---

## 5. Verification & Delivery Gate (extends global §7–8)

- **Evidence freshness:** prior evidence reusable only if the tested surface (code, config,
  deps, fixtures) did not change. VPP work = new surface = **all evidence is fresh by
  definition** — run the relevant suite after implementation.
- **Default is the result, not a report.** The `DELIVERY:` block below is written only when the
  human asks for a report, or when the status is not a clean `PASS` (then it is one line). A
  clean `PASS` is recorded, not narrated — global §1 and §8 own that default. No report document
  (`LAPORAN.md`, `REPORT.md`, `SUMMARY.md`) is created unless the human asks for one.
- **Claim states (global §7.0) enforced in every report:** `OBSERVED` | `VERIFIED` | `EXECUTED`
  | `INFERRED` | `ASSUMED` | `RECOMMENDED` | `UNVERIFIED` | `CONTRADICTED` | `UNKNOWN`.
  `EXECUTED` ≠ `VERIFIED`; `RECOMMENDED` ≠ `SELECTED`; no check run = `UNVERIFIED`, never `PASS`.

```text
DELIVERY: PASS | PASS WITH NOTES | BLOCKED | NOT VERIFIED
CHECKS:   <command -> result, fresh vs reused>
NOTES/NOT-APPLICABLE: <why>
REMAINING RISK: <honest list>
```

---

## 6. Continuity & Checkpoints (extends global §5)

For DEEP/CRITICAL or multi-step VPP work, maintain `CHECKPOINT.md` in the project root:

```markdown
OBJECTIVE: <one line>
COMPLETED: <item> — evidence: <check/command/output>
ACTIVE: <exact next internal action>
CHANGED: <files>
DECISIONS: <id → accepted/rejected/superseded>
ASSUMPTIONS: <A-IDs with confidence/impact/reversible>
BLOCKERS: <genuine human only, else NONE>
EVIDENCE: <freshness each>
RESUME: <single next step>
```

On resume: read the checkpoint → re-run the smallest deciding check → continue from `RESUME`.

---

## 7. Anti-Slop Enforcement (extends the global antislop skills)

Load `antislop` + `antislop-ui` + `antislop-human` for all UI work. Reject repetitive cards,
decorative noise, template composition, inconsistent visual decisions; replace with the
signature anchor, deliberate hierarchy, real content, verified contrast/focus.

---

## 8. Capability Preflight (extends global §11)

Adaptive, never per-small-task, never probing a tool just to test it. When a task obviously
depends on one, check reachability first: **FigCraft** (`figcraft` MCP server, new surface
design — Figma only when the file must ship to Figma), **Playwright** (rendered check),
**Context7** (library docs), **git worktree** (isolation via the `using-git-worktrees` skill).
Unavailable → report the affected check `NOT VERIFIED` with its cause
(tool/permission/project/host) — never route around a denial.

---

## 9. Project Memory Discipline

- Human answers → recorded in the relevant doc (`PRD.md`, `DESIGN-DIRECTION.md`,
  `DATA-MODEL.md`, `SECURITY-REQUIREMENTS.md`) as `ACCEPTED`.
- AI recommendations → recorded as `PROPOSED` with A-ID, assumptions, confidence.
- Never rewrite human docs without asking; supersede (not erase) history — `SUPERSEDED` with
  a reference to the replacement.

---

## 10. Stack & Conventions (Project-Specific)

| Area | Convention | Source |
|---|---|---|
| Runtime | Node 20+, TypeScript strict | detected, else `AI RECOMMENDED` |
| Frontend | React + Vite or Next.js App Router | detected, else `AI RECOMMENDED` |
| Styling | Tailwind CSS v4 + shadcn/ui | detected, else `AI RECOMMENDED` |
| Backend | Node (Express/Fastify/Hono) or FastAPI | detected, else `AI RECOMMENDED` |
| Database | PostgreSQL (Prisma/Drizzle) or SQLite local | detected, else `AI RECOMMENDED` |
| Testing | Vitest (unit) + Playwright (e2e/visual) | detected, else `AI RECOMMENDED` |
| Commits | Conventional Commits | global §13 |
| Lint/Format | ESLint + Prettier | detected |

Detection rule: read `package.json`, `tsconfig.json`, `tailwind.config.*`, `prisma/schema.prisma`,
`vite.config.*`, `next.config.*` before assuming anything.

---

## 11. Appendix — decision records, worked example, refusals

Kept out of the injected prefix on purpose. `docs/APPENDIX.md` holds, verbatim: **§A** the
design-direction decision records with their status (auditing why the gate says what it says, or
reopening a `PROPOSED` bar), **§B** the "buatkan landing page restoran" walkthrough of §1, and **§C**
the 32-item refusal checklist. Every rule those parts state is binding in §1–§5 or the global
rulebook; open the appendix when reviewing a pass or when a rule's intent is unclear.

Three refusals stay here, because they are this project's most expensive mistakes: never collapse a
multi-page product into one page (declare it in `PAGES.md`), never show a canvas below 7.0/10 or
before `design-judge` cleared it, never report `PASS` without fresh evidence for the affected
dimensions.

---

*Project overlay over the global rules in `~/.config/opencode/AGENTS.md`; global applies where
this file is silent.*
