# writing-prs

A Claude Code plugin with one skill, `writing-prs`. It writes a GitHub pull request title and description from the repository's pull request template. Without one, it uses the organization default in the owner's `.github` repository.

The skill holds only the procedure. The sections and the hint for each section live in the template, so the skill does not drift from it. For ferretsecurity, the template is [`ferretsecurity/.github/pull_request_template.md`](https://github.com/ferretsecurity/.github/blob/main/pull_request_template.md).

## Install

Prerequisites:

- The `ferretsecurity-skills` marketplace, added as described in the [repository README](../README.md#add-the-marketplace).
- To open the pull request from Claude Code, the GitHub CLI (`gh`), signed in to GitHub.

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

The skill fills the template from the branch's commits and checks, and shows you the title and body. It opens the pull request only when you ask.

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

- [writing-docs](../writing-docs/README.md): when it is installed, `writing-prs` applies its writing rules to the text.
