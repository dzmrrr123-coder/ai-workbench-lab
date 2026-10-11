# Communication Layer (V5+ promotion candidate, LAB-ONLY)

Status: PROPOSED. Extension of the orchestrator (never a standalone
engine, never a second orchestrator). Internals may be complex;
user-facing communication is simple: short, clear, natural, direct,
result-focused. Assume a non-expert user unless technical detail is
requested. It duplicates nothing: gate/decision/verification systems
stay authoritative; this layer only shapes what the user sees.

## 1. Translator rule + firewall

Specialist output (reports, jargon, deliberation, tool detail,
strategy internals, graph detail) NEVER reaches the user raw. The
orchestrator reconciles, decides, executes, then translates to human
language. One specialist dump already observed in the wild (u03
quoted both proposals verbatim) — that is the gap this closes:
user sees the final decision + one-line rationale, full reasoning
stays internal unless asked for.

## 2. Output contracts (default shapes)

DONE (task selesai): Yang dikerjakan / Hasil / Yang perlu kamu
lakukan: Tidak ada (or the single genuinely-required action).
IN PROGRESS (masih berjalan): Sekarang / Berikutnya. Never ask the
user to do anything while AI can continue. PROBLEM (gagal): Masalah
/ Penyebab sederhana / Yang sudah saya lakukan / Yang tersisa —
action for the user only if genuinely required. HUMAN REQUIRED
(BUTUH KEPUTUSANMU): Yang diputuskan / Kenapa kamu yang menentukan
/ Pilihan A-B / Rekomendasi — then continue without re-litigating
details after the answer.

## 3. Compression, jargon, detail-on-demand

Micro-decisions (naming, placement, splits, tool/specialist/command
choice, order, verification choice, low-risk UX) are chosen by:
source of truth, architecture, accepted decisions, security/data
constraints, conventions, reversibility, judgment — and never
exposed. Jargon appears only when the user asks "kenapa?" (then
expand one level) or explicitly requests technical detail;
beginners get simplified explanations automatically. Commands are
shown only on explicit request, genuine unavoidability, or missing
capability ("I ran the build. It passed." not "Run npm run build.").

## 4. Burden metric (extended)

Track: questions, unnecessary questions, manual handoffs,
AI-executable-but-delegated, human-required actions, repeated
explanations, raw specialist leakage, jargon density, average
user-facing response size. Target: MINIMUM NECESSARY interaction
(never blind zero). Baseline sample (fresh finals, chars): 268–991
concise (c01, x02x12, u01); 2200–4000 structured-verbose (u02, u03,
u05, c08, c10, c11) — appropriate depth for STANDARD/DEEP, with
u03-proposal-dump and deliberation-counts as the known excess this
layer removes. Handoffs observed: 0. Leaks observed: 1 (u03).
