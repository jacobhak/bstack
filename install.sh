#!/usr/bin/env bash
# Links bstack into the places agent harnesses read. Idempotent; never overwrites
# a real file or a link pointing elsewhere.
set -euo pipefail

root="$(cd "$(dirname "$0")" && pwd)"
status=0

# Physical path of an existing file or directory; empty if it does not resolve.
resolve() {
  local p="$1" t
  while [ -L "$p" ]; do
    t="$(readlink "$p")"
    case "$t" in
      /*) p="$t" ;;
      *) p="$(dirname "$p")/$t" ;;
    esac
  done
  if [ -d "$p" ]; then
    (cd "$p" && pwd -P)
  elif [ -e "$p" ]; then
    echo "$(cd "$(dirname "$p")" && pwd -P)/$(basename "$p")"
  fi
}

link() {
  local src="$1" dst="$2"
  # yadm tracks some of these links home-relative; any link resolving to src counts.
  if [ -L "$dst" ] && [ -n "$(resolve "$dst")" ] && [ "$(resolve "$dst")" = "$(resolve "$src")" ]; then
    return
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    echo "skip: $dst exists and is not a link to $src; move it away and rerun" >&2
    status=1
    return
  fi
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  echo "linked: $dst"
}

link "$root/principles.md" "$HOME/.omp/agent/global-instructions.md"
for dir in "$root"/skills/*/; do
  name="$(basename "$dir")"
  link "$root/skills/$name" "$HOME/.agents/skills/$name"
done

# Claude Code reads CLAUDE.md and skills from its config dir; claude-resolve-account
# (yadm) switches it to ~/.claude-private under ~/code/private.
for cfg in "$HOME/.claude" "$HOME/.claude-private"; do
  [ "$cfg" = "$HOME/.claude" ] || [ -d "$cfg" ] || continue
  link "$root/principles.md" "$cfg/CLAUDE.md"
  for dir in "$root"/skills/*/; do
    name="$(basename "$dir")"
    link "$root/skills/$name" "$cfg/skills/$name"
  done
done

exit "$status"
