---
name: full-stop
description: Take a change to a PR that is ready for the user to merge, with nobody watching, and never merge it. Use when the user says "full stop", even as a closing "Full stop." that reads like emphasis.
---

Do the work of `full-send`, but stop at a PR the user merges. Read `full-send` and follow its steps, proof, merge gate and asking rules, with the changes below. A "full stop" request grants full-send's testing permission without a separate "full send"; its merge permission does not apply.

## No merging

On this task's branch you may commit, push, rebase, resolve conflicts and push with `--force-with-lease`. Never merge, enable auto-merge, add the PR to a merge queue, push to the base branch, bypass branch protection, or have anything else do one of these.

Before starting, disable auto-merge on the PR and take it out of any merge queue; check again before each push, and report what you changed. If you cannot stop it merging on its own, `ask` before going on.

## Stop at the gate

Use full-send's merge gate as the readiness check, and replace its merge, `wrap` and report steps with the handoff below. The proof and the review cover the final diff: prove behaviour changes and meaningful conflict fixes again before handing off.

Fetch the base and check the live PR: head, base, checks, reviews, mergeability. It must be open, not a draft, and not set to merge on its own. If someone else merged it, report that instead.

- **Ready to merge**: the gate passes. Leave the PR open and unmerged.
- **Waiting for approval**: a required human approval is the only thing left, and you checked that it is the actual blocker.
- **Blocked**: what stops it, what you tried, and what is needed; `ask` as full-send says.

Report: the PR URL, the head commit, the verdict, the proof, the review outcome, remaining risks, each decision you made for the user, and that the PR is still open and unmerged.
