---
name: pr
description: Write a GitHub pull request title, description, and fields from the repository's pull request template. Use when opening a pull request, or writing or revising a pull request description.
---

# Writing pull requests

A pull request description is written for its reviewer, and for anyone who later reads the merged commit.
The sections come from the pull request template. This skill is the procedure for filling them.

Before step 1, read `${CLAUDE_PLUGIN_ROOT}/shared/rules.md` and follow it. The rule numbers below refer to that file.

## Steps

### 1. Find the template

On another host, such as GitLab, ask the user where the template is, and skip the `gh` commands.
Look in the repository first. GitHub reads the first of these, with any letter case:

1. `.github/pull_request_template.md`
1. `pull_request_template.md`
1. `docs/pull_request_template.md`
1. A file in `.github/PULL_REQUEST_TEMPLATE/`. If there are several, ask the user which one.

If the repository has none, GitHub uses the organization default.
Get `<owner>` from `git remote get-url origin`, then read each of the paths above from the owner's `.github` repository.
With `gh`, which can also read private repositories:

```shell
gh api "repos/<owner>/.github/contents/<path>" --jq .content | base64 -d
```

Without `gh`, use `curl -sfL "https://raw.githubusercontent.com/<owner>/.github/HEAD/<path>"`.
When `gh` reports `Not Found` for every path, the organization has no template.
When `gh` fails with another error, tell the user that the organization template could not be read. `curl` reports a private repository as not found, so when `curl` finds nothing, say that it cannot read private repositories.
In these two failure cases, the organization can have a template you cannot see: ask the user whether to use the bundled template.

If neither has a template, or the user on another host has none, use the bundled template: `assets/pull_request_template.md` in this skill's base directory. In your report, say that the sections came from it.

Done when: you have the template text and know which file it came from.

### 2. Collect the facts

1. Find the base branch the pull request merges into. If it is unclear, ask.
1. Run `git fetch origin <base>`, so the comparison uses the base branch as it is on the remote. If SSH fails, follow rule 11.
1. List the commits and files: `git log --oneline origin/<base>..HEAD` and `git diff --stat origin/<base>..HEAD`.
1. Find the issue it fixes or updates, if any. Write `Fixes #<n>` when the pull request merges into the default branch, else `Refs #<n>`. Write "None" when there is no issue.
1. List each check you ran in this session and what you saw. If you ran none, ask the user whether to run the tests, and name the command from `CONTRIBUTING.md`.
1. Read the repository's pull request checklist, if `CONTRIBUTING.md` has one.

Done when: you can name the reason for every file in the diff.

### 3. Fill the template

- Keep the template's headings and their order.
- Under each heading, follow its hint, then replace the hint with your text.
- When a section does not apply, write one line that says why.
- If the template has a "Release note" section, write one line for users who upgrade, or "None". Never delete that section: "None" tells the release skill that the change has no user effect.
- Delete any other section only when its hint says it is optional.
- Scale the text to the change: one sentence for a one-line fix, tables for many files or commits.
- Under the section about checks, list the commands you ran and what you saw. Leave out what CI runs. When the pull request adds a test for a bug, say that the test fails without the fix.
- Apply the writing rules in rule 9.

Done when: no hint text is left, and every section has content or a reason.

### 4. Write the title

Follow rule 1:

1. A written rule wins: `CONTRIBUTING.md`, `AGENTS.md`, or a commitlint config.
1. Without one, use the bundled default: a Conventional Commits subject, `<type>(<scope>): <subject>`. The scope is optional. Write the subject in the imperative, start it in lowercase, and end it without a period. Add `!` after the type for a breaking change.
1. The types are `feat`, `fix`, `perf`, `refactor`, `docs`, `test`, `build`, `ci`, `chore`, `revert`, and `style`.
1. Read `git log --no-merges --format=%s -20 origin/<base>` only as a signal. When it shows a clear different pattern, tell the user once and ask which to follow. Then suggest writing the choice into `CONTRIBUTING.md`.

Keep the title to 72 characters or fewer. With squash merge, it becomes the commit subject on the base branch, and longer subjects are cut off in git tools.

Done when: the title follows the written rule or the default, and has 72 characters or fewer.

### 5. Propose fields

Propose a field only when the repository already uses it. Check `CONTRIBUTING.md`, `CODEOWNERS`, and recent merged pull requests:

```shell
gh pr list --state merged --limit 20 --json labels,assignees,milestone,projectItems,latestReviews
```

Show each proposed field in the draft.

- Reviewers: take them from `CODEOWNERS` or `CONTRIBUTING.md`.
- Labels: use only labels that exist (`gh label list`), and read their descriptions. Ask the user when a description is missing or a needed label does not exist. Never create labels or milestones.
- Draft: mark the pull request as a draft only when the user says it is not ready.
- Assignee, milestone, and project: set them only when recent pull requests use them.
- Auto-merge: never enable it unless the user asks.

Done when: each field is in the draft, or you wrote that the repository does not use it.

### 6. Check claims and private content

Follow rule 3 for the title and the body.

Then apply rule 7 to the title, the body, and the commits of the branch. Look for secrets, personal details, local paths, and internal URLs. Run this command, even when you already read the diff. It shows each commit message in full, and its diff:

```shell
git log -p origin/<base>..HEAD
```

When a commit message or a diff has such content, tell the user before the pull request opens. Do not rewrite history without asking (rule 8).

Done when: you checked each claim in this session, and the user knows about each problem in the commits.

### 7. Hand over

Follow rule 2. Show the user the title, the body, the fields, and each problem from step 6.
Open the pull request only when the user asks.
Write the body to a file outside the repository, for example in a temporary directory, so it is not committed.

Before `gh pr create`, check that the remote branch has your commits:

```shell
git ls-remote origin refs/heads/<branch>
git rev-parse HEAD
```

The two hashes must be equal. When `ls-remote` prints no hash or another hash, ask the user before you push. Never force-push without asking (rule 8). If SSH fails, follow rule 11.

Then open the pull request:

```shell
gh pr create --base <base> --head <branch> --title "<title>" --body-file <file> --reviewer <login> --label <name> --draft
```

When the branch is on a fork, check the fork remote and pass `--head <owner>:<branch>`.
Pass only the flags for the fields you proposed. To revise an open pull request, show the user the new title and body, and update it only when the user asks:

```shell
gh pr edit <number> --title "<title>" --body-file <file> --add-reviewer <login> --add-label <name>
```

Done when: the user has the title, body, and fields, or the pull request is open at their request.
