#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.name tester
git config user.email t@example.com
git remote add origin https://github.com/octocat/tally-demo.git

# merge_change <branch> <pr-number> <path> <content> <commit-message> <merge-body>
merge_change() {
  git switch -qc "$1"
  mkdir -p "$(dirname "$3")"
  printf '%b' "$4" > "$3"
  git add "$3"
  git commit -qm "$5"
  git switch -q main
  git merge -q --no-ff "$1" -m "Merge pull request #$2 from octocat/$1" -m "$6"
}

printf 'def count(s):\n    return len(s.split())\n' > tally.py
git add tally.py
git commit -qm "feat: add word counter"
git tag -a v0.3.0 -m "Release v0.3.0"
merge_change feat/lines 41 lines.py 'def lines(s):\n    return len(s.splitlines())\n' "feat: add line counter" \
  "$(printf 'feat: add line counter\n\nRelease note: You can now count the lines of a text with `lines()`.')"
merge_change fix/empty 42 tally.py 'def count(s):\n    return len((s or "").split())\n' "fix: accept a missing input" \
  "$(printf 'fix: accept a missing input\n\nRelease note: `count()` no longer crashes when the input is missing.')"
git update-ref refs/remotes/origin/main main
git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
