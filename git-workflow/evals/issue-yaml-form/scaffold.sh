#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.name tester
git config user.email t@example.com
git remote add origin https://github.com/octocat/convert-demo.git

mkdir -p .github/ISSUE_TEMPLATE
cat > .github/ISSUE_TEMPLATE/bug.yml <<'YML'
name: Bug report
description: Something does not work
title: "[Bug]: "
body:
  - type: markdown
    attributes:
      value: "Thanks for the report. Start 'What went wrong' with a line that names the part, for example `Part: docs`. The parts are `cli` and `docs`."
  - type: textarea
    attributes:
      label: What went wrong
    validations:
      required: true
  - type: textarea
    attributes:
      label: Command you ran
      render: shell
    validations:
      required: true
  - type: input
    attributes:
      label: Tool version
    validations:
      required: true
  - type: dropdown
    attributes:
      label: Operating system
      options:
        - Linux
        - macOS
        - Other
    validations:
      required: true
  - type: dropdown
    attributes:
      label: Architecture
      multiple: true
      options:
        - x86_64
        - arm64
        - Other
    validations:
      required: true
  - type: textarea
    attributes:
      label: Screenshots
    validations:
      required: false
YML
cat > convert.sh <<'SH'
#!/usr/bin/env bash
# Usage: convert.sh <input-file> <output-file>
# Version 2.0.1
tr a-z A-Z < $1 > $2
SH
printf '# convert\n\n`bash convert.sh <input-file> <output-file>` writes the input file in upper case.\n' > README.md

git add -A
git commit -qm "feat: add converter"
git update-ref refs/remotes/origin/main main
git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
