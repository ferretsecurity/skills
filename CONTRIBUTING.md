# Contributing

Contributions are welcome: bug reports, fixes to existing plugins, and new plugins.

## Set up the development environment

Prerequisites:

- Claude Code
- Vale and Node.js, for the Markdown linters. For the versions and install steps, see the [writing-docs README](writing-docs/README.md#install).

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

Lint the Markdown with the configs from the `writing-docs` plugin. The `git ls-files` list holds only the files that git tracks, without the `assets/` templates. Local folders that git ignores stay out:

```shell
vale --config writing-docs/skills/writing-docs/lint/.vale.ini $(git ls-files README.md CONTRIBUTING.md MAINTAINERS.md '*/README.md' '*/skills/*/SKILL.md' '*/skills/*/references/*.md' '*/shared/*.md' ':!:*/assets/*')
npx --yes markdownlint-cli2@0.23.2 --config writing-docs/skills/writing-docs/lint/.markdownlint-cli2.yaml $(git ls-files README.md CONTRIBUTING.md MAINTAINERS.md '*/README.md' '*/skills/*/SKILL.md' '*/skills/*/references/*.md' '*/shared/*.md' ':!:*/assets/*')
```

When you change a rule in `git-workflow/shared/rules.md`, copy it into each skill:

```shell
scripts/sync-shared-rules.sh
```

Each skill needs its own copy, `references/rules.md`, because some tools install a skill folder alone. Edit only the file in `shared/`. A GitHub check fails when a copy differs.

After you commit, check that each changed plugin has the same version in `plugin.json` and `marketplace.json`:

```shell
claude plugin tag --dry-run <plugin>
```

## Test a plugin locally

To try a plugin from your checkout before it is merged, start Claude Code with the plugin directory:

```shell
claude --plugin-dir ./<plugin>
```

The plugin loads for this session only.

To check that the session uses your checkout, ask Claude Code to load the skill. The base directory it shows must be in your checkout, for example `<checkout>/writing-docs/skills/writing-docs`. The local copy loads even when the same plugin is installed from the marketplace.

To check that a rule change changes what the agent does, add a case for the rule and [run the evals](#run-the-evals).

## Run the evals

Evals are automatic tests for a plugin. Each case in `<plugin>/evals/` builds a small repository, gives the agent a task, and checks the result. Each case runs 3 times with the plugin and 3 times without it, so the results show what the plugin changes.

Prerequisites:

- Claude Code 2.1.269 or later. Older versions print "`plugin eval` is currently in early access" and run nothing. To update, run `claude update`.
- On Linux, `bubblewrap` and `socat`, for the sandbox that runs the agent's shell commands. On Ubuntu, run `sudo apt-get install bubblewrap socat`.
- On Ubuntu 24.04, an AppArmor profile for `bubblewrap`. Without it, the run stops with "Ubuntu's AppArmor restriction on user namespaces stops bubblewrap here". For the profile, see [Sandbox troubleshooting](https://code.claude.com/docs/en/sandbox-troubleshooting).

Every run counts against your Claude plan usage or API bill. `--max-cost-usd` stops the run at that list-price total.

1. From the repository root, run the evals for one plugin:

   ```shell
   claude plugin eval ./<plugin> --scaffold --ablation with-without --model sonnet --trust-plugin --no-publish --max-cost-usd 15 \
     --allow-tools Write Edit Bash
   ```

   `--scaffold` runs each case's `scaffold.sh`, which builds the test repository. `--allow-tools` must list every tool in the `allowed_tools` of the cases. `Bash` grants any shell command, and the commands run in the sandbox. A narrower grant, such as `"Bash(git:*)"`, denies a compound command when one part is not granted. `--no-publish` keeps the report on your computer. Always use it: without it, the tool can upload the report to claude.ai. To skip the runs without the plugin, use `--ablation none` in place of `--ablation with-without`.

   While you work on a change, add `--runs 1` to lower the cost, and add `--case <glob>` to run only the affected cases. For the final result, use 3 runs, which is the default.

1. Check the summary table. `WITH` and `W/OUT` are the mean scores with and without the plugin, from 0 to 1. Three example rows for git-workflow, each the mean of 3 runs on `claude-sonnet-5-5` (`--model sonnet`):

   ```plaintext
   CASE                          WITH  W/OUT Δ
   release-notes-for-users       1.00  0.25  +0.75
   pr-no-private-references      1.00  0.93  +0.07
   commit-staged-changes         1.00  1.00  0.00
   ```

   A `Δ` of 0.00 means that the case scores the same without the plugin: it can catch a regression, but it shows no gain from the skill.

   A `WITH` score below 1.00 means a check failed with the plugin. The command exits with code 1. A model judges the `llm` checks, so their results can differ between runs.

To add a case, copy a case folder in `<plugin>/evals/` and change its `case.yaml` and `scaffold.sh`. Prefer `regex` or `tool_used` checks. Use an `llm` check only when text cannot decide, because the judge model can fail a correct reply. For the case format and the checks you can use, see [Plugin evals](https://code.claude.com/docs/en/plugin-evals). The tool writes results to `<plugin>/evals/results/`, which git ignores.

The eval sandbox makes the git directory read-only, so `git commit` and `git switch -c` fail during a run. A case cannot check the commits or branches the agent makes. Grade the commands the agent runs with a `tool_used` check on `Bash`, or grade its reply.

## Add a plugin

To add a plugin:

1. Create a directory named for the plugin, with this layout:

   ```plaintext
   <plugin>/
   ├── .claude-plugin/plugin.json
   ├── README.md
   └── skills/<skill>/SKILL.md
   ```

1. Write the README with the `writing-docs` skill. It covers what the plugin does, install, and a quick start.
1. If the plugin copies files from another project, add `<plugin>/NOTICE`. For each copied part, list the path, the source and commit, the copyright, and the license. For an example, see [`writing-docs/NOTICE`](writing-docs/NOTICE).
1. In `<plugin>/.claude-plugin/plugin.json`, set `name`, `version`, and `description`.
1. In `.claude-plugin/marketplace.json`, add an entry to `plugins` with the same `name` and `version`, and `"source": "./<plugin>"`.
1. In `README.md`, add a row to the plugin table.

## Change a plugin

When you change a plugin, raise its version in both `<plugin>/.claude-plugin/plugin.json` and its entry in `.claude-plugin/marketplace.json`:

- Raise the patch number, for example 0.1.0 to 0.1.1, for fixes.
- Raise the minor number, for example 0.1.0 to 0.2.0, when the skill gets a new step, rule, or section. Also raise it for a new or changed template, reference file, or lint config.
- Keep the version when you change only the plugin's README or evals. Installed plugins get the new README with the next release.

With an unchanged version, `claude plugin update` reports that the plugin is already at the latest version, and users keep the old files.

## Release a plugin

Users get a plugin from the `main` branch, so each merged version change is a release. After the merge, the person who merged releases each changed plugin.
The pull request already raises the version, as described in [Change a plugin](#change-a-plugin).

Release with the `making-releases` skill from the `git-workflow` plugin: ask Claude Code to "release `<plugin>`". The tag is named `<plugin>--v<version>`, for example `writing-docs--v0.4.1`. The notes follow the [release notes template](git-workflow/skills/making-releases/assets/release_notes_template.md).

Without the skill, run these steps:

1. Switch to `main` and pull the merge.
1. Find the previous tag of the plugin, which is the first line of the output:

   ```shell
   git -c versionsort.suffix=- tag --merged HEAD --list '<plugin>--v[0-9]*' --sort=-v:refname
   ```

1. List the merges that changed the plugin since that tag:

   ```shell
   git log --first-parent --format='%h %s' <plugin>--v<previous-version>..HEAD -- <plugin>
   ```

   For the first release of a plugin, use `HEAD` in place of the range.

1. Write the notes to a file outside the repository. Use the template and the "Release note" line of each merged pull request. For a first release, remove the "Full changelog" line.
1. Write the tag message to a second file: `Release <plugin>--v<version>`, a blank line, then the bullets from the notes.
1. Check that the two version fields agree, then create the tag and push it:

   ```shell
   claude plugin tag --dry-run <plugin>
   git tag -a --cleanup=whitespace -F <message-file> <plugin>--v<version>
   git push origin refs/tags/<plugin>--v<version>
   ```

1. Create a draft release:

   ```shell
   gh release create <plugin>--v<version> --draft --verify-tag --title <plugin>--v<version> --notes-file <notes-file>
   ```

1. Read the draft on GitHub, then publish it:

   ```shell
   gh release edit <plugin>--v<version> --draft=false
   ```

After the release, update the installed plugin as described in the plugin README. Then run each changed skill once in a normal Claude Code session. The evals load the plugin from its folder and grant `Read`, so they cannot show the permission prompt for reads from the installed plugin. If the run fails, fix it in a new patch version.

## Commit messages and branches

Write commit messages as [Conventional Commits](https://www.conventionalcommits.org), for example `fix(parser): accept an empty file`.
Name branches `<type>/<short-topic>`, for example `fix/empty-file`.
The [`git-workflow` plugin](git-workflow/README.md) does both for you.

## Pull request checklist

- [ ] `claude plugin validate .` passes.
- [ ] Both linters report zero errors.
- [ ] `scripts/sync-shared-rules.sh --check` passes.
- [ ] The plugin version is raised in `plugin.json` and `marketplace.json`, and the two match. A change to only the README or evals keeps the version.
- [ ] When the change affects what the plugin README says, the README is updated in the same pull request.
- [ ] A rule change in a skill has a new or updated eval case.
- [ ] The description has a line that starts with "Release note:" and says what users notice, or "Release note: None".

## Review and approval

Each pull request must be approved by one maintainer listed in [MAINTAINERS.md](MAINTAINERS.md).
After approval, the author can merge the pull request.

## Get help

For questions and bug reports, open an issue: <https://github.com/ferretsecurity/skills/issues>.
