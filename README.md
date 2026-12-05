# bstack

Jacob's agent principles and shared skills, for mu, omp and Claude Code.

- `principles.md`: the global instructions every session loads.
- `skills/`: shared skills. `pr`, `wt`, `wrap` and `browser-relay-over-ssh` are offered to the model. `bugfix`, `correct`, `deslop`, `long-run` and `review` are invoke-only (`/skill:<name>` in mu and omp, `/<name>` in Claude Code), so they cost nothing until used.

## Install

Clone to `~/code/private/bstack` and run `./install.sh`. It links `principles.md` to `~/.omp/agent/global-instructions.md` and each skill into `~/.agents/skills` and `~/.claude/skills`. The `AGENTS.md`/`CLAUDE.md` files that include `global-instructions.md` are in yadm.

## Rules for changing it

- Each rule lives in one layer: `principles.md`, one skill, or a repo's `AGENTS.md`.
- Nothing that fans out, loops or spawns a panel runs unless invoked, and each states its cap.
- Measure before adding: a new skill or principle needs a recurring cost or mistake it removes.
