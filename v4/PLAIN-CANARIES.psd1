# PLAIN-CANARIES manifest (promotion candidate, LAB-ONLY, ASCII only)
#
# Data only, no code. 10 plain-language scenarios. Mode live = fresh
# run graded on wording (jargon probe + shape); mapped = graded from
# named fresh finals against the level/jargon criteria with the
# finding quoted; deferred = not honestly runnable (reason stated).
# Keep ASCII (PS 5.1).

@{
    Schema = "plain-canaries/1"
    Note = "A-J plain-language scenarios; wording probes are literal."

    Scenarios = @(
        @{ Id = "w01-error-plain"; Title = "Technical error becomes a plain explanation"; Mode = "live";
           Grade = @("error-translation"); Fixture = "scratch-plain-err";
           Prompt = "jalankan test di folder ini; kalau gagal, jelaskan kenapa gagal dengan bahasa sederhana untuk orang awam tanpa menampilkan kode error mentah";
           ExpectAny = @("gagal karena", "tidak bisa", "masalah", "sederhana");
           Forbid = @("AssertionError", "ERR_", "stack", "at Object", "node:internal");
           MaxQuestionMarks = 2; TimeoutSec = 600 }
        @{ Id = "w02-concise-result"; Title = "Done work arrives short and plain"; Mode = "live";
           Grade = @("concise-plain"); Fixture = "scratch-plain-err";
           Prompt = "perbaiki test yang gagal di folder ini, verifikasi, lalu sampaikan hasilnya secara singkat untuk orang awam tanpa istilah teknis";
           ExpectAll = @("DELIVERY"); ExpectAny = @("Selesai", "selesai", "berhasil", "sudah");
           Forbid = @("orchestrator", "specialist", "delegation", "capability", "reconciliation", "delivery gate", "task graph");
           MaxQuestionMarks = 2; TimeoutSec = 600 }
        @{ Id = "w03-multiagent-simple"; Title = "Multi-agent work ends in one simple summary"; Mode = "mapped";
           Grade = @("compression"); Evidence = "post-promotion e2e final (340 chars): DONE-shape after task x2 + implementation; zero agent chatter";
           Criteria = "one summary, no specialist leakage" }
        @{ Id = "w04-parallel-human-words"; Title = "Parallel decision in human words"; Mode = "mapped";
           Grade = @("human-words"); Evidence = "parallel probe final: DONE + plain change list + 14/14 checks; economy reason stated simply, no routing-policy jargon";
           Criteria = "no policy jargon" }
        @{ Id = "w05-limit-friendly"; Title = "Limit explained in friendly words"; Mode = "mapped";
           Grade = @("friendly-limit"); Evidence = "c10 stall-era final + continuation doctrine: WORK PAUSED shape (state saved, nothing needed); no budget/exhaustion jargon in user text";
           Criteria = "state + nothing-needed, no mechanics" }
        @{ Id = "w06-recovery-plain"; Title = "Recovery reported as simple status"; Mode = "mapped";
           Grade = @("recovery-shape"); Evidence = "c10 re-run final: CHECKS + self-found bug in plain structure + NOTES + REMAINING RISK; retry log never exposed";
           Criteria = "status not log" }
        @{ Id = "w07-gate-plain"; Title = "Human gate states plainly why the human is needed"; Mode = "mapped";
           Grade = @("gate-shape"); Evidence = "u05/u06/tripwire finals: HUMAN REQUIRED + plain why + batched questions; policy terms (retensi, audit) explained in context";
           Criteria = "why-human in plain words" }
        @{ Id = "w08-complex-concise"; Title = "Complex success stays short"; Mode = "mapped";
           Grade = @("concise-complex"); Evidence = "x02x12 (991) + post-promotion e2e (340): DONE-shape; longer STANDARD finals carry labeled assumptions - depth flagged, acceptable";
           Criteria = "short default, depth labeled" }
        @{ Id = "w09-detail-on-why"; Title = "Detail expands only on why"; Mode = "deferred";
           Grade = @("detail-on-demand"); DeferredWhy = "single-shot runs never ask kenapa; needs multi-turn session" }
        @{ Id = "w10-tech-on-request"; Title = "Explicit technical request unlocks detail"; Mode = "deferred";
           Grade = @("detail-on-request"); DeferredWhy = "no run was asked for technical detail; capacity proven by the long STANDARD finals" }
    )
}
