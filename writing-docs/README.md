# writing-docs

A Claude Code plugin with one skill, `writing-docs`. It writes, edits, and audits repository docs: the README, pages in `docs/`, and root files such as `CONTRIBUTING.md`. For the full list, see the doc map in [`SKILL.md`](skills/writing-docs/SKILL.md#doc-map).

The skill follows the [GitLab documentation guidelines](https://docs.gitlab.com/development/documentation/), with the [differences](skills/writing-docs/SKILL.md#differences-from-the-gitlab-guidelines) that a repository needs. It has templates in `skills/writing-docs/assets/`, and lint configs in `skills/writing-docs/lint/`. Rules for specific files and tasks, such as the glossary rules, are in `skills/writing-docs/references/`.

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

   Vale must be 3.21.0 or later. Example output:

   ```plaintext
   vale version 3.30.0
   markdownlint-cli2 v0.23.2 (markdownlint v0.41.1)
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
Claude Code loads the skill when your request matches the skill's description, for example a change to `README.md` or a file in `docs/`. To load it for certain, type `/writing-docs:writing-docs`.

The skill picks the file and heading for the content, writes it, lints it, and checks it. Its report lists each check that fails and each section that is over its [size budget](skills/writing-docs/SKILL.md#3-write).

Example of the final report, trimmed:

```plaintext
Wrote `README.md` (100 lines). Both linters pass clean: vale 0 errors/warnings,
markdownlint 0 issues. Every section is within the skill's word budget (opening
27 of ~150; largest task 44 of ~250).

One thing to flag. [...] I verified everything by reading the code instead,
which the skill permits, but these facts are unverified by execution:

- The counts (`6` for `sample.txt`, `12` for two copies) are derived by hand [...]
```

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

## Sources

- GitLab: [topic types](https://docs.gitlab.com/development/documentation/topic_types/), [style guide](https://docs.gitlab.com/development/documentation/styleguide/), [word list](https://docs.gitlab.com/development/documentation/styleguide/word_list/)
- Glossary format: [mattpocock/skills GLOSSARY-FORMAT.md](https://github.com/mattpocock/skills/blob/main/skills/engineering/domain-modeling/GLOSSARY-FORMAT.md), copied in `skills/writing-docs/assets/`
- Architecture template: [matklad, ARCHITECTURE.md](https://matklad.github.io/2021/02/06/ARCHITECTURE.md.html)
- Security, maintainers, and contributing templates: [Cloud Native Computing Foundation (CNCF) project template](https://github.com/cncf/project-template)

## License

Parts of this plugin come from GitLab, the `mattpocock/skills` repository, and the CNCF project template, under their own licenses. See [NOTICE](NOTICE).
