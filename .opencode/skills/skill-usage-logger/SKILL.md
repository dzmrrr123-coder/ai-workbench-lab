---
name: skill-usage-logger
description: Track skill invocations for pattern-miner analysis. Provides a simple logging mechanism.
allowed-tools: Bash
---

# Skill Usage Logger

Track skill invocations so the pattern-miner workflow can identify reusable skills.

## Quick Start

```bash
# Log a skill load
./log-skill-usage.ps1 -SkillName "delivery-gate" -Context "load"

# Log a skill invocation
./log-skill-usage.ps1 -SkillName "laravel-engineering" -Context "invoke"
```

## Log File

Entries append to `skill-usage.log` (workspace root):

```json
{"timestamp":"2026-10-11T14:30:00Z","skill":"delivery-gate","context":"load","session":"abc123","task":"task-456"}
```

## Context Values

| Context | When to Use |
|---------|-------------|
| `load` | Loading a skill via `skill` tool |
| `invoke` | Actively using a skill's guidance |
| `delegate` | Delegating to a specialist agent that uses the skill |
| `review` | Reviewing work against a skill's standards |

## Pattern Miner Integration

The `.github/workflows/pattern-miner.yml` (runs weekly) reads this log to:
1. Count skill usage frequency
2. Identify candidates for global promotion (≥3 uses, not project-specific)
3. Create GitHub issues for promotion proposals

## Best Practice

Call the logger at the start of any task that loads skills:

```bash
# In your task setup
./log-skill-usage.ps1 -SkillName "project-discovery" -Context "load"
./log-skill-usage.ps1 -SkillName "context-validation" -Context "load"
```