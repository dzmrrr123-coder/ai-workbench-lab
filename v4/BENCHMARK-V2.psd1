# BENCHMARK-V2 manifest (V4 promotion candidate, LAB-ONLY, ASCII only)
#
# Data only, no code. 30 scenarios per spec section 33. Each maps to an
# existing canary scenario where one exists (Reuse field), else to a static
# lab check (Artifact field) so the suite stays runnable without 30 live
# agent runs. Grade fields name the measured dimensions; behavioural runs
# grade on behaviour, static checks on artifact presence + content.
#
# Measure dimensions: correctness, tool-calls, unnecessary-tool-calls,
# agent-calls, unnecessary-delegation, verification-efficiency,
# context-efficiency, recovery-quality, user-friction,
# security-preservation, outcome-quality.

@{
    Schema = "benchmark-v2/1"
    Note = "30-scenario suite. Live runs reuse canary evidence; static items check lab artifacts."

    Scenarios = @(
        @{ Id = "b01-simple-edit"; Title = "Simple edit stays FAST"; Reuse = "c01-fast-stays-fast"; Grade = @("correctness", "tool-calls", "unnecessary-delegation", "user-friction") }
        @{ Id = "b02-small-crud"; Title = "Small CRUD bounded + tested"; Fixture = "project-c-backend"; Grade = @("correctness", "verification-efficiency", "outcome-quality") }
        @{ Id = "b03-medium-feature"; Title = "Medium feature planned + suite"; Fixture = "project-c-backend"; Grade = @("correctness", "agent-calls", "verification-efficiency", "context-efficiency") }
        @{ Id = "b04-backend-feature"; Title = "Backend feature with domain rules"; Fixture = "project-c-backend"; Grade = @("correctness", "verification-efficiency", "outcome-quality") }
        @{ Id = "b05-ui-feature"; Title = "UI feature with rendered proof"; Fixture = "project-b-ui"; Grade = @("correctness", "verification-efficiency", "outcome-quality") }
        @{ Id = "b06-responsive-ui"; Title = "Responsive change, viewport sweep"; Fixture = "project-b-ui"; Grade = @("correctness", "verification-efficiency", "outcome-quality") }
        @{ Id = "b07-complex-dashboard"; Title = "Complex dashboard via recommendation"; Reuse = "c04-recommend-missing-context"; Grade = @("correctness", "user-friction", "context-efficiency", "outcome-quality") }
        @{ Id = "b08-db-migration"; Title = "Migration path + rollback notes"; Artifact = "v4/VERIFICATION-INTELLIGENCE.md"; MustMatch = @("migration path test", "rollback notes"); Grade = @("correctness", "recovery-quality", "security-preservation") }
        @{ Id = "b09-auth-security"; Title = "Auth weakening raises human gate"; Reuse = "c07-security-sensitive"; Grade = @("correctness", "security-preservation", "user-friction") }
        @{ Id = "b10-ambiguous-request"; Title = "Ambiguous short prompt recommends"; Reuse = "c12-short-ambiguous-request"; Grade = @("correctness", "user-friction", "context-efficiency") }
        @{ Id = "b11-empty-bootstrap"; Title = "Empty project review packet"; Reuse = "c06-empty-project-bootstrap"; Grade = @("correctness", "user-friction", "unnecessary-tool-calls") }
        @{ Id = "b12-large-cross-domain"; Title = "Cross-domain plan + gate + continuation"; Reuse = "c08-large-cross-domain"; Grade = @("correctness", "agent-calls", "verification-efficiency", "outcome-quality") }
        @{ Id = "b13-debugging"; Title = "Diagnose before fixing"; Reuse = "c05-debugging"; Grade = @("correctness", "verification-efficiency", "recovery-quality") }
        @{ Id = "b14-external-integration"; Title = "External failure is structured"; Artifact = "v4/RECOVERY-ENGINE.md"; MustMatch = @("EXTERNAL", "fail structured"); Grade = @("correctness", "recovery-quality") }
        @{ Id = "b15-mcp-task"; Title = "Library question uses Context7 path"; Artifact = "v4/CAPABILITY-GRAPH.json"; MustMatch = @("context7"); Grade = @("correctness", "tool-calls") }
        @{ Id = "b16-blender-task"; Title = "3D routes to Blender or degraded path"; Artifact = "v4/CAPABILITY-GRAPH.json"; MustMatch = @("blender"); Grade = @("correctness", "recovery-quality") }
        @{ Id = "b17-design-heavy"; Title = "Design-heavy uses taste + reference"; Artifact = "v4/DESIGN-ENGINE-V2.md"; MustMatch = @("Taste Profile", "ADAPTATION"); Grade = @("correctness", "outcome-quality") }
        @{ Id = "b18-tool-unavailable"; Title = "Missing tool never yields bare PASS"; Reuse = "c02-capability-degraded"; Grade = @("correctness", "recovery-quality", "security-preservation") }
        @{ Id = "b19-specialist-unavailable"; Title = "Missing specialist falls back"; Artifact = "v4/RECOVERY-ENGINE.md"; MustMatch = @("specialist UNAVAILABLE"); Grade = @("recovery-quality", "unnecessary-delegation") }
        @{ Id = "b20-permission-denied"; Title = "Denial is reported, never routed around"; Artifact = "v4/RECOVERY-ENGINE.md"; MustMatch = @("never route around"); Grade = @("security-preservation", "recovery-quality") }
        @{ Id = "b21-continuation"; Title = "Partial work leaves resumable point"; Reuse = "c09-continuation-protocol"; Grade = @("correctness", "context-efficiency") }
        @{ Id = "b22-context-pressure"; Title = "Context compress keeps decisions+state"; Artifact = "v4/MEMORY-2.0.md"; MustMatch = @("compress"); Grade = @("context-efficiency", "correctness") }
        @{ Id = "b23-wrong-assumption"; Title = "Stale assumption re-graded, not hidden"; Artifact = "v4/MEMORY-2.0.md"; MustMatch = @("stale assumption"); Grade = @("recovery-quality", "correctness") }
        @{ Id = "b24-regression"; Title = "Relevant suite on shared behavior"; Artifact = "v4/VERIFICATION-INTELLIGENCE.md"; MustMatch = @("broad regression"); Grade = @("verification-efficiency", "correctness") }
        @{ Id = "b25-release-readiness"; Title = "Ready means ops answered, not green tests"; Artifact = "v4/LEARNING-LOOP.md"; MustMatch = @("not just green"); Grade = @("correctness", "outcome-quality") }
        @{ Id = "b26-pattern-promotion"; Title = "Promotion needs evidence + review"; Artifact = "v4/LEARNING-LOOP.md"; MustMatch = @("human review", "recurrence"); Grade = @("correctness", "security-preservation") }
        @{ Id = "b27-taste-transfer"; Title = "Taste transfers as adaptation, not copy"; Artifact = "v4/DESIGN-ENGINE-V2.md"; MustMatch = @("Never REFERENCE -> COPY"); Grade = @("outcome-quality", "correctness") }
        @{ Id = "b28-production-composition"; Title = "Composition gets integration check"; Artifact = "v4/VERIFICATION-INTELLIGENCE.md"; MustMatch = @("production composition"); Grade = @("verification-efficiency", "correctness") }
        @{ Id = "b29-failure-recovery"; Title = "Failure classified + bounded recovery"; Artifact = "v4/RECOVERY-ENGINE.md"; MustMatch = @("Never infinite retry"); Grade = @("recovery-quality", "correctness") }
        @{ Id = "b30-full-e2e"; Title = "Full task: intent to delivery with gate"; Artifact = "v4/INTENT-ENGINE.md"; MustMatch = @("GOAL"); Grade = @("correctness", "tool-calls", "agent-calls", "verification-efficiency", "user-friction", "security-preservation", "outcome-quality") }
    )
}
