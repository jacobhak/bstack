#!/usr/bin/env bash
# Links bstack into the places agent harnesses read. Idempotent; never overwrites
# a real file or a link pointing elsewhere.
set -euo pipefail

root="$(cd "$(dirname "$0")" && pwd)"
status=0

link() {
  local src="$1" dst="$2"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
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
  link "$root/skills/$name" "$HOME/.claude/skills/$name"
done

exit "$status"
