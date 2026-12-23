#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.name tester
git config user.email t@example.com
git remote add origin https://github.com/octocat/logcut-demo.git

manifest() { # <minimum node major> <dev dependency version>
  printf '{\n  "name": "logcut",\n  "version": "1.2.0",\n  "bin": "cli.js",\n  "engines": { "node": ">=%s" },\n  "devDependencies": { "eslint": "%s" }\n}\n' "$1" "$2" > package.json
}

manifest 18 '^8.0.0'
printf '#!/usr/bin/env node\nconsole.log(process.argv[2]);\n' > cli.js
git add .
git commit -qm "feat: add log filter"
git tag -a v1.2.0 -m "Release v1.2.0"

git switch -qc feat/json
printf '#!/usr/bin/env node\nconst a = process.argv.slice(2);\nconsole.log(a.includes("--json") ? JSON.stringify(a) : a[0]);\n' > cli.js
git commit -qam "feat: add --json output"
git switch -q main
git merge -q --no-ff feat/json -m "Merge pull request #7 from octocat/feat/json" -m "$(printf 'feat: add --json output\n\nRelease note: `--json` prints the result as JSON.')"

manifest 20 '^9.0.0'
git commit -qam "chore: bump tooling"

git update-ref refs/remotes/origin/main main
git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
