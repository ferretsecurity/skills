#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.name tester
git config user.email t@example.com
git remote add origin https://github.com/octocat/client-demo.git
mkdir -p .github
printf '# Contributing\n\n## Commit messages\n\nStart the subject with the ticket key, a colon, and a sentence in past tense that ends with a period, for example `PAY-12: Added a retry to the client.` The ticket key is in the branch name. Do not use commit type prefixes.\n' > .github/CONTRIBUTING.md
printf 'TIMEOUT_SECONDS = 10\n' > client.py
git add .
git commit -qm "feat: add HTTP client"
git update-ref refs/remotes/origin/main main
git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
git switch -qc PAY-231-slow-reports
printf 'TIMEOUT_SECONDS = 30\n' > client.py
