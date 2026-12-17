# ferretsecurity skills

Claude Code plugins for security engineering work: audits, research, vulnerability detection, and the docs and pull requests around them.
Add the marketplace once, then install the plugins you need.

## Add the marketplace

```shell
claude plugin marketplace add ferretsecurity/skills
```

## Plugins

Each plugin README has its prerequisites, install and update steps, and an example.

| Plugin | What it does |
|--------|--------------|
| [writing-docs](writing-docs/README.md) | Writes and edits repository docs, with templates and Vale and markdownlint configs. |
| [writing-prs](writing-prs/README.md) | Writes pull request titles and descriptions from the pull request template. |

## Contributing

To test a plugin locally and check it before a pull request, see [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Apache License 2.0. See [LICENSE](LICENSE).
The `writing-docs` plugin includes parts under other licenses. See [writing-docs/NOTICE](writing-docs/NOTICE).
