#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.name tester
git config user.email t@example.com
git remote add origin https://github.com/octocat/wordcount-demo.git
mkdir -p .github
printf '## Summary\n\n_What changed and why._\n\n## Related issues\n\n_Issue numbers, or "None"._\n\n## Testing\n\n_How you tested it._\n\n## Checklist\n\n- [ ] I have signed the contributor license agreement.\n- [ ] I tested this on the staging server.\n' > .github/pull_request_template.md
printf 'def count(s):\n    return len(s.split())\n' > wc.py
git add .
git commit -qm "feat: add word counter"
git switch -qc feat/lines
printf 'def count(s):\n    return len(s.split())\n\ndef lines(s):\n    return len(s.splitlines())\n' > wc.py
git commit -qam "feat: add line counter" -m "Reports need the number of lines. This is the first part of issue #41. Words per line comes later."
git switch -q main
printf 'CACHE = {}\n' > cache.py
git add cache.py
git commit -qm "feat: add result cache"
git update-ref refs/remotes/origin/main main
git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
git switch -q feat/lines
