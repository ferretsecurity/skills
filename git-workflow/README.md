# git-workflow

A Claude Code plugin for git workflow text. It has two skills:

| Skill | What it does |
|---|---|
| `commit` | Chooses a branch name, splits a change into commits, and writes each commit message. |
| `pr` | Writes a GitHub pull request title, description, and fields from the repository's pull request template. |

The `pr` skill uses the repository's template. Without one, it uses the organization default in the owner's `.github` repository.

The `pr` skill has no sections of its own: it follows the template. If neither the repository nor the organization has a template, the skill uses its [bundled template](skills/pr/assets/pull_request_template.md). For ferretsecurity, the organization template is [`ferretsecurity/.github/pull_request_template.md`](https://github.com/ferretsecurity/.github/blob/main/pull_request_template.md).

The rules that every skill in the plugin follows are in [`shared/rules.md`](shared/rules.md).

## Install

Prerequisites:

- The `ferretsecurity-skills` marketplace, added as described in the [repository README](../README.md#add-the-marketplace).
- To open the pull request, or to read a private organization template, the GitHub CLI (`gh`), signed in to GitHub. To check, run `gh auth status`.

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

The `pr` skill fills the template from the branch's commits and the checks you ran, and shows you the title, body, and fields. It opens the pull request only when you ask.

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
