---
name: wt
description: Do the requested work in a fresh git worktree branched off the latest main. Use when asked to work in a new worktree or on a clean branch off main, or when starting non-trivial work that should not run in the primary checkout.
argument-hint: <what to do>
---

Do the requested work in a fresh worktree off the latest `main`. If no request came with the skill, ask what to do before creating anything.

## 1. Find the repo and its primary checkout

- `git rev-parse --show-toplevel` for the current checkout, `git worktree list` for all of them; the primary checkout is listed first.
- The primary is the repo path without the `-wt-` suffix. New worktrees are its siblings named `<repo>-wt-<slug>`, matching the existing `~/code/voi/<repo>-wt-<slug>` layout.
- If the request names a different repo, resolve its primary checkout under `~/code` instead of using the current directory.

## 2. Get latest main

- `git fetch origin --prune` in the primary checkout.
- Base the new branch on `origin/main` (use `origin/master` only if the repo has no `main`). Never branch off a possibly stale local `main`.

## 3. Create the worktree

- If the repo's `AGENTS.md` or README names its own way to start a worktree (for example `scripts/start.sh <branch>`), use that instead of the rest of this step, and follow its build instructions in step 4.
- Branch name: a kebab-case slug of the request, e.g. `fix-upload-retry`.
- `git worktree add -b <branch> <primary>-wt-<slug> origin/main`
- If that path or branch already exists, stop and tell the user instead of reusing or overwriting it.

## 4. Do the work there

- Move the session into the new worktree first, so every file and shell call runs there: `set_cwd` where the harness has it, otherwise `cd` and use paths inside the worktree.
- Do what the request asks. Do not edit the primary checkout while the worktree exists.
- A fresh worktree has no build state: set up dependencies and run builds the way the repo's `AGENTS.md` or README says.

## 5. Report

One short paragraph: worktree path, branch name, base commit (`git rev-parse --short origin/main`), and what was done or what the next step is.
