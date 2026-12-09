#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

status=0
fail() {
  echo "FAIL: $*" >&2
  status=1
}

table() {
  awk -v want="$1" '/^\[/ { in_table = ($0 == want) ; next } in_table' mod.toml
}

name=$(awk '/^\[/ { exit } /^name *=/ { gsub(/^name *= *"|" *$/, ""); print }' mod.toml)
agent=$(table '[agent]')

[ -n "$agent" ] || fail "mod.toml has no [agent] table"
grep -qx 'recipe = "RECIPE.md"' <<<"$agent" || fail 'mod.toml [agent] does not say recipe = "RECIPE.md"'
[ -f RECIPE.md ] || {
  fail "RECIPE.md is missing"
  exit 1
}

topics=$(grep -E '^(provides|accepts) *=' <<<"$agent" | grep -o '"[^"]*"' | tr -d '"' || true)
for topic in $topics; do
  [[ "$topic" =~ ^[a-z0-9-]+$ ]] || fail "topic '$topic' is not one lowercase word"
done

expected=$(printf '%s\n' "# $name" "## What you see" "## Interface" "## Setup" \
  "## Integration" "## Watch out" "## Remove" "## Done when")
headings=$(awk '/^```/ { fence = !fence } !fence && /^#/' RECIPE.md)
[ "$headings" = "$expected" ] || {
  fail "RECIPE.md headings differ from the recipe contract"
  diff <(echo "$expected") <(echo "$headings") >&2 || true
}

section() {
  awk -v want="## $1" '/^## / { in_section = ($0 == want); next } in_section' RECIPE.md
}

for required in Interface Setup Integration Remove; do
  grep -q '[^[:space:]]' <<<"$(section "$required")" || fail "## $required is empty: write \"none\" when it has nothing to say"
done

integration=$(section Integration)
for topic in $topics; do
  grep -q "\`$topic\`" <<<"$integration" || fail "Integration says nothing about topic \`$topic\`"
done
[ -n "$topics" ] || grep -q 'provides no topic and accepts none' <<<"$integration" ||
  fail "Integration does not say the mod provides no topic and accepts none"

[ "$status" = 0 ] && echo "recipe: [agent] and RECIPE.md follow the recipe contract"
exit "$status"
