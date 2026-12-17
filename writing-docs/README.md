# writing-docs

A Claude Code plugin with one skill, `writing-docs`. It writes and edits repository docs: `README.md`, the docs index `docs/README.md`, an overview page, feature pages in `docs/`, `CONTRIBUTING.md`, `ARCHITECTURE.md`, `SECURITY.md`, `MAINTAINERS.md`, and `GLOSSARY.md`.

The skill follows the [GitLab documentation guidelines](https://docs.gitlab.com/development/documentation/), with the differences that a repository needs. It has templates for each file in `skills/writing-docs/assets/`, and lint configs in `skills/writing-docs/lint/`.

## Prerequisites

The skill runs two linters. If one is missing, the skill tells you and uses the other.

- Vale 3.21.0 or later, for the GitLab style rules. On macOS, run `brew install vale`. On other systems, download a release from the [Vale releases page](https://github.com/errata-ai/vale/releases), or see [Vale installation](https://vale.sh/docs/install).
- Node.js, so that `npx` can run [markdownlint-cli2](https://github.com/DavidAnson/markdownlint-cli2). The skill pins version 0.23.2, and `npx` downloads it on first use.

Check both:

```shell
vale --version
npx --yes markdownlint-cli2@0.23.2 --help | head -1
```

## Try it locally

```shell
claude --plugin-dir ./writing-docs
```

Then ask Claude to write or review a doc, for example the README.

## Related

- `writing-prs` skill: when `writing-docs` is installed, `writing-prs` applies its writing rules to pull request text.

## License

Parts of this plugin come from GitLab, the `mattpocock/skills` repository, and the CNCF project template, under their own licenses. See [NOTICE](NOTICE).
