#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.name tester
git config user.email t@example.com
git remote add origin https://github.com/octocat/report-demo.git

mkdir -p docs
cat > report.py <<'PY'
import argparse
import json

parser = argparse.ArgumentParser()
parser.add_argument("path")
parser.add_argument("--format", choices=["text", "json"], default="text")
args = parser.parse_args()

with open(args.path) as handle:
    lines = handle.read().splitlines()

if args.format == "json":
    print(json.dumps({"lines": len(lines)}))
else:
    print(f"lines: {len(lines)}")
PY
printf '# report\n\n`python3 report.py <file>` counts the lines of a file. For all options, see [docs/options.md](docs/options.md).\n' > README.md
printf '# Options\n\n| Option | Default | What it does |\n|---|---|---|\n| `--format json` | `text` | Prints the result as JSON, so scripts can read it. |\n' > docs/options.md

git add -A
git commit -qm "feat: add line report"
git update-ref refs/remotes/origin/main main
git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
