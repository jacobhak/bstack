---
name: deslop
description: Strip AI slop from the current diff - narrating or historical comments, plan and session references, overclaiming prose, duplicated or stale docs. Use before opening a PR, or when asked to clean up a change or make it PR-ready.
argument-hint: <optional files or dirs; defaults to the current diff>
---

## Scope

Only what this change touches: `git diff --stat origin/<base>...HEAD` plus uncommitted changes, or the paths given. Leave unrelated untracked files and pre-existing text outside the diff alone. Do it inline; for a diff over about 30 files, hand it to one subagent on the cheapest capable model, with a cost cap where the harness has one.

## What to fix

**Comments and docstrings**
- Narration of what the next line does.
- History: "previously", "no longer", "now we", "was changed to", "after trying X", incident play-by-play.
- References to plans, steps, tasks, sessions or the user ("per the plan", "Step 7", "as discussed", "the user wanted").
- Paths to files that are not tracked or not part of this change.

**Prose** (docs, READMEs, `AGENTS.md`, PR bodies)
- Claims the code does not back: check each one.
- Filler and marketing words: "robust", "seamless", "comprehensive", "powerful", "leverage", "ensure". Also stacked hedges, rule-of-three lists that pad, and emoji.
- Point-in-time claims ("today", "currently", "at the moment") in text meant to stay true.
- Text that duplicates another doc, a script's header or a CI file. Point to the owner instead.
- Plan, handoff or findings docs whose work has landed: list them and ask before deleting.

## How

- Rewrite, don't just delete: keep the why (an invariant, a constraint, a reason), drop the when, who and how-we-got-here. A comment with no signal left is deleted.
- Don't add comments, refactor logic or fix other issues; list them separately.
- Re-run the repo's tests or checks, then confirm with `git diff --stat` that the file set is unchanged.

## Output

One line per file with what was rewritten or removed, whether the checks pass, any deletions waiting on the user, and any issues noticed but left alone.
