# writing-docs

A Claude Code plugin with one skill, `writing-docs`. It writes and edits repository docs: `README.md`, the docs index `docs/README.md`, an overview page, feature pages in `docs/`, decision records in `docs/adr/`, `CONTRIBUTING.md`, `ARCHITECTURE.md`, `SECURITY.md`, `MAINTAINERS.md`, and `GLOSSARY.md`.

The skill follows the [GitLab documentation guidelines](https://docs.gitlab.com/development/documentation/), with the differences that a repository needs. It has templates for each file in `skills/writing-docs/assets/`, and lint configs in `skills/writing-docs/lint/`.

## Install

Prerequisites:

- The `ferretsecurity-skills` marketplace, added as described in the [repository README](../README.md#add-the-marketplace).
- Vale 3.21.0 or later, for the GitLab style rules. On macOS, run `brew install vale`. On other systems, download a release from the [Vale releases page](https://github.com/errata-ai/vale/releases), or see [Vale installation](https://vale.sh/docs/install).
- Node.js, so that `npx` can run [markdownlint-cli2](https://github.com/DavidAnson/markdownlint-cli2). The skill pins version 0.23.2, and `npx` downloads it on first use.

If one linter is missing, the skill tells you and uses the other.

1. Check both linters:

   ```shell
   vale --version
   npx --yes markdownlint-cli2@0.23.2 --help | head -1
   ```

1. Install the plugin:

   ```shell
   claude plugin install writing-docs@ferretsecurity-skills
   ```

1. Check the install with `claude plugin list`. Example output, trimmed:

   ```plaintext
     ❯ writing-docs@ferretsecurity-skills
       Status: ✔ enabled
   ```

## Quick start

In Claude Code, ask for a doc change, for example "Write a README for this repository".
Claude Code loads the skill when you create or change one of the files it covers. To call it by name, type `/writing-docs:writing-docs`.

The skill places, writes, lints, and checks the change, and reports what fails and each section's word count against its size budget.

To report how existing docs meet the skill without changing them, ask Claude to audit the docs with the `writing-docs` skill.

## Update the plugin

1. Fetch the latest marketplace:

   ```shell
   claude plugin marketplace update ferretsecurity-skills
   ```

1. Update the plugin:

   ```shell
   claude plugin update writing-docs@ferretsecurity-skills
   ```

1. Restart Claude Code.

## Related

- [writing-prs](../writing-prs/README.md): when `writing-docs` is installed, `writing-prs` applies its writing rules to pull request text.

## License

Parts of this plugin come from GitLab, the `mattpocock/skills` repository, and the CNCF project template, under their own licenses. See [NOTICE](NOTICE).
