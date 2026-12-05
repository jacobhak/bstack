---
name: review
description: Review a diff, PR or files with one reviewer and evidence-backed findings; a panel only on explicit request. Use when asked to review or audit code. Answering review comments on your own PR is the pr skill.
argument-hint: <optional diff, PR, files or focus; add "panel" to ask for several reviewers>
---

## Who reviews

- **Default: one reviewer.** Review a small diff inline. Hand a large one to one subagent in a fresh context, with a cost cap where the harness has one; give it the diff command and the paths, not pasted contents.
- **Panel only when the prompt says "panel"**: at most 3 reviewers, each with a different lens (correctness, blast radius, tests). Never two reviewers on the same lens. Before starting, state the reviewer count and the total cost cap (or, without harness caps, the scope each reviewer may read). Don't re-run a panel on the same material.

## What to check

1. **Intent**: does the change do what the PR or request says, and nothing else?
2. **Correctness**: edge cases, error paths, concurrency, and a root-cause fix rather than a symptom guard.
3. **Blast radius**: grep the callers of every changed function, type, config key or CLI flag.
4. **Tests**: do they assert observable behaviour, would they fail without the change, and are any of them flaky or sleeping?
5. **Repo rules**: the repo's `AGENTS.md`, plus the slop rules in `deslop`.

## Findings

- Each finding needs evidence: `file:line` plus a command that fails, a concrete input or a traced path. Without evidence, label it a question, not a finding.
- Rank by severity: breaks something, then risk, then nit. Leave out taste nits unless asked.
- Don't fix anything unless asked.

## Output

Ranked findings with evidence, open questions, and what was not reviewed.
