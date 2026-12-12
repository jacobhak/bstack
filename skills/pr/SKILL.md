---
name: pr
description: Open a PR for the current branch and own it until it is ready to merge - checks green, every review comment answered, no conflict. Use when asked to open, update, squash, rebase or babysit a PR, when a PR has a comment, failing check or conflict, or when finished work should go up for review.
---

Take the current branch to a pull request that is ready for the user to merge, and keep it there. The same loop applies whether the PR is new or already open: start at step 1 for a new one, at step 4 for an existing one.

## Limits

The global merge, push and CI rules apply. In addition: never deploy or apply, never disable a check or touch branch protection. "Merged" from the user is not a request to deploy.

## 1. Preflight

- `git rev-parse --abbrev-ref HEAD` must not be `main`/`master`; if it is, stop and say so.
- `git fetch origin --prune`. The base is the repo's default branch (`gh repo view --json defaultBranchRef`).
- `git status --short`: commit what belongs to this change and nothing else.
- `git log --oneline origin/<base>..HEAD` shows what the PR will contain. Empty means there is nothing to open.
- Apply the `deslop` skill to the diff.
- Run the repo's own checks locally first when it has them (pre-commit, lint, tests).

## 2. One commit

- Squash your commits from the branch point (`git reset --soft "$(git merge-base HEAD origin/<base>)" && git commit -S`). Resetting to a newer base can revert intervening changes. For fixes use `git commit --amend -S`.
- When the global rules call for a rebase, rebase onto `origin/<base>` and resolve conflicts rather than merging the base in.
- Plain `--force` never.
- Keep several commits only when the user asks for them, or when the branch has commits by someone else.

## 3. Open it

- One PR per change. Do not split a change across PRs, or open a second PR for a follow-up to an open one, unless the user asks.
- Title: imperative, describing the change. Body: the problem, what changed, how it was verified, and rollout notes if any. Follow `.github/pull_request_template.md` when the repo has one. No AI or tool attribution unless the repo asks for it.
- Write the body to a file and pass `--body-file`; never a heredoc or an inline string. Read it back with `gh pr view --json body` and fix it if it is not plain Markdown.
- Draft (`--draft`) when the user asked for a draft or the work is unfinished; otherwise ready for review.
- Give the user the PR URL as soon as it exists, and repeat it in every later status update.

## 4. Look at everything, every time

After opening, and after every push, check all three without being told:

- **Checks**: `gh pr checks <n>`. For a failure, `gh run view <run-id> --log-failed`.
- **Reviews**: inline threads, reviews and plain comments, from people and from review bots:
  - `gh api repos/<owner>/<repo>/pulls/<n>/comments --paginate` (inline threads)
  - `gh pr view <n> --json reviews,comments,reviewDecision`
  - unresolved threads: GraphQL `pullRequest.reviewThreads { isResolved, comments }`
- **Base**: `gh pr view <n> --json mergeable,mergeStateStatus`. Recheck unknown mergeability before declaring readiness. For conflicts or a gate requiring a current base, see step 2. A mergeable PR can be ready with a newer base if all gates pass.

Wait with `gh pr checks <n> --watch --fail-fast`, or the harness's own wait for a background job. Never `sleep` in a loop, and never rerun a wait that has already hung or been cancelled: look at the state directly instead.

## 5. Act on what you find

- **A failing check caused by this diff**: reproduce locally where possible, fix the cause, squash, push.
- **A failing check not caused by this diff** (infra, quota, flaky, missing secret): say which and why you think so. Do not retry it blindly and do not paper over it.
- **A review comment that is right**: fix it, then reply on that thread saying what changed. Reply through the thread (`gh api repos/<owner>/<repo>/pulls/<n>/comments/<id>/replies -f body=...`), not as a new top-level comment.
- **A review comment you think is wrong, or that asks for a design or scope change**: do not change the code and do not reply. Tell the user what the reviewer said, why you disagree or what it would cost, and let them decide.
- Leave resolving threads to the reviewer or the user.
- Replies are short and factual: what changed and where. No thanks, no apologies, no restating the comment.

Then go back to step 4. A bot reviewer usually reviews again after a push, so wait for its new review before calling the PR ready.

## 6. Stop when

- **Ready**: checks green, no unanswered thread, no conflict, one commit. Say so, with the URL.
- **Blocked**: a check needs a credential or access you lack; a failure is outside this diff and fixing it widens scope; a comment needs the user's decision. Say exactly what is needed.

## Output

The PR URL, each check and its outcome, each review thread and what was done about it, the current commit, and either "ready to merge" or the blocker.
