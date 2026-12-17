# Contributing

Contributions are welcome: bug reports, fixes to existing plugins, and new plugins.

## Set up the development environment

Prerequisites:

- Claude Code
- Vale 3.21.0 or later and Node.js, for the Markdown linters. For install steps, see the [writing-docs README](writing-docs/README.md#prerequisites).

To set up the environment, clone the repository:

```shell
git clone https://github.com/ferretsecurity/skills.git
```

## Run checks

From the repository root, check the marketplace and plugin manifests:

```shell
claude plugin validate .
claude plugin validate <plugin>
```

Lint the Markdown with the configs from the `writing-docs` plugin:

```shell
vale --config writing-docs/skills/writing-docs/lint/.vale.ini README.md CONTRIBUTING.md */README.md */skills/*/SKILL.md
npx --yes markdownlint-cli2@0.23.2 --config writing-docs/skills/writing-docs/lint/.markdownlint-cli2.yaml README.md CONTRIBUTING.md "*/README.md" "*/skills/*/SKILL.md"
```

## Test a plugin locally

To try a plugin from your checkout before it is merged, start Claude Code with the plugin directory:

```shell
claude --plugin-dir ./<plugin>
```

The plugin loads for this session only.

## Add a plugin

To add a plugin:

1. Create a directory named for the plugin, with this layout:

   ```plaintext
   <plugin>/
   ├── .claude-plugin/plugin.json
   ├── README.md
   └── skills/<skill>/SKILL.md
   ```

1. In `<plugin>/.claude-plugin/plugin.json`, set `name`, `version`, and `description`.
1. In `.claude-plugin/marketplace.json`, add an entry to `plugins` with the same `name` and `version`, and `"source": "./<plugin>"`.
1. In `README.md`, add a row to the plugin table.

## Change a plugin

When you change a plugin, raise its version in both `<plugin>/.claude-plugin/plugin.json` and its entry in `.claude-plugin/marketplace.json`:

- Raise the patch number, for example 0.1.0 to 0.1.1, for fixes and README changes.
- Raise the minor number, for example 0.1.0 to 0.2.0, when the skill gets a new step, rule, or section.

With an unchanged version, `claude plugin update` reports that the plugin is already at the latest version, and users keep the old files.

## Pull request checklist

- [ ] `claude plugin validate .` passes.
- [ ] Both linters report zero errors.
- [ ] The plugin version is raised in `plugin.json` and `marketplace.json`, and the two match.
- [ ] The plugin README is updated in the same pull request.

## Get help

For questions and bug reports, open an issue: <https://github.com/ferretsecurity/skills/issues>.
