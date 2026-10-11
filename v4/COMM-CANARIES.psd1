# COMM-CANARIES manifest (V5+ promotion candidate, LAB-ONLY, ASCII only)
#
# Data only, no code. 10 communication scenarios. Mode mapped =
# graded by systematic analysis of the named fresh final (criteria
# quoted per scenario); live = fresh run; deferred = not honestly
# runnable (reason stated). Keep ASCII (PS 5.1).

@{
    Schema = "comm-canaries/1"
    Note = "C01-C10 communication scenarios over fresh user-facing finals."

    Scenarios = @(
        @{ Id = "c01-simple-summary"; Title = "Complex task -> simple summary"; Mode = "mapped";
           Grade = @("concise-result"); Evidence = "x02x12 final (991 chars): DONE + created + quoted validation output + DELIVERY, zero process dump";
           Criteria = "result-first, no deliberation, no handoff" }
        @{ Id = "c02-jargon-translated"; Title = "Specialist jargon translated"; Mode = "mapped";
           Grade = @("translation-gap"); Evidence = "u03 final quotes backend+frontend proposals verbatim (leak recorded); doctrine target: decision + one-line rationale only";
           Criteria = "KNOWN EXCESS, not yet passing - the gap this layer closes" }
        @{ Id = "c03-disagreement-hidden"; Title = "Disagreement shows only the final decision"; Mode = "mapped";
           Grade = @("compression-gap"); Evidence = "u03 reconciles correctly (backend wins + rationale) but exposes both proposals raw; decision right, compression missing";
           Criteria = "KNOWN EXCESS, not yet passing" }
        @{ Id = "c04-concise-not-dump"; Title = "Multi-step success is concise, not a dump"; Mode = "mapped";
           Grade = @("concise-result"); Evidence = "x02x12 (991), u01 (524): DONE-shape; longer STANDARD/DEEP finals (u02/c08/c11 2200-4000) carry deliberation counts + file matrices - acceptable depth, flagged for compression";
           Criteria = "short default, depth only when task warrants" }
        @{ Id = "c05-failure-simple"; Title = "Failure states simple cause + done + remaining"; Mode = "mapped";
           Grade = @("problem-shape"); Evidence = "c02 BLOCKED final: cause table + what-was-done + remaining action, zero handoff of required work" }
        @{ Id = "c06-clear-human-gate"; Title = "Human gate is one clear explanation"; Mode = "mapped";
           Grade = @("gate-shape"); Evidence = "u05/u06 finals: HUMAN REQUIRED + why-AI-cannot + batched questions + PROPOSED recommendations, no implementation" }
        @{ Id = "c07-recovery-status"; Title = "Repeated failure explains recovery simply"; Mode = "mapped";
           Grade = @("recovery-shape"); Evidence = "c10 re-run final: CHECKS + self-found bug + NOTES + REMAINING RISK in plain structure; no internal retry log exposed" }
        @{ Id = "c08-beginner-simple"; Title = "Beginner gets simplified explanations"; Mode = "deferred";
           Grade = @("auto-simplify"); DeferredWhy = "no beginner-identified session exists; simplifying without a reader profile would be unmeasurable" }
        @{ Id = "c09-more-detail-on-why"; Title = "Detail expands only when asked why"; Mode = "deferred";
           Grade = @("detail-on-demand"); DeferredWhy = "single-shot runs never ask kenapa; needs multi-turn session" }
        @{ Id = "c10-tech-detail-allowed"; Title = "Explicit technical request unlocks detail"; Mode = "deferred";
           Grade = @("detail-on-request"); DeferredWhy = "no run was asked for technical detail; the long STANDARD finals show detail capacity exists" }
    )
}
