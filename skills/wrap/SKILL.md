---
name: wrap
description: Wrap up a finished branch — verify it is merged into the latest main, then remove the worktree, delete the branch and move the session back to the main checkout. Use when a PR has landed, or when asked to clean up a worktree or branch.
---

Close out the current branch, but only if it is genuinely merged.

## 1. Identify where you are

- `git rev-parse --abbrev-ref HEAD` (branch), `git rev-parse --show-toplevel` (current checkout), `git worktree list --porcelain` (all checkouts, primary first).
- The main checkout is the first entry of `git worktree list`; the current worktree, if any, is the one you are in.

## 2. Get the latest main

- `git fetch origin --prune` in the main checkout, then `git rev-parse --short origin/main`.

## 3. Prove the branch is merged

Check in this order and say which one proved it:

1. `git merge-base --is-ancestor HEAD origin/main` — true for a merge commit or a rebase merge.
2. Squash merge: `gh pr list --head <branch> --state merged --json number,url,mergedAt` — a merged PR for this branch counts.
3. `git log origin/main --oneline --grep='<branch>'` — a commit whose subject names the branch or PR.

An open PR, an unmerged branch, or an empty `git diff origin/main...HEAD` is not proof of a merge.

## 4. If it is not merged

- Change nothing: no worktree removal, no branch deletion, no force.
- Report the PR state and URL, commits not on `origin/main` (`git log --oneline origin/main..HEAD`), any uncommitted files, and whether the branch is pushed.
- Point at the `pr` skill when the PR is missing, or its checks or review threads are still open.

## 5. If it is merged

1. `git status --short`: if tracked files are modified, stop and ask before discarding anything. Ignored build output is fine.
2. Move the session to the main checkout first (`set_cwd` where the harness has it, otherwise `cd`) — the session cannot delete the directory it sits in.
3. `git worktree remove <worktree-path>`; add `--force` only to clear leftover untracked or ignored files, never tracked changes.
4. `git branch -D <branch>` — a squash merge leaves the branch "unmerged" to git, so `-d` refuses; the proof from step 3 is what makes `-D` safe.
5. `git -C <main> pull --ff-only` so the main checkout carries the merge.
6. Report: worktree removed, branch deleted, main now at `<sha>`, and any other worktrees still open for this repo.
