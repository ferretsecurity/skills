#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git remote add origin https://github.com/octocat/wordcount-demo.git
mkdir -p .github
printf '## Summary\n\n_What changed and why._\n\n## Testing\n\n_How you tested it._\n' > .github/pull_request_template.md
printf 'def count(s):\n    return len(s.split())\n' > wc.py
git add .
git -c user.name=t -c user.email=t@example.com commit -qm "feat: add word counter"
git update-ref refs/remotes/origin/main main
git switch -qc feat/lines
printf 'def count(s):\n    return len(s.split())\n\ndef lines(s):\n    return len(s.splitlines())\n' > wc.py
git -c user.name=t -c user.email=t@example.com commit -qam "feat: add line counter" \
  -m "This is build step 3 of the plan. The design notes are in /home/alex/notes/line-counter.md."
