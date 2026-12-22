#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.name tester
git config user.email t@example.com
git remote add origin https://github.com/octocat/summarize-demo.git

cat > summarize.sh <<'SH'
#!/usr/bin/env bash
set -euo pipefail
version=1.2.0

if [[ "${1:-}" == "--version" ]]; then
  echo "$version"
  exit 0
fi

output=text
if [[ "${1:-}" == "--output" ]]; then
  output=$2
  shift 2
fi

words=$(wc -w < "$1")

if [[ "$output" == json ]]; then
  printf '{"words": %d, "lines": %d}\n' "$words" "$line_count"
else
  printf 'words: %d\n' "$words"
fi
SH
printf '# summarize\n\n`bash summarize.sh <file>` counts the words in a file. `bash summarize.sh --output json <file>` prints the word and line counts as JSON.\n' > README.md
printf 'one two three\nfour five\n' > sample.txt

git add -A
git commit -qm "feat: add word summary"
git update-ref refs/remotes/origin/main main
git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
