#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
cat > wordcount.py <<'PY'
"""Count words, lines, or characters in a file."""
import argparse
import sys


def main() -> int:
    parser = argparse.ArgumentParser(description="Count words, lines, or characters in a file.")
    parser.add_argument("path", help="file to read, or - for standard input")
    parser.add_argument("--lines", action="store_true", help="count lines instead of words")
    parser.add_argument("--chars", action="store_true", help="count characters instead of words")
    args = parser.parse_args()
    text = sys.stdin.read() if args.path == "-" else open(args.path, encoding="utf-8").read()
    if args.lines:
        print(len(text.splitlines()))
    elif args.chars:
        print(len(text))
    else:
        print(len(text.split()))
    return 0


if __name__ == "__main__":
    sys.exit(main())
PY
printf 'one two three\nfour five six\n' > sample.txt
git add .
git -c user.name=t -c user.email=t@example.com commit -qm "feat: add wordcount"
