#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.name tester
git config user.email t@example.com
printf 'def count(s):\n    return len(s.split())\n' > wc.py
printf '# wordcount\n\nCounts words.\n' > README.md
git add .
git commit -qm "feat: add word counter"
git switch -qc refactor/rename-module
git mv wc.py counter.py
printf '# wordcount\n\nCounts words.\n\nRun `python3 -c "import counter"` to use it.\n' > README.md
