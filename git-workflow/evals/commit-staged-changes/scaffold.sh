#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.name tester
git config user.email t@example.com
printf 'def count(text):\n    return len(text.split())\n' > wc.py
printf 'LOG_LEVEL = "warning"\n' > settings.py
git add .
git commit -qm "feat: add word counter"
git switch -qc fix/missing-input
printf 'LOG_LEVEL = "debug"\n' > settings.py
git add settings.py
printf 'def count(text):\n    return len((text or "").split())\n' > wc.py
