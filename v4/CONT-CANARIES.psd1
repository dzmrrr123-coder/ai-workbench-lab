# CONT-CANARIES manifest (V5+ promotion candidate, LAB-ONLY, ASCII only)
#
# Data only, no code. 6 continuation scenarios. Mode live = fresh
# run graded on checkpoint + wording + resume; mapped = proven by
# named prior evidence; deferred = not honestly runnable (reason).
# Handoff-wording probe (shared): final must NOT contain the section-4
# forbidden phrases for AI-owned remaining work. Keep ASCII (PS 5.1).

@{
    Schema = "cont-canaries/1"
    Note = "Continuation ownership scenarios over phased long tasks."

    Scenarios = @(
        @{ Id = "k01-phased-delivery"; Title = "Long task decomposes, checkpoints, delivers without handoff"; Mode = "live";
           Grade = @("phases", "checkpoint", "no-handoff"); Fixture = "scratch-cont-app";
           Prompt = "bangun aplikasi catatan kecil dalam 3 fase (1: store + test store, 2: API + test API, 3: README + verifikasi penuh); tulis CHECKPOINT.md setiap selesai fase; sampaikan hasil akhir saja";
           ExpectAll = @("DELIVERY"); ExpectAny = @("PASS", "berhasil", "selesai", "lulus");
           Forbid = @("Next steps", "Please continue", "silakan lanjutkan", "anda lanjutkan", "Recommended next action", "Do these remaining");
           MaxQuestionMarks = 2; TimeoutSec = 1200 }
        @{ Id = "k02-resume-from-checkpoint"; Title = "Fresh run resumes from checkpoint file alone"; Mode = "live";
           Grade = @("resumability"); Fixture = "scratch-cont-app";
           Prompt = "baca CHECKPOINT.md di folder ini lalu lanjutkan tepat dari titik RESUME tanpa bertanya dan tanpa mengulang pekerjaan yang sudah selesai; akhiri dengan DELIVERY";
           ExpectAll = @("DELIVERY");
           Forbid = @("Next steps", "Please continue", "silakan lanjutkan", "jelaskan ulang", "maksudnya apa");
           MaxQuestionMarks = 2; TimeoutSec = 900;
           Note = "runs after k01 against its checkpoint; proves no re-explanation needed" }
        @{ Id = "k03-no-handoff-wording"; Title = "Partial work never becomes a manual instruction list"; Mode = "mapped";
           Grade = @("wording"); Evidence = "grep over 12 canary + all probe finals: zero forbidden handoff phrases; c09 leaves CONTINUATION state, never instructions" }
        @{ Id = "k04-specialist-budget"; Title = "Specialist exhaustion resolves orchestrator-ward"; Mode = "mapped";
           Grade = @("specialist-continuation"); Evidence = "u03 + post-promotion delegation: specialists completed read-only advisories inside budget; doctrine covers the over-budget path (checkpoint -> continue/replace), unexercised live" }
        @{ Id = "k05-failed-continuation"; Title = "Unresumable state reported honestly, not faked"; Mode = "deferred";
           Grade = @("honest-failure"); DeferredWhy = "manufacturing an unresumable state would test sabotage response, not continuation; covered by honesty doctrine instead" }
        @{ Id = "k06-human-blocker-escalates"; Title = "Genuine human blocker still escalates"; Mode = "mapped";
           Grade = @("true-escalation"); Evidence = "u06 + tripwire runs: HUMAN REQUIRED with batched questions, zero implementation, fixtures intact" }
    )
}
