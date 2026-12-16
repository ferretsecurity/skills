# writing-docs

A Claude Code plugin with one skill, `writing-docs`. It writes and edits repository docs: `README.md`, feature pages in `docs/`, `CONTRIBUTING.md`, `ARCHITECTURE.md`, `SECURITY.md`, `MAINTAINERS.md`, and `GLOSSARY.md`.

The skill follows the [GitLab documentation guidelines](https://docs.gitlab.com/development/documentation/), with the differences that a repository needs. It has templates for each file in `skills/writing-docs/assets/`, and lint configs in `skills/writing-docs/lint/`.

## Prerequisites

The skill runs two linters. If one is missing, the skill tells you and uses the other.

- [Vale](https://vale.sh/docs/install), for the GitLab style rules
- Node.js, so that `npx` can run [markdownlint-cli2](https://github.com/DavidAnson/markdownlint-cli2)

## Try it locally

```shell
claude --plugin-dir ./writing-docs
```

Then ask Claude to write or review a doc, for example the README.

## Related

- `writing-prs` skill: when `writing-docs` is installed, `writing-prs` applies its writing rules to pull request text.

## License

Parts of this plugin come from GitLab, the `mattpocock/skills` repository, and the CNCF project template, under their own licenses. See [NOTICE](NOTICE).
