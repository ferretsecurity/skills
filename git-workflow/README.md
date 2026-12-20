# writing-prs

A Claude Code plugin with one skill, `writing-prs`. It writes a GitHub pull request title and description from the repository's pull request template. Without one, it uses the organization default in the owner's `.github` repository.

The skill has no sections of its own: it follows the template. If neither the repository nor the organization has a template, the skill uses its [bundled template](skills/writing-prs/assets/pull_request_template.md). For ferretsecurity, the organization template is [`ferretsecurity/.github/pull_request_template.md`](https://github.com/ferretsecurity/.github/blob/main/pull_request_template.md).

## Install

Prerequisites:

- The `ferretsecurity-skills` marketplace, added as described in the [repository README](../README.md#add-the-marketplace).
- To open the pull request, or to read a private organization template, the GitHub CLI (`gh`), signed in to GitHub. To check, run `gh auth status`.

1. Install the plugin:

   ```shell
   claude plugin install writing-prs@ferretsecurity-skills
   ```

1. Check the install with `claude plugin list`. Example output, trimmed:

   ```plaintext
     ❯ writing-prs@ferretsecurity-skills
       Status: ✔ enabled
   ```

## Quick start

In Claude Code, on the branch you want to merge, ask "Write a pull request description for this branch".
Claude Code loads the skill when you open a pull request or write its description. To call it by name, type `/writing-prs:writing-prs`.

The skill fills the template from the branch's commits and the checks you ran, and shows you the title and body. It opens the pull request only when you ask.

Example of the final report, trimmed:

```plaintext
Title: Add a --json flag to wordcount

Body (from .github/pull_request_template.md, saved at /tmp/[...]/pr-body.md)

## What and why

Adds a `--json` flag to `wordcount.py` so the counts can be consumed by other
tools instead of parsed out of the tab-separated text. [...]

## How I checked it

I did not run it. [...]

I have not opened the PR. Tell me when you want `gh pr create --base main` run.
```

## Update the plugin

1. Fetch the latest marketplace:

   ```shell
   claude plugin marketplace update ferretsecurity-skills
   ```

1. Update the plugin:

   ```shell
   claude plugin update writing-prs@ferretsecurity-skills
   ```

1. Restart Claude Code.

## Related

- [writing-docs](../writing-docs/README.md): when `writing-docs` is installed, `writing-prs` applies the `writing-docs` writing rules to the pull request title and description.
