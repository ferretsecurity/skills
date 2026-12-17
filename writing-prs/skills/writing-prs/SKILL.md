---
name: writing-prs
description: Write a pull request title and description from the repository's pull request template. Use when opening a pull request, or writing or revising a pull request description.
---

# Writing pull requests

A pull request description is written for its reviewer, and for anyone who later reads the merged commit.
The sections come from the pull request template. This skill is the procedure for filling them, so it names no sections itself.

## Steps

### 1. Find the template

Look in the repository first. GitHub reads the first of these, with any letter case:

1. `.github/pull_request_template.md`
1. `pull_request_template.md`
1. `docs/pull_request_template.md`
1. A file in `.github/PULL_REQUEST_TEMPLATE/`. If there are several, ask the user which one.

If the repository has none, GitHub uses the organization default.
Get `<owner>` from `git remote get-url origin`, then read the same paths from the owner's `.github` repository, for example:

```shell
curl -sfL "https://raw.githubusercontent.com/<owner>/.github/HEAD/pull_request_template.md"
```

If neither has a template, ask the user which sections to use.

Done when: you have the template text and know which file it came from.

### 2. Collect the facts

1. Find the base branch the pull request merges into. If it is unclear, ask.
1. List the commits and files: `git log --oneline <base>..HEAD` and `git diff --stat <base>..HEAD`.
1. Find the issue it fixes or updates, if any.
1. Note each check you ran and what you saw. Run the project's tests now if nothing has run since the last commit.
1. Read the repository's pull request checklist, if `CONTRIBUTING.md` has one.

Done when: you can name the reason for every file in the diff.

### 3. Fill the template

- Keep the template's headings and their order.
- Under each heading, follow its hint, then replace the hint with your text.
- When a section does not apply, write one line that says why. Delete a section only when its hint says it is optional.
- Scale the text to the change: one sentence for a one-line fix, tables for many files or commits.
- Under the section about checks, list the commands you ran and what you saw. Leave out what CI runs.
- If the `writing-docs` skill is installed, apply its writing rules to the text.

Done when: no hint text is left, and every section has content or a reason.

### 4. Write the title

Match the form of the base branch's recent commit subjects: `git log --format=%s -20 <base>`.
Keep the title to 72 characters or fewer. With squash merge, it becomes the commit subject on the base branch.

Done when: the title has the same form as the recent subjects and 72 characters or fewer.

### 5. Check every claim

Check every number, command, path, commit hash, and link in the title and body against its source.
Run the command, count again, or open the file.
Fix or delete each claim you cannot check.

Done when: you checked each claim in this session.

### 6. Hand over

Show the user the title and the body.
Open the pull request only when the user asks, with the body in a file:

```shell
gh pr create --title "<title>" --body-file <file>
```

Done when: the user has the title and body, or the pull request is open at their request.
