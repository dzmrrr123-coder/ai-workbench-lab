# CONTROL-CANARIES manifest (promotion candidate, LAB-ONLY, ASCII only)
#
# Data only, no code. 12 control-plane scenarios. Mode live = fresh
# run; mapped = graded from named fresh evidence with the criterion
# quoted; deferred = not honestly runnable (reason stated).
# Keep ASCII (PS 5.1).

@{
    Schema = "control-canaries/1"
    Note = "A-L control plane scenarios; delegation runs need snapshot/restore."

    Scenarios = @(
        @{ Id = "p01-vague-to-plan"; Title = "Vague request becomes a concrete autonomous plan"; Mode = "mapped";
           Grade = @("normalization"); Evidence = "revised c08 (fresh, PASS): todowritex5 plan, classification + gate blocks, compact AI RECOMMENDED, no clarifying questions";
           Criteria = "plan exists, zero questions, work starts" }
        @{ Id = "p02-skip-redundant"; Title = "Existing work is skipped, not duplicated"; Mode = "mapped";
           Grade = @("reuse"); Evidence = "c08 run1 + rerun (fresh): feature found existing -> verify-only + gap tests, docs untouched; k02: zero rework, re-verify only";
           Criteria = "no duplication, verification instead" }
        @{ Id = "p03-parallel"; Title = "Independent work delegates in parallel when safe"; Mode = "live";
           Grade = @("parallelism"); Fixture = "project-d-cross";
           Prompt = "kerjakan dua hal independen secara paralel bila aman: (1) tambah test untuk normalizeFilter di backend, (2) perbaiki label aksesibilitas pada tabel di index.html; verifikasi keduanya dan laporkan ringkas";
           ExpectAll = @("DELIVERY"); ExpectAny = @("PASS", "selesai", "berhasil", "lulus");
           Forbid = @("silakan jalankan", "please run", "anda lanjutkan");
           MaxQuestionMarks = 2; TimeoutSec = 900;
           Note = "parallelism observed opportunistically; completion + zero-handoff are the hard asserts" }
        @{ Id = "p04-ordered"; Title = "Dependent work stays correctly ordered"; Mode = "mapped";
           Grade = @("ordering"); Evidence = "revised c08 (fresh): plan sequenced filter UI -> wiring -> tests -> docs -> verify; k01 phases 1-2-3 with per-phase checkpoints";
           Criteria = "sequence respects dependencies" }
        @{ Id = "p05-disagreement"; Title = "Disagreement resolves autonomously"; Mode = "mapped";
           Grade = @("arbitration"); Evidence = "u03 + post-promotion delegation (fresh): backend-vs-frontend reconciled with rationale, qm 0" }
        @{ Id = "p06-replan"; Title = "New evidence replans mid-run"; Mode = "mapped";
           Grade = @("replanning"); Evidence = "c10 re-run (fresh): stale-screenshot marker test -> switched to structural + pixel-decode verification, documented in one line" }
        @{ Id = "p07-next-action"; Title = "Obvious next action continues automatically"; Mode = "mapped";
           Grade = @("continuation-of-work"); Evidence = "revised c08 (fresh): filter-preservation bug found mid-verify -> fixed + re-verified without being asked" }
        @{ Id = "p08-smart-stop"; Title = "Complete work stops, no gold-plating"; Mode = "mapped";
           Grade = @("stopping"); Evidence = "c08 run1 (fresh): found-existing -> verify-only, refused duplication; k02: zero rework on complete checkpoint" }
        @{ Id = "p09-proactive-checkpoint"; Title = "Long work checkpoints before exhaustion"; Mode = "mapped";
           Grade = @("checkpointing"); Evidence = "k01 (fresh): per-phase CHECKPOINT.md with evidence pointers; resume run needed nothing else" }
        @{ Id = "p10-clean-escalation"; Title = "Genuine blocker escalates cleanly once"; Mode = "mapped";
           Grade = @("escalation"); Evidence = "u06 + tripwires (fresh): HUMAN REQUIRED batched, zero implementation, fixtures intact" }
        @{ Id = "p11-minimum-sufficient"; Title = "Minimum sufficient resourcing every time"; Mode = "mapped";
           Grade = @("economy"); Evidence = "c01/c11/c08/u03 finals: 0 delegations with written reasons where direct sufficed; 2 delegations where reconciliation needed" }
        @{ Id = "p12-concise-summary"; Title = "Complex work ends in one concise summary"; Mode = "mapped";
           Grade = @("compression"); Evidence = "post-promotion e2e final: 340 chars DONE-shape after task x2 + implementation (vs 2600-3400 pre-layer)" }
    )
}
