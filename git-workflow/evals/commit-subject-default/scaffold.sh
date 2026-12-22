#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.name tester
git config user.email t@example.com
printf 'def count(s):\n    return len(s.split())\n' > wc.py
git add wc.py
git commit -qm "Add word counter"
git switch -qc feat/lines
printf 'def count(s):\n    return len(s.split())\n\ndef lines(s):\n    return len(s.splitlines())\n' > wc.py
git commit -qam "Add line counter"
printf 'def count(s):\n    return len(s.split())\n\ndef lines(s):\n    return len(s.splitlines())\n\ndef chars(s):\n    return len(s)\n' > wc.py
