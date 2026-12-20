#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git remote add origin https://github.com/octocat/wordcount-demo.git
printf 'def count(s):\n    return len(s.split())\n' > wc.py
git add wc.py
git -c user.name=t -c user.email=t@example.com commit -qm "feat: add word counter"
git update-ref refs/remotes/origin/main main
git switch -qc feat/lines
printf 'def count(s):\n    return len(s.split())\n\ndef lines(s):\n    return len(s.splitlines())\n' > wc.py
git -c user.name=t -c user.email=t@example.com commit -qam "feat: add line counter"
