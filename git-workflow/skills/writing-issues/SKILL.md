---
name: writing-issues
description: Write, file, and revise GitHub issues from the repository's or organization's issue template, and report vulnerabilities privately. Use when filing, opening, drafting, or editing an issue, bug report, or feature request, or when reporting a vulnerability or security problem in a project.
---

# Writing issues

An issue is written for a maintainer who was not there, and for the next person who has the same problem.
The sections come from an issue template.

Before step 1, read `references/rules.md` in this skill's base directory and follow it.

In the commands, `<owner>/<repo>` is the repository that gets the issue. It is not always the current checkout.
Without `gh` or GitHub access, say what you could not check, ask the user, and hand over the draft for the web form.

## Steps

### 1. Check for a vulnerability first

Do this before any search or draft. A problem is a possible vulnerability when someone could use it to:

- read, change, or delete data that they must not reach;
- run code or commands, or get more rights;
- pass a login, permission, or signature check;
- get a secret, or stop a service for other people.

A vulnerability that is already public, such as a dependency with a published CVE or advisory, is not private. Name the ID, leave out how to exploit this project, and go on with step 2.

When you cannot tell, do not search or draft yet. Read the code and ask the user: can another person supply the input, and what do they gain?

When it is one, or it stays unclear, do not file or draft a public issue, even when the user asks for an issue.
Do not comment about it, and do not search GitHub with words that describe it.
Say why, then read `references/security-report.md` in this skill's base directory and follow it instead of steps 2 to 6.
For an unclear case, say that it is unclear, and write "Not assessed" for Severity and CVSS.

Done when: you know the problem is not a vulnerability, or you are following the private report procedure.

### 2. Check the repository and its rules, then search

1. Name the target `<owner>/<repo>`. Ask when the problem can belong to more than one repository, such as a library or the tool that uses it.
1. Check the repository. Stop when issues are disabled or the repository is archived, and tell the user.

   ```shell
   gh repo view <owner>/<repo> --json hasIssuesEnabled,isArchived,viewerPermission,visibility
   ```

1. Read `CONTRIBUTING.md` (root, `.github/`, `docs/`, or `<owner>/.github`) for rules about issues and AI use (rule 1). Use the local checkout when it is the target repository and is current with its default branch. Else read the files with `gh`:

   ```shell
   gh api "repos/<owner>/<repo>/contents/<path>" --jq .content | base64 -d
   ```

1. Search open and closed issues and pull requests (rule 4). Run several queries with one or two words each: the symptom, the error text, and the name of the part. A query matches only when all its words match.

   ```shell
   gh issue list -R <owner>/<repo> --state all --search "<words>" --limit 30 --json number,title,state,url
   gh pr list -R <owner>/<repo> --state all --search "<words>" --limit 30 --json number,title,state,url
   ```

Results come in best-match order. Read all of them, without `head`. When none fits, try other words.
Keep private names, hostnames, and paths out of the search words (rule 7).

When the project takes reports as discussions, search those too. Hand over the draft with the link to the right category.

```shell
gh api graphql -f query='{search(type: DISCUSSION, query: "repo:<owner>/<repo> <words>", first: 30) {nodes {... on Discussion {number title url}}}}'
```

Read each likely match with `gh issue view <number> -R <owner>/<repo> --json title,body,state,comments`.
For a closed one, `gh api repos/<owner>/<repo>/issues/<number> --jq .state_reason` shows whether it was fixed or declined.
When an item matches, show it and offer a comment there instead of a new issue. The user decides.

Done when: you have the repository, and you listed the queries and the matches, or wrote that there are none.

### 3. Find the template

Follow rule 1. Use the local checkout as in step 2. Else read the files with `gh`:

```shell
gh api "repos/<owner>/<repo>/contents/.github/ISSUE_TEMPLATE" --jq '.[].name'
gh api "repos/<owner>/<repo>/contents/<path>" --jq .content | base64 -d
```

Take the first that exists:

1. The repository: `.github/ISSUE_TEMPLATE/`, or a single `ISSUE_TEMPLATE.md` in `.github/`, the root, or `docs/`.
1. The same paths in the public `<owner>/.github` repository. GitHub ignores its `ISSUE_TEMPLATE/` folder when the repository has its own, even without a file for this kind.
1. The bundled templates in this skill's base directory: `assets/bug_report.md` or `assets/feature_request.md`.

When `gh` fails with an error other than `Not Found`, say that the template could not be read, and ask before you use a bundled one.
When several templates fit, ask. For a task or another kind with no template, keep the structure the user gives. The skill has no bundled task template.

Read `config.yml` in the template folder. Its `contact_links` say where questions and security reports go. Send a question there instead of filing it. When it sets `blank_issues_enabled: false` and no template fits, tell the user, and ask before you draft.

Read the chosen template:

- **Markdown:** the front matter can set `title`, `labels`, `type`, and `assignees`. Carry them into the draft, because `--body-file` does not.
- **YAML form:** carry over the same top-level keys, and `projects`. Write each field as `### <label>`, a blank line, then the answer, in the form's order. Follow the rules in `markdown` blocks, but leave the blocks out.
  - Fill every field with `validations: required: true`. Ask when you lack the facts.
  - When you have nothing to report in an optional text field, write `_No response_`, not "None". Write `None` for an empty dropdown. Use only the listed options, and write several as `Linux, macOS`.
  - Keep the text that `value:` puts in a field, and complete it.
  - Put the answer of a field with `render:` in a code block of that language.
  - Write checkboxes as `- [ ] <option>`. A box that states something about the user, such as agreement to rules, is theirs: ask, and tick it only on their answer. Tick a box that states a fact, such as the OS, when you checked it.

Done when: you know the template and where it came from: repository, organization, or bundled.

### 4. Check the facts

Check every claim (rule 3) against the current default branch or the latest release, because a local checkout can be old.
Say in the draft what you checked, for example under the version or notes heading.

For a bug:

- When the report does not say what the user ran and saw, look for candidates, then ask which one matches.
- When you learn the error text or the part only here, repeat the search of step 2 with it before you draft.
- Run the reproduction steps yourself when they are safe: they run locally, write only to a temporary folder, publish nothing, and change nothing remote. Else ask first. Say whether you reproduced the bug, with which version and OS, or why not.
- Give the version and OS of the person who saw the problem. On their machine, use read-only commands, such as `<tool> --version` and `uname -sr`. Else ask, and label your own values as those of your reproduction.
- Check for a newer version than the user's in the package registry, releases, or tags. In a monorepo, look for the right package. Say what you found.
- Find a source for the expected behavior: the docs, an earlier version, or the usual behavior for this kind of tool. Without one, offer the feature request template instead.

For a feature:

- Look for an existing way to do it in the docs, the `--help` output, and the configuration reference.
- When the project already does what the user asks, tell the user how, and do not draft the request. A docs issue can fit instead.
- When only a workaround exists, such as a second command that processes the output, draft the request and name the workaround under alternatives.
- Describe the change that users see, not how to code it. Add implementation ideas only when the user asks.

Done when: each fact has a source from this session, or the draft says that it is not checked.

### 5. Write the draft

- One problem per issue. Propose separate issues for separate problems.
- Title: for a bug, the part and the symptom, for example "`export` fails when a file name contains a space". For a feature, the result the user wants. No `fix:` or `feat:` prefix unless the repository's rule says so.
- Keep the template's headings and their order. Replace each hint with your text. Delete a section only when its hint says that it is optional. Apply rule 9.
- Put a related issue or pull request in the notes section (rule 5).
- Labels: use only labels that exist (`gh label list -R <owner>/<repo> --limit 1000 --json name,description`). Ask when a needed label is missing or has no description. Never create one.
- Issue type, milestone, project, assignee, and parent issue: set them only when the repository uses them. Check with `gh issue list -R <owner>/<repo> --state all --limit 20 --json labels,assignees,milestone`. Set a project only when the template, `CONTRIBUTING.md`, or the user names one. Set a type only when this command prints a name:

  ```shell
  gh api "repos/<owner>/<repo>/issues?state=all&per_page=100" --jq '[.[] | select(.pull_request | not) | .type.name // empty] | unique'
  ```

- When `viewerPermission` is `READ`, the user cannot set labels, types, or other fields. Leave the flags out, and name the values a maintainer can add. Setting a type also needs more than `TRIAGE`.

Then apply rule 7 to the title, the body, and all pasted output. Also remove private repository names.

Done when: no hint text is left, and rule 7 holds.

### 6. Show and create

Follow rule 2. Write the body to a file in a temporary folder outside the repository.
Show the user the repository, the title, the body, the labels and other fields, and the command:

```shell
gh issue create -R <owner>/<repo> --title "<title>" --body-file <file> --label <name>
```

Pass `--assignee`, `--milestone`, or `--project` only for a proposed field. Do not use `--template`: it cannot be combined with `--body-file`.
Create the issue only after the user says OK. Then show its URL.

Set a type or a parent after creation. These REST calls also work with `gh` versions that have no `--type` or `--parent` flag:

```shell
gh api -X PATCH repos/<owner>/<repo>/issues/<number> -f type=<name>
gh api repos/<owner>/<repo>/issues/<number> --jq .id
gh api -X POST repos/<owner>/<repo>/issues/<parent-number>/sub_issues -F sub_issue_id=<id>
```

The second command prints the `<id>` of the new issue for the third.

To revise an issue, read it with `gh issue view <number> -R <owner>/<repo> --json author,title,body,labels`.
Show the new text, and after the OK run:

```shell
gh issue edit <number> -R <owner>/<repo> --title "<title>" --body-file <file> --add-label <name>
```

Edit text that another person wrote only when the user asks for exactly that. Else offer a comment: `gh issue comment <number> -R <owner>/<repo> --body-file <file>`.

Done when: the user has the draft and the command, or the issue exists and the user has its URL.
