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

printf 'def count(s, csv=False):\n    n = len(s.split())\n    return f"words,{n}" if csv else n\n' > tally.py
printf '# tally\n\n`count(text)` counts words. `count(text, csv=True)` returns a CSV row.\n' > README.md
git add .
git commit -qm "feat: add word counter"
git tag -a v1.2.0 -m "Release v1.2.0"
merge_change feat/drop-csv 21 tally.py 'def count(s):\n    return len(s.split())\n' \
  "$(printf 'feat!: remove the csv option\n\nBREAKING CHANGE: count() no longer accepts csv=True.')" \
  "feat!: remove the csv option"
git update-ref refs/remotes/origin/main main
git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
