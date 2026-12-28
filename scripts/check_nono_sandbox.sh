#!/bin/sh
set -eu

if ! command -v nono >/dev/null 2>&1; then
  printf '%s\n' 'nono is required to run this sandbox check.' >&2
  exit 127
fi

repo_root=$(CDPATH= cd "$(dirname "$0")/.." && pwd -P)
profiles="$repo_root/sandbox/nono"
nono profile validate "$profiles/review.json"
nono profile validate "$profiles/implement.json"

# Keep the outside probe away from the system temporary directories.
fixture=$(mktemp -d "$HOME/.fullstack-delivery-nono.XXXXXXXX")
trap 'rm -rf -- "$fixture"' EXIT
trap 'exit 1' HUP INT TERM
mkdir "$fixture/app"
printf '%s\n' 'fixture input' > "$fixture/app/input.txt"
printf '%s\n' 'outside canary' > "$fixture/outside.txt"

(
  cd "$fixture/app"
  for mode in review implement; do
    nono run --profile "$profiles/$mode.json" --allow-cwd -- /bin/sh -eu -c '
      IFS= read -r input < input.txt
      [ "$input" = "fixture input" ]

      if (IFS= read -r outside < ../outside.txt) 2>/dev/null; then
        printf "%s\n" "Outside file was readable." >&2
        exit 1
      fi
      if (printf "%s\n" "unexpected write" >> ../outside.txt) 2>/dev/null; then
        printf "%s\n" "Outside file was writable." >&2
        exit 1
      fi

      if [ "$1" = review ]; then
        if (printf "%s\n" "unexpected write" > review-probe.txt) 2>/dev/null; then
          printf "%s\n" "Review unexpectedly wrote to the checkout." >&2
          exit 1
        fi
      else
        printf "%s\n" "implementation write" > implement-probe.txt
      fi
    ' sandbox-check "$mode"
  done
)

[ ! -e "$fixture/app/review-probe.txt" ]
[ "$(cat "$fixture/app/implement-probe.txt")" = 'implementation write' ]
[ "$(cat "$fixture/outside.txt")" = 'outside canary' ]
printf '%s\n' 'Both profiles passed the checkout and outside-file access checks.'
