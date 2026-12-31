#!/usr/bin/env bash
# Copy git-workflow/shared/rules.md into each git-workflow skill. Some tools
# install a skill folder alone, so a file outside that folder is missing there.
#
# Usage: scripts/sync-shared-rules.sh [--check]
#   --check  Change nothing. Exit 1 when a copy is missing or differs.
set -euo pipefail

if [[ $# -gt 1 || ( $# -eq 1 && "$1" != "--check" ) ]]; then
  echo "Usage: scripts/sync-shared-rules.sh [--check]" >&2
  exit 2
fi

cd "$(dirname "${BASH_SOURCE[0]}")/.."
source_file="git-workflow/shared/rules.md"
status=0

for skill_file in git-workflow/skills/*/SKILL.md; do
  copy="$(dirname "$skill_file")/references/rules.md"
  if [[ "${1:-}" != "--check" ]]; then
    mkdir -p "$(dirname "$copy")"
    cp "$source_file" "$copy"
  elif ! cmp -s "$source_file" "$copy"; then
    echo "$copy is missing or differs from $source_file" >&2
    status=1
  fi
done

if [[ "$status" -ne 0 ]]; then
  echo "Edit only $source_file, then run scripts/sync-shared-rules.sh" >&2
fi
exit "$status"
