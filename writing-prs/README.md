# writing-prs

A Claude Code plugin with one skill, `writing-prs`. It writes a pull request title and description from the repository's pull request template, or from the organization default in the owner's `.github` repository.

The skill holds only the procedure. The sections and the hint for each section live in the template, so the skill does not drift from it. For ferretsecurity, the template is [`ferretsecurity/.github/pull_request_template.md`](https://github.com/ferretsecurity/.github/blob/main/pull_request_template.md).

## Try it locally

```shell
claude --plugin-dir ./writing-prs
```

Then ask Claude to write a pull request description for the current branch.

## Related

- `writing-docs` skill: when it is installed, `writing-prs` applies its writing rules to the text.
