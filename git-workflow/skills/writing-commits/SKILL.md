---
name: writing-commits
description: Write git commit messages, split changes into commits, and name branches. Use when committing changes, writing or revising a commit message, or creating a branch for a change.
---

# Writing commits

Before step 1, read `references/rules.md` in this skill's base directory and follow it.

## Steps

To reword the last commit, do steps 1, 4, 5, and 6 with `git commit --amend --only -F <file>`. If it is pushed, ask first (rule 8).

### 1. Read the repository's rules

Follow rule 1. Before you draft, run these commands. Read the listed files in the root, `.github/`, `docs/`, and the folders above your changed files. Skip the others:

```shell
git ls-files ':(icase)*contributing*' '*AGENTS.md' '*CLAUDE.md' '*commitlint*' '*.gitmessage' '*.gitlint' '*.cz.*' '.husky/commit-msg'
git config --local commit.template
```

Also check for a `commitlint` key in `package.json`, also in the package you change, and a `commit-msg` hook in the folder `git rev-parse --git-path hooks` prints.

Without a written rule, read `git log --no-merges --format=%s -20`. When it shows a different pattern, do three things in your final reply, even when you commit without asking: name the pattern, ask which to follow, and suggest writing the choice into `CONTRIBUTING.md`. History can suggest a scope word, never the format.

Done when: you know which rule or default each message follows.

### 2. Choose the branch

Run `git branch --show-current`. Find the default branch with `git symbolic-ref --short refs/remotes/origin/HEAD`, else `gh repo view --json defaultBranchRef`, or ask.

- On the default branch: create a branch before you commit: `git switch -c <type>/<short-topic>`, for example `fix/empty-config`. A written branch rule wins. If the default branch has unpushed commits, say that the new branch includes them. Do not move it.
- No commits yet: commit to the current branch.
- Detached `HEAD`: if a rebase or bisect is running, stop and tell the user. Otherwise create a branch.

Commit to the default branch only when the user says so. Note `git rev-parse HEAD` as `<base>`.

Done when: you are on the branch that gets the commits, and you know `<base>`, if there is one.

### 3. Plan the split

Run `git status`, `git diff --cached`, and `git diff`, and read untracked files. `git diff` alone leaves out staged changes. Group all changes by purpose:

- One purpose per commit. One logical change across many files is one commit.
- Put a move or rename in its own commit, with only the path and import updates it needs to build. Put other edits to the file in a later commit.
- Each commit builds and passes the tests.
- A test and the fix it checks go in one commit.

When staged changes belong to different commits, tell the user and unstage them with `git reset`, which keeps the files. Never run it during a merge or cherry-pick.
Stage explicit paths. For part of a file, save `git diff <path>`, keep only the wanted hunks, and run `git apply --cached <patch>`. `git add -p` needs a terminal.
Never stage unrelated files, secrets, or unwanted generated files (rule 7).

Fix review comments in a new commit. Unless the repository squash-merges, make it with `git commit --fixup <commit>`. Fold it once, just before the merge, with the user's OK (rule 8):

```shell
GIT_SEQUENCE_EDITOR=: git rebase -i --autosquash "$(git merge-base origin/<target> HEAD)"
```

`<target>` is the branch that the pull request merges into. Do not fold a branch with merge commits: the rebase flattens them.

Done when: every change belongs to one planned commit, or you said why it stays out.

### 4. Write each message

A written rule wins. Without one, use the bundled format in `references/commit-format.md` in this skill's base directory.

Done when: each message follows the written rule, or the bundled format when there is none.

### 5. Add trailers

A written rule wins. Without one:

- `Refs: #<n>` for a related issue. Do not use closing keywords such as `Fixes` in a commit. They go in the pull request.
- `BREAKING CHANGE: <what breaks, and what to do instead>`, plus `!` after the type. Put it in its own paragraph. Keep all other trailers together in the last paragraph, because git reads only that one.
- Never add or remove AI attribution markers. Claude Code's `attribution` setting and the repository's rules decide.
- `Co-authored-by:` only for a person, and only when the user asks.
- `Signed-off-by:` only when the repository requires it and the user asks (rule 8).
- `CVE-ID:` or `GHSA-ID:` only as rule 10 allows.

Done when: each trailer in the messages has a reason from the written rule or this list.

### 6. Show and commit

Follow rule 2. Show the user the branch, the split (the files in each commit), and each full message.
Commit only after the user says OK.
When the request says to commit without asking, commit first, then show the result.

When `CONTRIBUTING.md` names a test command, run it once before the first commit.
Write each message to a temporary file outside the repository, and commit with `git commit -F <file>`.

- Before each commit, check `git diff --cached --stat`. After it, check `git show --stat`, because a hook can add files.
- If a hook stops the commit, read its output. If it reformatted files of this commit, stage those changes and commit again.
- If signing fails, tell the user. Do not turn signing off.

After a split of code changes, test each commit: `git rebase --exec '<test command>' <base>`. It needs a clean tree. If it stops, run `git rebase --abort` and tell the user which commit fails.

After the last commit, show `git log --oneline <base>..HEAD`, without a range in a new repository.
Never push unless the user asks.

Done when: the user has seen the branch, the split, and the messages, and `git log` shows the commits you planned.
