---
name: writing-prs
description: Write a GitHub pull request title and description from the repository's pull request template. Use when opening a pull request, or writing or revising a pull request description.
---

# Writing pull requests

A pull request description is written for its reviewer, and for anyone who later reads the merged commit.
The sections come from the pull request template. This skill is the procedure for filling them.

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
1. Run `git fetch origin <base>`, so the comparison uses the base branch as it is on the remote.
1. List the commits and files: `git log --oneline origin/<base>..HEAD` and `git diff --stat origin/<base>..HEAD`.
1. Find the issue it fixes or updates, if any.
1. List each check you ran in this session and what you saw. If you ran none, ask the user whether to run the tests, and name the command from `CONTRIBUTING.md`.
1. Read the repository's pull request checklist, if `CONTRIBUTING.md` has one.

Done when: you can name the reason for every file in the diff.

### 3. Fill the template

- Keep the template's headings and their order.
- Under each heading, follow its hint, then replace the hint with your text.
- When a section does not apply, write one line that says why. Delete a section only when its hint says it is optional.
- Scale the text to the change: one sentence for a one-line fix, tables for many files or commits.
- Under the section about checks, list the commands you ran and what you saw. Leave out what CI runs.
- If the `writing-docs` skill is installed, read only its "Writing rules" section, and apply those rules to the text. Don't run its steps or change any file.

Done when: no hint text is left, and every section has content or a reason.

### 4. Write the title

Match the form of the base branch's recent commit subjects: `git log --no-merges --format=%s -20 origin/<base>`.
Keep the title to 72 characters or fewer. With squash merge, it becomes the commit subject on the base branch.

Done when: the title has the same form as the recent subjects and 72 characters or fewer.

### 5. Check every claim

Check every number, command, path, commit hash, and link in the title and body against its source.
Run the command, count again, or open the file.
Fix or delete each claim you cannot check.

Done when: you checked each claim in this session.

### 6. Hand over

Show the user the title and the body.
Open the pull request only when the user asks.
Write the body to a file outside the repository, for example in a temporary directory, so it is not committed:

```shell
gh pr create --base <base> --title "<title>" --body-file <file>
```

To revise an open pull request, show the user the new title and body, and update it only when the user asks:

```shell
gh pr edit <number> --title "<title>" --body-file <file>
```

Done when: the user has the title and body, or the pull request is open at their request.
