#!/usr/bin/env bash
# Every SKILL.md has YAML frontmatter that parses, with `name` equal to its
# directory and a non-empty `description` of at most 300 characters.
# Harnesses skip a skill whose frontmatter does not parse, and every
# description is loaded into every session.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd -P)"

if command -v ruby >/dev/null 2>&1; then
  check() {
    ruby -ryaml -e '
      fm = File.read(ARGV[0])[/\A---\n(.*?)\n---\n/m, 1] or abort "no frontmatter"
      h = YAML.safe_load(fm)
      abort "name #{h["name"].inspect} != #{ARGV[1]}" unless h["name"] == ARGV[1]
      d = h["description"].to_s.strip
      abort "empty description" if d.empty?
      abort "description is #{d.length} chars, max 300" if d.length > 300
    ' "$1" "$2"
  }
elif python3 -c 'import yaml' 2>/dev/null; then
  check() {
    python3 - "$1" "$2" <<'PY'
import re, sys, yaml
m = re.match(r"---\n(.*?)\n---\n", open(sys.argv[1]).read(), re.S)
if not m: sys.exit("no frontmatter")
h = yaml.safe_load(m.group(1))
if h.get("name") != sys.argv[2]: sys.exit(f"name {h.get('name')!r} != {sys.argv[2]}")
d = str(h.get("description", "")).strip()
if not d: sys.exit("empty description")
if len(d) > 300: sys.exit(f"description is {len(d)} chars, max 300")
PY
  }
else
  echo "FAIL: needs ruby or python3 with PyYAML to parse frontmatter" >&2
  exit 1
fi

fail=0
for f in "$root"/skills/*/SKILL.md; do
  name="$(basename "$(dirname "$f")")"
  if out="$(check "$f" "$name" 2>&1)"; then
    echo "ok: $name"
  else
    echo "FAIL: $name: $out"
    fail=1
  fi
done
exit "$fail"
