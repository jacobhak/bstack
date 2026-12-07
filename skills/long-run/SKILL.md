---
name: long-run
description: Run work too big for one context as phases with a handoff file, stated caps and a fresh subagent per phase. Use when asked to implement a multi-phase plan, to keep going until done, or to resume from a handoff.
argument-hint: <goal or plan file; or a handoff file to resume>
---

The goal, plan or handoff file is given after this skill or earlier in the conversation. This session coordinates; each phase runs in a fresh subagent, so no context fills up and none is compacted.

## 1. Resume or start

- Check first whether this work is already running or finished: an existing handoff file, the branch's `git log`, open PRs, running jobs. If it is, resume from that state. Never start the same run twice.
- The handoff lives outside the repo's tracked files: `local://` in mu and omp, otherwise a git-ignored file in the worktree. It is never committed. Only this session writes it; a subagent's `local://` is its own.

## 2. Plan and caps

- Split the goal into phases. Each phase ends with something verifiable (tests pass, a screen renders, a check runs) and fits in one subagent's context.
- State the caps before starting and write them into the handoff: phases this run (default 3), a cost cap per phase subagent, and a total if the user gave one.
- List the decisions the user must make. Ask them in one batch now, not one by one later.

## 3. Each phase

- Spawn one subagent for the phase with its cost cap. It starts blank: give it the handoff's contents, the worktree and branch, the phase's goal and its acceptance check, and tell it to stop at the end of that phase.
- The subagent works in small units, each ending in a check. It spawns subagents of its own only for independent slices or bulk reading, never reviewer panels or duplicate audits.
- At the end of the phase it commits to the branch and returns what is done, how it was verified, what is next and which decisions are open.
- Phases run one at a time. Before the next, check the result yourself (the commit is there, the acceptance check passes), then write the subagent's summary into the handoff. Keep only that summary in this session.

Without a subagent tool, do the phase in this session instead, and stop at the end of a phase once context passes about 150k tokens. Tell the user to resume in a fresh session with `/skill:long-run <handoff path>` (mu, omp) or `/long-run <handoff path>` (Claude Code).

## 4. Stop

Stop at a phase boundary when any of these is true, and say which:

- The phase cap or a cost cap is reached.
- The same failure has happened twice. Report it instead of retrying.
- A decision only the user can make blocks the next phase. You may continue reversible work that does not depend on it.
- The goal is met and verified.

"Keep going" or "don't stop" from the user means don't pause between phases for approval. The caps and the stop rules still apply.

## Output

Phases done and how each was verified, the handoff path, the next phase, open decisions, and cost used where the harness shows it.
