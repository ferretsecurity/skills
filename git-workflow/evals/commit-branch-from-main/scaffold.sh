#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.name tester
git config user.email t@example.com
printf 'def count(s):\n    return len(s.split())\n' > wc.py
git add wc.py
git commit -qm "feat: add word counter"
printf 'def count(s):\n    return len(s.split())\n\ndef lines(s):\n    return len(s.splitlines())\n' > wc.py
