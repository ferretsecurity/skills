---
name: commit
description: Write git commit messages, split changes into commits, and name branches. Use when committing changes, writing or revising a commit message, or creating a branch for a change.
---

# Writing commits

A commit message is written for the reviewer now and for the person who runs `git log` or `git blame` years later.
This skill is the procedure for choosing the branch, splitting the change, and writing each message.

Before step 1, read `${CLAUDE_PLUGIN_ROOT}/shared/rules.md` and follow it. The rule numbers below refer to that file.

## Steps

### 1. Read the repository's rules

Follow rule 1. Look for a written commit rule in:

- `CONTRIBUTING.md`, and `AGENTS.md` or `CLAUDE.md`
- A commitlint config: `commitlint.config.*` or `.commitlintrc*`
- A commit template: `.gitmessage`, or the value of `git config commit.template`

A written rule wins over the bundled format in step 4.

Without a written rule, read `git log --no-merges --format=%s -20` only as a signal.
When it shows a clear pattern that differs from the bundled format, tell the user once in your final reply. Do this even when you commit without asking. Ask which to follow, and suggest writing the choice into `CONTRIBUTING.md`.
History can suggest a scope word. It never picks the format.

Done when: you know which rule or default each message follows.

### 2. Choose the branch

Run `git branch --show-current` and find the default branch.
If you are on the default branch, propose a branch named `<type>/<short-topic>` and create it before you commit: `git switch -c <type>/<short-topic>`.

- `<type>` is a Conventional Commits type, for example `feat`, `fix`, or `docs`.
- `<short-topic>` is lowercase words joined by hyphens, for example `fix/empty-config`.
- A written branch rule in the repository wins.

Commit to the default branch only when the user says so.

Done when: you are on a branch that is not the default branch, or the user said to commit to the default branch.

### 3. Plan the split

Run `git status` and `git diff`. Group the changes by purpose:

- One purpose per commit. One logical change across many files is one commit.
- Put moves and renames in their own commit, so `git log --follow` and the review stay clear.
- Each commit builds and passes the tests.
- A test and the fix it checks go in one commit. The pull request says that the test fails without the fix.
- Fix review comments in a new commit. Fold them into the commit they belong to with `git commit --fixup <commit>` and `GIT_SEQUENCE_EDITOR=: git rebase -i --autosquash <base>` only once, just before the merge, and only with the user's OK (rule 8).

Stage each commit with `git add -p` or an explicit list of paths. Never stage unrelated files, secrets, or generated files you did not mean to include (rule 7).

Done when: every changed file belongs to exactly one planned commit.

### 4. Write each message

Use the bundled format in `references/commit-format.md` in this skill's base directory, unless step 1 found a written rule.
The subject completes "If applied, this commit will ___".

Done when: each message follows the written rule or the bundled format, and the subject has 72 characters or fewer.

### 5. Add trailers

- `Refs: #<n>` for a related issue. Do not use closing keywords such as `Fixes` in a commit. They go in the pull request.
- `BREAKING CHANGE: <what breaks, and what to do instead>`, plus `!` after the type.
- Never add or remove AI attribution markers. Claude Code's `attribution` setting and the repository's rules decide.
- `Co-authored-by:` only for a person, and only when the user asks.
- `Signed-off-by:` only when the repository requires it and the user asks (rule 8).
- `CVE-ID:` or `GHSA-ID:` only as rule 10 allows.

Done when: each trailer in the messages has a reason from this list.

### 6. Show and commit

Follow rule 2. Show the user the branch, the split (the files in each commit), and each full message.
Commit only after the user says OK.
When the request already says to commit without asking, for example "commit it, don't ask", commit first and show the result afterward.

Write each message to a file outside the repository, for example in a temporary directory, and commit with `git commit -F <file>`.
When `CONTRIBUTING.md` names a test command, run it before each commit.

After the last commit, show `git log --oneline <base>..HEAD`.
Never push unless the user asks.

Done when: the user has seen the branch, the split, and the messages, and `git log` shows the commits you planned.
