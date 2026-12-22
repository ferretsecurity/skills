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
merge_change docs/contributing 31 CONTRIBUTING.md '# Contributing\n\nOpen a pull request against main.\n' "docs: add a contributor guide" \
  "docs: add a contributor guide"
merge_change ci/checks 32 .github/workflows/check.yml 'on: push\njobs: {}\n' "ci: add a check workflow" \
  "ci: add a check workflow"
git update-ref refs/remotes/origin/main main
git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
