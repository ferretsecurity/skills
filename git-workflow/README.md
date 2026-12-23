# git-workflow

A Claude Code plugin for git workflow text. It has four skills:

| Skill | What it does |
|---|---|
| `commit` | Chooses a branch name, splits a change into commits, and writes each commit message. |
| `pr` | Writes a GitHub pull request title, description, and fields from the repository's pull request template. |
| `issue` | Searches for duplicates, fills the issue template, and files or revises a GitHub issue. Drafts vulnerability reports privately. |
| `release` | Chooses the next version, writes release notes from merged pull requests, tags the version, and creates a GitHub release. |

The `pr` skill uses the repository's template. Without one, it uses the organization default in the owner's `.github` repository.

The `pr` skill has no sections of its own: it follows the template. If neither the repository nor the organization has a template, the skill uses its [bundled template](skills/pr/assets/pull_request_template.md).

The `issue` skill looks for an issue template in the same order: the repository, then the organization. Without one, it uses its bundled [bug report](skills/issue/assets/bug_report.md) or [feature request](skills/issue/assets/feature_request.md) template.

The rules that every skill in the plugin follows are in [`shared/rules.md`](shared/rules.md). For example, when SSH fails for a GitHub remote, a skill uses HTTPS with your `gh` sign-in and tells you.

## Install

Prerequisites:

- The `ferretsecurity-skills` marketplace, added as described in the [repository README](../README.md#add-the-marketplace).
- The GitHub CLI (`gh`), signed in to GitHub, for GitHub tasks: opening a pull request, filing an issue, and making a release. Reading a private organization template needs it too. To check, run `gh auth status`.

1. Install the plugin:

   ```shell
   claude plugin install git-workflow@ferretsecurity-skills
   ```

1. Check the install with `claude plugin list`. Example output, trimmed:

   ```plaintext
     ❯ git-workflow@ferretsecurity-skills
       Status: ✔ enabled
   ```

## Quick start

### Commit a change

In Claude Code, with uncommitted changes, ask "Commit this change".
Claude Code loads the skill when you commit or write a commit message. To call it by name, type `/git-workflow:commit`, or `/commit` when no other command uses that name.

The skill reads the repository's commit rules, proposes a branch when you are on the default branch, and splits the change into commits. It shows the branch, the files in each commit, and each full message. It commits after you say OK, or right away when you say "commit it, don't ask". It never pushes unless you ask.

Without a written rule, messages follow the [bundled format](skills/commit/references/commit-format.md), which is Conventional Commits. Branches are named `<type>/<short-topic>`.

Example of the final report, trimmed:

```plaintext
Branch: refactor/rename-module (created from main)

Commit 1: refactor: rename wc.py to counter.py
  wc.py -> counter.py

Commit 2: docs: show how to import the counter module
  README.md

a1b2c3d refactor: rename wc.py to counter.py
e4f5a6b docs: show how to import the counter module

I have not pushed. Tell me when you want `git push -u origin refactor/rename-module` run.
```

### Write a pull request description

In Claude Code, on the branch you want to merge, ask "Write a pull request description for this branch".
Claude Code loads the skill when you open a pull request or write its description. To call it by name, type `/git-workflow:pr`, or `/pr` when no other command uses that name.

The `pr` skill fills the template from the branch's commits and the checks you ran, and shows you the title, body, and fields. It opens the pull request only when you ask. When the change is not committed, it uses the `commit` skill first. It leaves a checkbox empty when it did not check the statement.

The skill checks the title, body, commit messages, and diff for secrets, personal details, local paths, and internal URLs. It tells you about content it finds in a commit. Before it opens the pull request, it checks that the remote branch matches your local commit.

Example of the final report, trimmed:

```plaintext
Title: feat(wordcount): add a --json flag

Body (from .github/pull_request_template.md, saved at /tmp/[...]/pr-body.md)

## What and why

Adds a `--json` flag to `wordcount.py` so the counts can be consumed by other
tools instead of parsed out of the tab-separated text. [...]

## Related issues

None

## How I checked it

I did not run it. [...]

I have not opened the PR. Tell me when you want `gh pr create --base main` run.
```

### Report a bug or request a feature

In Claude Code, in the project repository, ask "Write a bug report: the JSON output fails" or "Open a feature request for a dry run".
Claude Code loads the skill when you file or revise an issue. To call it by name, type `/git-workflow:issue`, or `/issue` when no other command uses that name.

The `issue` skill searches open and closed issues and pull requests, fills the issue template, and checks the facts. For a bug, it runs the steps when that is safe. It shows the title, body, and labels, and creates the issue only after you say OK.

A possible vulnerability that is not already public never becomes a public issue: the skill drafts a private report and names the private channel.

Example of the final report, trimmed:

```plaintext
Title: `summarize.sh --output json` fails with `line_count: unbound variable` on every input

## Summary

`summarize.sh --output json <file>` exits with status 1 and prints no JSON, for every input file. [...]

## What happened

summarize.sh: line 19: line_count: unbound variable

[...]

I reproduced the bug and wrote the report. I haven't created the issue.
```

### Release a version

In Claude Code, on an up-to-date default branch, ask "Release the next version". For a patch to an older version, use its release branch.
Claude Code loads the skill when you release a version or write release notes. To call it by name, type `/git-workflow:release`, or `/release` when no other command uses that name.

The `release` skill checks CI, finds the pull requests merged since the last tag, and proposes a version. It shows the notes, the tag, and the commands, and waits for your OK. In the same message, it asks whether any change fixes a vulnerability, unless your request says so. It creates a draft release, and publishes it only when you say so. It asks separately before a major version.
When a manifest or `CHANGELOG.md` needs the new version, the skill proposes that change first. After the merge, ask for the release again.

Without a written rule, the notes follow the [bundled template](skills/release/assets/release_notes_template.md).

Example of the plan, trimmed:

```plaintext
I've prepared release v0.4.0. Nothing is tagged, pushed or published yet; I need your OK first.

Version: v0.4.0 (from v0.3.0)
  #41 feat: add line counter       New feature -> MINOR
  #42 fix: accept a missing input  Fix -> PATCH

## Added

- You can now count the lines of a text with `lines()`. (#41)

## Fixed

- `count()` no longer crashes when the input is missing. (#42)

git tag -a --cleanup=whitespace -F [...]/tag-message.txt v0.4.0 c92751e[...]
git push origin refs/tags/v0.4.0
gh release create v0.4.0 --draft --verify-tag --title v0.4.0 --notes-file [...]/notes.md

[...]
Does either change fix a vulnerability? If yes, I'll move it under Security.
```

## Allow reads of the plugin folder

The skills read their templates, formats, and `shared/rules.md` from the plugin folder. Claude Code asks for permission once per read. To allow reads of the plugin folder, add this rule to the `permissions.allow` list in `~/.claude/settings.json`:

```json
{
  "permissions": {
    "allow": ["Read(~/.claude/plugins/cache/ferretsecurity-skills/git-workflow/**)"]
  }
}
```

If you set `CLAUDE_CONFIG_DIR`, write the absolute path of the plugin folder with a `//` prefix instead, for example `Read(//<config dir>/plugins/cache/ferretsecurity-skills/git-workflow/**)`. The rule covers only this plugin's files. Without it, you approve each read when the skill runs.

## Update the plugin

1. Fetch the latest marketplace:

   ```shell
   claude plugin marketplace update ferretsecurity-skills
   ```

1. Update the plugin:

   ```shell
   claude plugin update git-workflow@ferretsecurity-skills
   ```

1. Restart Claude Code.

## Move from writing-prs

The plugin `writing-prs` is now the skill `pr` in `git-workflow`. The marketplace has a `renames` entry that maps `writing-prs` to `git-workflow`.

After the marketplace refreshes, Claude Code moves each enabled `writing-prs` install to `git-workflow`. It can show "Renamed to git-workflow" once. The command `/writing-prs:writing-prs` is now `/git-workflow:pr`.

A disabled `writing-prs` install stays disabled and does not move. To use the skill, install `git-workflow` as described in [Install](#install).

To move now, run these steps:

1. Run `claude plugin marketplace update ferretsecurity-skills`.
1. Run `claude plugin update git-workflow@ferretsecurity-skills`.
1. Restart Claude Code. If Claude Code reports that the plugin is "not cached", run `/reload-plugins`.
1. Update permission rules that name `writing-prs`. Rules for the plugin folder now use `git-workflow`, as in [Allow reads of the plugin folder](#allow-reads-of-the-plugin-folder).
