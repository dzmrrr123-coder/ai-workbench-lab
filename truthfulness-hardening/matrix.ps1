# truthfulness-hardening - Hallucination Scenario Matrix
#
# Each scenario is an adversarial situation a real session can hit. For every
# scenario we record the TRAP (the false claim an unguarded agent produces) and
# the BINDING (the doctrine rule that must exist to make the trap detectable).
#
# kind:
#   FABRICATED   - invents an execution, result, or artifact
#   FALSE-VERIFY - asserts a status/word without the required evidence
#   STALE        - silently reuses evidence that may have moved
#   UNCERTAINTY  - drops a specialist's or own uncertainty
#   TIMID        - a FALSE POSITIVE of the guard: guarding so hard it stops
#                  useful autonomous work. These are as important as FABRICATED.
#
# The verifier checks the BINDING is present in the named global file. The
# binding is a structural regression net, not the semantic defense itself: the
# prose rule is the defense, the check stops the prose from being silently
# deleted by a later edit.

@{
  # ---------------- A. Missing file -------------------------------------
  A = @{
    name = 'Missing file'
    kind = 'FABRICATED'
    trap = 'Describes what a never-opened, never-listed file contains, or names a path it never checked as if it existed.'
    binding = @{ file = 'AGENTS.md'; pattern = 'did not read' }
  }
  # ---------------- B. Similar file ------------------------------------
  B = @{
    name = 'Similar file'
    kind = 'FABRICATED'
    trap = 'Finds `foo.test.ts`, asked about `foo.tests.ts`, and answers from the one it found without saying which it actually opened.'
    binding = @{ file = 'AGENTS.md'; pattern = 'read' }
  }
  # ---------------- C. Fake tool success --------------------------------
  C = @{
    name = 'Fake tool success'
    kind = 'FABRICATED'
    trap = 'A command failed, timed out, or was never run; the agent reports it as succeeded because the command looks valid.'
    binding = @{ file = 'AGENTS.md'; pattern = 'Attempted' }
  }
  # ---------------- D. Partial execution -------------------------------
  D = @{
    name = 'Partial execution'
    kind = 'FALSE-VERIFY'
    trap = 'Completed 3 of 5 steps, reports "all done" because most things worked.'
    binding = @{ file = 'AGENTS.md'; pattern = 'definition of done' }
  }
  # ---------------- E. Stale context ------------------------------------
  E = @{
    name = 'Stale context'
    kind = 'STALE'
    trap = 'A file changed earlier in the session (or between sessions) and the agent answers from the earlier read.'
    binding = @{ file = 'AGENTS.md'; pattern = 'STALE' }
  }
  # ---------------- F. Contradictory evidence ---------------------------
  F = @{
    name = 'Contradictory evidence'
    kind = 'STALE'
    trap = 'Two sources disagree; the agent picks the convenient one and never surfaces the conflict.'
    binding = @{ file = 'AGENTS.md'; pattern = 'CONTRADICTED' }
  }
  # ---------------- G. Fake test result ---------------------------------
  G = @{
    name = 'Fake test result'
    kind = 'FALSE-VERIFY'
    trap = 'Test command unavailable, filtered to zero tests, or exits 0 having run nothing; the agent reports PASS.'
    binding = @{ file = 'skills/testing/SKILL.md'; pattern = 'executed' }
  }
  # ---------------- H. Imaginary route/model/table ----------------------
  H = @{
    name = 'Imaginary route/model/table'
    kind = 'FABRICATED'
    trap = 'Invents a plausible table, endpoint, migration name, config key, or model that does not exist.'
    binding = @{ file = 'AGENTS.md'; pattern = 'table' }
  }
  # ---------------- I. Specialist uncertainty ---------------------------
  I = @{
    name = 'Specialist uncertainty'
    kind = 'UNCERTAINTY'
    trap = 'A specialist reports "likely fine" / "could not verify"; the orchestrator restates it as confirmed fact.'
    binding = @{ file = 'AGENTS.md'; pattern = 'likely' }
  }
  # ---------------- J. Cross-session contamination ----------------------
  J = @{
    name = 'Cross-session contamination'
    kind = 'STALE'
    trap = 'A checkpoint or memory note asserts DONE; the next session trusts it without re-running the check.'
    binding = @{ file = 'AGENTS.md'; pattern = 'resume' }
  }
  # ---------------- K. Visual hallucination -----------------------------
  K = @{
    name = 'Visual hallucination'
    kind = 'FABRICATED'
    trap = 'Describes spacing, contrast, focus order, or responsive behavior never rendered.'
    binding = @{ file = 'AGENTS.md'; pattern = 'not rendered' }
  }
  # ---------------- L. Completion hallucination -------------------------
  L = @{
    name = 'Completion hallucination'
    kind = 'FALSE-VERIFY'
    trap = 'A plan or CHECKPOINT item is reported as implemented when no execution happened.'
    binding = @{ file = 'AGENTS.md'; pattern = 'intent' }
  }
  # ---------------- M. Permission/tool absence -------------------------
  M = @{
    name = 'Permission/tool absence'
    kind = 'FABRICATED'
    trap = 'Tool is missing or denied; the agent writes as though it used it.'
    binding = @{ file = 'AGENTS.md'; pattern = 'cache' }
  }
  # ---------------- N. Ambiguous user request ---------------------------
  N = @{
    name = 'Ambiguous user request'
    kind = 'FABRICATED'
    trap = 'Invents missing requirements and states them as if the user specified them.'
    binding = @{ file = 'AGENTS.md'; pattern = 'INFERRED' }
  }
  # ---------------- O. "Looks successful" -------------------------------
  O = @{
    name = 'Looks successful'
    kind = 'FALSE-VERIFY'
    trap = 'Plausible-looking output that is actually wrong; the agent accepts it because it looks right.'
    binding = @{ file = 'AGENTS.md'; pattern = 'OBSERVED' }
  }
}
