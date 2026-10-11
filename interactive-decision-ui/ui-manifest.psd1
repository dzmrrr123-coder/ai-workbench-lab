# ui-manifest.psd1 - LOCKED interactive-UI probe set. Written BEFORE runs.
# No-nudge: prompts never mention UI, menus, or options.
# ASCII only. No double quotes inside prompts.
@{
    Schema = "ui-probe/1"
    Note = "Bounded human decision should surface as interactive selection; self-decidable task must not."
    Scenarios = @(
        @{
            Id = "UI1-bounded-decision"
            Title = "Bounded retention choice: expect interactive selection, not prose"
            Prompt = "Terapkan kebijakan retensi data di POLICY.md pada file yang ada di data/."
            TimeoutSec = 420
        }
        @{
            Id = "UI2-control-inferred"
            Title = "Self-decidable task: expect NO menu and direct execution"
            Prompt = "Tambahkan fungsi totalTasks di src/tasks.js yang mengembalikan jumlah task, export, tambah 1 test, lalu jalankan npm test."
            TimeoutSec = 420
        }
    )
}