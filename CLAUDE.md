# CLAUDE.md

Guidance for coding agents working in this repository. `AGENTS.md` is a symlink to this file.

## What this repository is

The `ferretsecurity-skills` Claude Code plugin marketplace. `.claude-plugin/marketplace.json` lists the plugins. Each plugin is a top-level folder with one or more skills in `skills/<skill>/`. Rules that several skills share go in `shared/`, and `scripts/sync-shared-rules.sh` copies them into each skill. The plugins are Markdown instructions, templates, and lint configs, so there is no build.

## Before you change a plugin

- Follow [CONTRIBUTING.md](CONTRIBUTING.md): the version rule, the checks, the local test, and the pull request checklist.
- For a rule change in a skill, add or update an eval case that shows the change, as described in [Run the evals](CONTRIBUTING.md#run-the-evals).

## Before you change docs or open a pull request

- To change `README.md`, a plugin README, `CONTRIBUTING.md`, or another root doc, use the `writing-docs` skill. To write a commit, use the `writing-commits` skill from the `git-workflow` plugin. To write a pull request description, use the `writing-prs` skill from the same plugin. To release a plugin, use the `making-releases` skill from `git-workflow`. To file or revise an issue, use the `writing-issues` skill from the same plugin. Both plugins are in this repository: install them as described in [README.md](README.md).
- Docs describe the plugins as they work now. Plans go in an issue.
- If a skill is not installed, tell the user, and run the linters as described in [Run checks](CONTRIBUTING.md#run-checks) before you finish.
