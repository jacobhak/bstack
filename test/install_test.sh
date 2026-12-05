#!/usr/bin/env bash
# Runs install.sh against throwaway homes.
# shellcheck disable=SC2016 # check bodies are eval'd later
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd -P)"
fail=0
check() { if eval "$2"; then echo "ok: $1"; else echo "FAIL: $1"; fail=1; fi; }

home="$(mktemp -d)"
HOME="$home" "$root/install.sh" >/dev/null
check "links principles for omp" '[ "$(cat "$home/.omp/agent/global-instructions.md")" = "$(cat "$root/principles.md")" ]'
check "links principles for Claude Code" '[ -L "$home/.claude/CLAUDE.md" ]'
check "links every skill" '[ -f "$home/.agents/skills/pr/SKILL.md" ] && [ -f "$home/.claude/skills/review/SKILL.md" ]'
check "skips ~/.claude-private when absent" '[ ! -e "$home/.claude-private" ]'
check "rerun is silent and succeeds" '[ -z "$(HOME="$home" "$root/install.sh")" ]'
rm -rf "$home"

# A relative link that resolves to the skill, as yadm tracks it, is accepted.
home="$(mktemp -d)"
mkdir -p "$home/.agents/skills" "$home/code/private"
ln -s "$root" "$home/code/private/bstack"
ln -s ../../code/private/bstack/skills/pr "$home/.agents/skills/pr"
mkdir -p "$home/.omp/agent"
ln -s ../../code/private/bstack/principles.md "$home/.omp/agent/global-instructions.md"
check "accepts home-relative links" 'HOME="$home" "$root/install.sh" >/dev/null'
check "keeps the relative link" '[ "$(readlink "$home/.agents/skills/pr")" = ../../code/private/bstack/skills/pr ]'
rm -rf "$home"

# The private Claude Code config dir gets the same links when it exists.
home="$(mktemp -d)"
mkdir -p "$home/.claude-private"
HOME="$home" "$root/install.sh" >/dev/null
check "links principles into ~/.claude-private" '[ -L "$home/.claude-private/CLAUDE.md" ]'
check "links skills into ~/.claude-private" '[ -f "$home/.claude-private/skills/deslop/SKILL.md" ]'
rm -rf "$home"

# A real file in the way is left alone and reported.
home="$(mktemp -d)"
mkdir -p "$home/.claude"
echo mine >"$home/.claude/CLAUDE.md"
check "fails when a real file is in the way" '! HOME="$home" "$root/install.sh" >/dev/null 2>&1'
check "leaves that file alone" '[ "$(cat "$home/.claude/CLAUDE.md")" = mine ]'
rm -rf "$home"

exit "$fail"
