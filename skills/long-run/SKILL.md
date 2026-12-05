---
name: long-run
description: Run work too big for one session as phases with a handoff file, stated caps and a fresh session per phase. Use when asked to implement a multi-phase plan, to keep going until done, or to resume from a handoff.
argument-hint: <goal or plan file; or a handoff file to resume>
---

The goal, plan or handoff file is given after this skill or earlier in the conversation.

## 1. Resume or start

- Check first whether this work is already running or finished: an existing handoff file, the branch's `git log`, open PRs, running jobs. If it is, resume from that state. Never start the same run twice.
- The handoff lives outside the repo's tracked files: `local://` in mu and omp, otherwise a git-ignored file in the worktree. It is never committed.

## 2. Plan and caps

- Split the goal into phases. Each phase ends with something verifiable (tests pass, a screen renders, a check runs) and fits in one session.
- State the caps before starting and write them into the handoff: phases this session (default 1–2), a cost cap if the user gave one, and the context ceiling (default: stop at about 150k tokens of context).
- List the decisions the user must make. Ask them in one batch now, not one by one later.

## 3. Each phase

- Work in small units, each ending in a check.
- Subagents only for independent slices or bulk reading, each with a cost cap where the harness has one. No reviewer panels, no duplicate audits.
- At the end of the phase: commit to the branch, then update the handoff with what is done, how it was verified, what is next and which decisions are open.

## 4. Stop

Stop at a phase boundary when any of these is true, and say which:

- The phase cap or the context ceiling is reached. Tell the user to start a fresh session with `/skill:long-run <handoff path>` (mu, omp) or `/long-run <handoff path>` (Claude Code).
- The same failure has happened twice. Report it instead of retrying.
- A decision only the user can make blocks the next phase. You may continue reversible work that does not depend on it.
- The goal is met and verified.

"Keep going" or "don't stop" from the user means don't pause between phases for approval. The caps and the stop rules still apply.

## Output

Phases done and how each was verified, the handoff path, the next phase, open decisions, and cost and context used where the harness shows them.
