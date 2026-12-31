---
name: writing-prs
description: Write a GitHub pull request title, description, and fields from the repository's pull request template. Use when opening a pull request, or writing or revising a pull request description.
---

# Writing pull requests

A pull request description is written for its reviewer and for later readers of the merged commit.

Before step 1, read `references/rules.md` in this skill's base directory and follow it.

## Steps

### 1. Find the target and the base

1. Run `git remote -v`. `<remote>` is the repository that receives the pull request, `<owner>/<repo>`. `<push-remote>` holds your branch. Without a fork, both are usually `origin`. In a fork, `<remote>` is often `upstream`. Ask when it is unclear.
1. When the change fixes an unpublished vulnerability, apply rule 10 before you push or open anything.
1. Run `git status --short`. If the change is not committed, or you are on the default branch, use the `writing-commits` skill first.
1. Check for an open pull request: `gh pr list -R <owner>/<repo> --head <branch> --json number,headRepositoryOwner`. If yours exists, or the user names one, revise it. Read it first: `gh pr view <number> -R <owner>/<repo> --json title,body,baseRefName,isDraft,labels,assignees`. Keep text and ticked boxes that are still true.
1. `<base>` is the branch the pull request merges into, usually the default branch. A branch that starts from another open branch has that branch as its base. A revision keeps `baseRefName`. Check with `gh pr list -R <owner>/<repo>` and `git log --oneline --decorate`. Name the parent pull request in the body, and say that it merges first.

Done when: you know `<remote>`, `<push-remote>`, `<owner>/<repo>`, `<base>`, and whether a pull request exists, or you said that you cannot check.

### 2. Find the template

On GitLab, look in `.gitlab/merge_request_templates/`. On another host, ask the user where the template is. On both, skip the `gh` commands.
Look in the repository first. GitHub reads the first of these, with any letter case:

1. `.github/pull_request_template.md`
1. `pull_request_template.md`
1. `docs/pull_request_template.md`
1. A file in `.github/PULL_REQUEST_TEMPLATE/`. If there are several, ask the user which one.

If the repository has none, GitHub uses the template in the owner's `.github` repository. List it, then read the match from `.github/`, the root, or `docs/`:

```shell
gh api "repos/<owner>/.github/git/trees/HEAD?recursive=1" --jq '.tree[].path | select(test("pull_request_template"; "i"))'
gh api "repos/<owner>/.github/contents/<path>" --jq .content | base64 -d
```

No output, or `Not Found`, means that the organization has no template.
Without `gh`, use `curl -sfL "https://raw.githubusercontent.com/<owner>/.github/HEAD/<path>"` with each path above. `curl` cannot read private repositories, so say that when it finds nothing.
After a `curl` miss or another `gh` error, ask the user whether to use the bundled template.

If neither has a template, or the user on another host has none, use the bundled template: `assets/pull_request_template.md` in this skill's base directory. In your report, say that the sections came from it.

Done when: you have the template text and know which file it came from.

### 3. Collect the facts

1. Fetch the base: `git fetch <remote> +refs/heads/<base>:refs/remotes/<remote>/<base>`. If SSH fails, follow rule 11.
1. List the commits with two dots, and the files with three: `git log --oneline <remote>/<base>..HEAD` and `git diff --stat <remote>/<base>...HEAD`.
1. Find the related issue. Write `Fixes #<n>` only when this pull request fully solves it and merges into the default branch. Else write `Refs #<n>`. Ask when you do not know whether it solves the issue. Without an issue, write "None".
1. List each check you ran in this session and what you saw. If you ran none, ask the user whether to run the tests, and name the command from `CONTRIBUTING.md`.
1. Read the repository's pull request checklist, if `CONTRIBUTING.md` has one.

When the commits, the issue, and the conversation do not give the reason for a change, ask the user. Do not guess it from the code.

Done when: you can name the reason for every file in the diff.

### 4. Fill the template

- Keep the template's headings and their order.
- Under each heading, follow its hint, then replace the hint with your text.
- When a section does not apply, write one line that says why.
- Tick a box only when you checked it in this session. Leave the others empty, and list them for the user. Never tick a legal statement, such as a CLA.
- If the template has a "Release note" section, write one line for users who upgrade, or "None". For a breaking change, also say what they must do. Never delete that section: "None" tells the `making-releases` skill that the change has no user effect.
- Delete any other section only when its hint says it is optional.
- Scale the text to the change: one sentence for a one-line fix, tables for many files or commits.
- Under the section about checks, list the commands you ran and what you saw. Leave out what CI runs. When the pull request adds a test for a bug, say that the test fails without the fix.
- Apply the writing rules in rule 9.

Done when: no hint text is left, and every section has content or a reason.

### 5. Write the title

Follow rule 1:

1. A written rule wins: `CONTRIBUTING.md`, `AGENTS.md`, or a commitlint config.
1. Without one, use the bundled default: a Conventional Commits subject, `<type>(<scope>): <subject>`. The scope is optional. Write the subject in the imperative, start it in lowercase, and end it without a period. Add `!` after the type for a breaking change.
1. The types are `feat`, `fix`, `perf`, `refactor`, `docs`, `test`, `build`, `ci`, `chore`, `revert`, and `style`.
1. Read `git log --no-merges --format=%s -20 <remote>/<base>`. When it shows a clear different pattern, tell the user once, ask which to follow, and suggest writing the choice into `CONTRIBUTING.md`.

Keep the title to 72 characters or fewer. With squash merge, it usually becomes the commit subject on the base branch, with `(#<n>)` added. Git tools cut off longer subjects.

Done when: the title follows the written rule or the default, and has 72 characters or fewer.

### 6. Propose fields

A written rule wins, for example in `CONTRIBUTING.md`. Without one, use these defaults. Show each proposed field in the draft.

Check what the user can set, and which labels exist:

```shell
gh repo view <owner>/<repo> --json viewerPermission --jq .viewerPermission
gh label list -R <owner>/<repo> --limit 1000 --json name,description
```

When `viewerPermission` is `READ`, the user cannot set an assignee or a label. Leave both out, and say why in the draft.

- Assignee: propose the user, even when recent pull requests have no assignee. `gh api user --jq .login` prints the login to show in the draft.
- Label: propose one label for the kind of change, even when recent pull requests have no labels. Start from the type in the title:

  | Change | Default label |
  |---|---|
  | `feat` | `enhancement` |
  | `fix` | `bug` |
  | `docs` | `documentation` |
  | Dependency update, any type | `dependencies` |
  | Any other type | none |

  1. Use the default label when the repository has it and its description fits the change.
  1. Otherwise use an existing label with the same meaning, for example `kind/bug` for `bug`.
  1. Otherwise propose none, and say why in the draft. Name the missing label. Never create one.

  Leave out labels for the state of an issue, such as `help wanted`. Add a second label only when a written rule asks for it.
- Reviewers: take them from `CODEOWNERS` or `CONTRIBUTING.md`.
- Draft: mark the pull request as a draft only when the user says it is not ready.
- Milestone: set an existing one only when recent pull requests use them. Check with `gh pr list -R <owner>/<repo> --state merged --limit 20 --json milestone`.
- Project: set it only when `CONTRIBUTING.md` or the user names one.
- Auto-merge: never enable it unless the user asks.

For a revision, keep the assignees and labels that the pull request has. Propose one only when that field is empty.

Done when: the draft shows an assignee and a label, or says why one is missing, and shows each other field that applies. If you cannot check the permission or the labels, the draft says so.

### 7. Check claims and private content

Follow rule 3 for the title and the body.

Then apply rule 7 to the title, the body, and the commits of the branch. Look for secrets, personal details, local paths, and internal URLs. Run these commands, even when you already read the diff:

```shell
git log --format='%h %B' <remote>/<base>..HEAD
git log -p --cc <remote>/<base>..HEAD > <file>
```

`<file>` is a temporary file outside the repository. Read all of it, in parts if it is long. `--cc` shows changes made in merge commits. You can skip generated files, such as lock files, but search them for secrets.

When a commit message or a diff has such content, tell the user before the pull request opens. When a pushed commit has a secret, say that the secret must be replaced. Do not rewrite history without asking (rule 8).

Done when: you checked each claim in this session, and the user knows about each problem in the commits.

### 8. Hand over

Follow rule 2. Show the user the title, the body, the fields, and each problem from step 7. For a revision, also say what changes.
Open or update the pull request only when the user asks.
Write the body to a temporary file outside the repository.

Before `gh pr create` or `gh pr edit`, check that the remote branch has your commits:

```shell
git ls-remote <push-remote> refs/heads/<branch>
git rev-parse HEAD
```

The two hashes must be equal. When `ls-remote` prints no hash or another hash, ask the user before you push. Never force-push without asking (rule 8). If SSH fails, follow rule 11.

Then open it. When `<push-remote>` is a fork, pass `--head <fork-owner>:<branch>`. Pass only the flags for the fields you proposed.

```shell
gh pr create -R <owner>/<repo> --base <base> --head <branch> --title "<title>" --body-file <file> --assignee @me --reviewer <login> --label <name> --draft
```

To update one:

```shell
gh pr edit <number> -R <owner>/<repo> --title "<title>" --body-file <file> --add-assignee @me --add-reviewer <login> --add-label <name>
```

Some `gh` versions, such as 2.45, stop with a `projectCards` error and change nothing. Then use the API:

```shell
gh api -X PATCH repos/<owner>/<repo>/pulls/<number> -f title="<title>" -F body=@<file>
gh api repos/<owner>/<repo>/pulls/<number>/requested_reviewers -f "reviewers[]=<login>"
gh api repos/<owner>/<repo>/issues/<number>/labels -f "labels[]=<name>"
gh api repos/<owner>/<repo>/issues/<number>/assignees -f "assignees[]=<login>"
```

Done when: the user has the title, body, and fields, or the pull request is open or updated at their request.
