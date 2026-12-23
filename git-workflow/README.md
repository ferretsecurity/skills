# git-workflow

A Claude Code plugin for git workflow text. It has four skills:

| Skill | What it does |
|---|---|
| `commit` | Chooses a branch name, splits a change into commits, and writes each commit message. |
| `pr` | Writes a GitHub pull request title, description, and fields, such as reviewers and labels. |
| `issue` | Searches for duplicates, fills the issue template, and files or revises a GitHub issue. Drafts vulnerability reports privately. |
| `release` | Chooses the next version, writes release notes from merged pull requests, tags the version, and creates a GitHub release. |

Each skill shows its text first. It commits, pushes, or publishes only when you ask or say OK. For a local commit, you can tell it not to ask.

Your repository's written rules win over the plugin defaults. The skills read `CONTRIBUTING.md`, `AGENTS.md`, `CLAUDE.md`, templates, and tool configs such as commitlint. History alone never changes the format: when it shows another style, the skill asks which to follow. To set a rule for your team, write it in `CONTRIBUTING.md`.

The `pr` and `issue` skills use the repository's template, then the one in the owner's `.github` repository, then a bundled one: [pull request](skills/pr/assets/pull_request_template.md), [bug report](skills/issue/assets/bug_report.md), or [feature request](skills/issue/assets/feature_request.md).

The rules that every skill in the plugin follows are in [`shared/rules.md`](shared/rules.md). For example, when SSH fails for a GitHub remote, a skill uses HTTPS with your `gh` sign-in and tells you.

## Install

Prerequisites:

- The `ferretsecurity-skills` marketplace, added as described in the [repository README](../README.md#add-the-marketplace).
- The GitHub CLI (`gh`), signed in to GitHub, for GitHub tasks: opening a pull request, filing an issue, and making a release. Reading a private organization template needs it too. To check, run `gh auth status`. The `commit` skill needs only git. On another host, such as GitLab, the `pr` skill writes the text, and you open the request.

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

Claude Code loads a skill when your request matches its task. To call one by name, type `/git-workflow:commit`, `/git-workflow:pr`, `/git-workflow:issue`, or `/git-workflow:release`. The short name, such as `/commit`, works when no other command uses it.

### Commit a change

In Claude Code, with uncommitted changes, ask "Commit this change".
The skill reads the repository's commit rules, proposes a branch when you are on the default branch, and splits the change into commits. It shows the branch, the files in each commit, and each full message. It commits after you say OK, or right away when you say "commit it, don't ask".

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
The `pr` skill fills the template from the branch's commits and the checks you ran, and shows you the title, body, and fields. It opens or updates the pull request only when you ask. When the change is not committed, it uses the `commit` skill first. It leaves a checkbox empty when it did not check the statement.

The skill checks the title, body, commit messages, and diff for secrets, personal details, local paths, and internal URLs. It tells you about content it finds in a commit. Before it opens the pull request, it checks that the remote branch matches your local commit. If they differ, it asks before it pushes.

Example of the final report, trimmed:

```plaintext
Title: feat(wordcount): add a --json flag

Body (from .github/pull_request_template.md, saved at /tmp/[...]/pr-body.md)

## What and why

Adds a `--json` flag to `wordcount.py` so the counts can be consumed by other
tools instead of parsed out of the tab-separated text. [...]

## How I checked it

I did not run it. [...]

I have not opened the PR. Tell me when you want `gh pr create --base main` run.
```

### Report a bug or request a feature

In Claude Code, in the project repository, ask "Write a bug report: the JSON output fails" or "Open a feature request for a dry run".
The `issue` skill searches open and closed issues and pull requests, fills the issue template, and checks the facts. For a bug, it runs the steps when that is safe. It shows the title, body, and labels, and creates the issue only after you say OK.

A possible vulnerability that is not already public never becomes a public issue: the skill drafts a private report and names the private channel. If the project has no private channel, it offers a public issue that only asks for a contact, without details. It sends a report through GitHub only when you ask.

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
The `release` skill checks CI, finds the pull requests merged since the last tag, and proposes a version. It shows the notes, the tag, and the commands, and waits for your OK. In the same message, it asks whether any change fixes a vulnerability, unless your request says so. It asks separately before a major version.

After your OK, it pushes the tag and creates a draft release. A pushed tag is public and hard to take back. It publishes the draft only when you say so. If a workflow publishes from the tag, your OK to push the tag also publishes. When a tool such as release-please, changesets, or semantic-release makes the tags, the skill does not tag. It tells you how that tool releases.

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

If you set `CLAUDE_CONFIG_DIR`, write the absolute path of the plugin folder with a `//` prefix instead, for example `Read(//<config dir>/plugins/cache/ferretsecurity-skills/git-workflow/**)`. The rule covers only this plugin's files.

## Update the plugin

Fetch the latest marketplace, update the plugin, and then restart Claude Code:

```shell
claude plugin marketplace update ferretsecurity-skills
claude plugin update git-workflow@ferretsecurity-skills
```

## Move from writing-prs

The plugin `writing-prs` is now the skill `pr` in `git-workflow`, and its command is `/git-workflow:pr`. An enabled install moves when you [update the plugin](#update-the-plugin). If Claude Code then reports that the plugin is "not cached", run `/reload-plugins`.

A disabled `writing-prs` install does not move: [install](#install) `git-workflow`. Change permission rules that name `writing-prs` to use `git-workflow`.
