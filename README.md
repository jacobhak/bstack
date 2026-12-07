# bstack

Jacob's agent principles and shared skills, for mu, omp and Claude Code.

- `principles.md`: the global instructions every session loads.
- `skills/`: shared skills, all offered to the model and invocable as `/skill:<name>` (mu, omp) or `/<name>` (Claude Code). Only the descriptions load every session, so `test/skills_test.sh` caps each at 300 characters.

## Install

Clone to `~/code/private/bstack` and run `./install.sh`. It links `principles.md` to `~/.omp/agent/global-instructions.md` (included by the omp/mu profile `AGENTS.md` files in yadm) and to `CLAUDE.md` in Claude Code's config dirs (`~/.claude`, and `~/.claude-private` when it exists), and each skill into `~/.agents/skills` and those config dirs' `skills/`. Don't also keep a `~/CLAUDE.md`: Claude Code would load the principles twice in sessions under `~`. yadm tracks some of these links home-relative so they resolve on macOS and Linux; `install.sh` accepts any link that resolves to the right file. `test/install_test.sh` tests it.

## Rules for changing it

- Each rule lives in one layer: `principles.md`, one skill, or a repo's `AGENTS.md`.
- A skill that fans out or loops states its cap; panels run only when the user asks for one.
- Measure before adding: a new skill or principle needs a recurring cost or mistake it removes.

## Credits

- [pstack](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan, which inspired bstack.
- [tstack](https://github.com/t3dotgg/tstack) by Theo Browne: `full-send` and `full-stop` are adapted from its skills of the same names.
