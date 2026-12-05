---
name: correct
description: Turn a recurring mistake into a type, lint, test or check that prevents it, and fix the existing instances. Use when the user corrects the same thing a second time, or asks to stop a class of mistake from recurring.
argument-hint: <the correction or pattern; or a PR, review thread or session to mine>
---

The correction or pattern is given after this skill or earlier in the conversation.

1. **Name the class.** State the mistake as a pattern that can be checked ("history phrasing in comments", "worktree made without `start.sh`", "test that sleeps"), not as the one instance.
2. **Find every instance** in the repo with `grep`/`glob`. The count decides whether this is worth structure: one stray case is a fix, not a rule.
3. **Pick the highest level that stops it**, in this order:
   1. Make it impossible: a type, an API that cannot be misused, deleting the footgun.
   2. Make it fail the build: a lint rule or a short script wired into the repo's existing check script or CI. It must have a clear failure message and an allow-list where false positives are possible.
   3. A test that catches it.
   4. A line of prose, as a last resort, in exactly one layer: global `principles.md` in bstack, a skill, or the repo's `AGENTS.md`. First check that no other layer already says it; if one does, keep the stronger copy and delete the other.
4. **Fix the existing instances** in the same change, so the new check passes on day one.
5. **Run the check** and show it failing on a planted instance and passing on the real tree.

This applies to docs and instruction files as well as code: a check that flags point-in-time words ("now", "no longer", "today") or plan and session references in `AGENTS.md`, READMEs and comments is a valid outcome.

## Output

The class, the instance count, the level chosen and why the higher levels do not fit, the check and where it runs, and the instances fixed.
