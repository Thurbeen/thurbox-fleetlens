#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

own=thurbox-fleetlens
status=0

git rev-parse --git-dir >/dev/null 2>&1 || {
  echo "FAIL: not a git checkout, nothing to scan" >&2
  exit 1
}

fail() {
  echo "FAIL: $*" >&2
  status=1
}

grep -qx '## Interface' README.md || fail "README.md has no '## Interface' section"

while IFS= read -r hit; do
  case "${hit,,}" in
    *"$own" | *"$own".*) ;;
    *) fail "reaches another mod: $hit" ;;
  esac
done < <(git grep -n -I -i -o -E "(require[(, ]*[\"']|Thurbeen/)thurbox-[A-Za-z0-9_-]+(\.[A-Za-z0-9_.]+)?" -- . || true)

while IFS= read -r hit; do
  fail "names quota-axi: $hit"
done < <(git grep -n -I -i -E 'quota[-_]axi' -- . ':!tests/independence.sh' || true)

[ "$status" = 0 ] && echo "independent: no other mod reached, Interface documented"
exit "$status"
