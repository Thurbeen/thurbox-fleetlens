#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

demo=demo/record.sh
status=0

git rev-parse --git-dir >/dev/null 2>&1 || {
  echo "FAIL: not a git checkout, nothing to scan" >&2
  exit 1
}

fail() {
  echo "FAIL: $*" >&2
  status=1
}

while IFS= read -r path; do
  fail "commits media, which belongs in a release asset: $path"
done < <(git ls-files | grep -i -E '\.(png|jpe?g|gif|webp|bmp|tiff?|mp4|webm|mov|mkv|avi|cast)$|^(media|captures)/' || true)

if [ -f "$demo" ]; then
  grep -q '"theme": "doom"' "$demo" || fail "$demo does not set the thurbox theme to doom"
  ! grep -n -E '\$\{?THEME\b' "$demo" || fail "$demo reads the theme from a variable"
fi

[ "$status" = 0 ] && echo "no media committed, the demo records in doom"
exit "$status"
