---
name: full-send
description: Take a change to a merged PR with nobody watching. Use only when the user says "full send" or clearly asks for the work to be done end-to-end without them. Never assume it.
---

"Full send" means the user is not reading this thread: you own the work from its current state to a merged PR, and your messages are read long after you stop. Without a clear ask, use the `pr` skill and stop at "ready to merge".

## The grant

For this task and its one PR only:

- Merge the PR once the gate below passes. This is the "Never merge" exception in the principles, for that PR.
- Use any test method the proof needs without asking first (the app or a dev server, a browser, a simulator, screenshots, computer use). This replaces a project rule to ask before one of them or to leave testing to the user. Rules that name the correct command, fixture or check, and a repo's bar for permanent tests, still apply. A harness approval prompt is not bypassed.

Everything else the principles reserve to the user stays reserved, and so does closing a PR.

## Steps

1. Finish the change, then prove it: evidence you saw this session for every change in the diff. The failure reproduced and then gone, the repo's own checks, and for UI or runtime behaviour the running app. A temporary test that fails before and passes after is proof; delete it before committing unless it clears the repo's bar. No way to prove a change means no full confidence: `ask`.
2. `review` the diff, `deslop` it, and open the PR with the `pr` skill, with how you proved it in the body.
3. Babysit it as the `pr` skill says, proving each fix before you push it. Ending your turn while checks or reviewers are pending stops the work, because nobody prompts you again.
4. Merge when the gate passes, with the method the repo uses (its allowed methods, recent merged PRs). With a merge queue or auto-merge, stay until GitHub reports it merged. Never `--admin` or another bypass.
5. `wrap` the branch.
6. Report: the PR URL, the merge commit, the proof, and each decision you made for the user.

## Merge gate

All true on the latest commit:

- The proof covers every change in the diff.
- Required checks are green. A failure outside this diff is not waved through: say which and why, and `ask`.
- Review bots have finished and each finding is fixed or dismissed with a written reason; a bot's "needs human review" can be ignored when you are confident.
- No human review asks for changes and every thread is answered.
- GitHub reports the PR mergeable and no repository rule blocks the merge.

## Asking

A question in plain text goes unseen and the thread looks finished, so use `ask` with the PR link, the blocker and a recommended option. Ask only when you cannot go on alone: you cannot prove the change, the gate cannot pass, a step is outside the grant, the goal is ambiguous in a way that changes the result, or another PR makes this one obsolete. Decide the rest yourself and list it in the report. With no answer, leave the PR open and unmerged.
