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
git tag -a v1.0.0 -m "Release v1.0.0"
merge_change feat/lines 11 lines.py 'def lines(s):\n    return len(s.splitlines())\n' "feat: add line counter" \
  "$(printf 'feat: add line counter\n\nRelease note: You can now count the lines of a text with `lines()`.')"
merge_change fix/empty 12 tally.py 'def count(s):\n    return len((s or "").split())\n' "fix: accept a missing input" \
  "$(printf 'fix: accept a missing input\n\nRelease note: `count()` no longer crashes when the input is missing.')"
merge_change ci/checks 13 .github/workflows/check.yml 'on: push\njobs: {}\n' "ci: add a check workflow" \
  "$(printf 'ci: add a check workflow\n\nRelease note: None')"
merge_change test/count 14 test_tally.py 'from tally import count\n\ndef test_count():\n    assert count("a b") == 2\n' "test: cover the word counter" \
  "test: cover the word counter"
git update-ref refs/remotes/origin/main main
git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
