# ferretsecurity skills

Claude Code plugins from ferretsecurity.
Add the marketplace once, then install the plugins you need.

## Add the marketplace

Prerequisites:

- Claude Code

1. Add the marketplace:

   ```shell
   claude plugin marketplace add ferretsecurity/skills
   ```

1. Check it with `claude plugin marketplace list`. Claude Code names the marketplace `ferretsecurity-skills`, and the plugin install commands use that name:

   ```plaintext
     ❯ ferretsecurity-skills
       Source: GitHub (ferretsecurity/skills)
   ```

## Plugins

Each plugin README has its prerequisites, install and update steps, and an example.

| Plugin | What it does |
|--------|--------------|
| [writing-docs](writing-docs/README.md) | Writes and edits repository docs, with templates and Vale and markdownlint configs. |
| [git-workflow](git-workflow/README.md) | Writes git workflow text. The `commit` skill splits changes into commits and writes commit messages and branch names. The `pr` skill writes pull request titles, descriptions, and fields from the pull request template. The `issue` skill searches for duplicates, fills the issue template, and keeps vulnerability reports private. The `release` skill chooses the version, writes release notes, tags, and creates the GitHub release. |

## Contributing

To test a plugin locally and check it before a pull request, see [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Apache License 2.0. See [LICENSE](LICENSE).
The `writing-docs` plugin includes parts under other licenses. See [writing-docs/NOTICE](writing-docs/NOTICE).
