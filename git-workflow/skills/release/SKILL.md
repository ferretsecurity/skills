---
name: release
description: Prepare a release, choose the next version number, write release notes, and tag a version on GitHub. Use when releasing or publishing a new version, writing or revising release notes or a release description, deciding what the next version is, or creating a release tag.
---

# Making releases

Release notes are written for people who upgrade. A published release and its tag are hard to take back.

Before step 1, read `${CLAUDE_PLUGIN_ROOT}/shared/rules.md` and follow it. The rule numbers below refer to that file.

When the user asks only for notes or a version number, stop after that part. Make no tag and no release.

## Steps

### 1. Read the repository's rules and check the state

Follow rule 1. Look for:

- A release section in `CONTRIBUTING.md`, or a release document.
- Release configs, such as `release-please-config.json`, `.changeset/`, `.goreleaser.yaml`, or `.github/release.yml`, and workflows that run on a tag push.

If an automated tool creates the tags or releases, tell the user and do not tag by hand.
If a workflow creates the release from a pushed tag, do not run `gh release create`. The OK to push the tag is then also the OK to publish.

Then check the state:

1. Find the default branch with `git symbolic-ref --short refs/remotes/origin/HEAD`, then run `git fetch --tags origin`. If SSH fails for this or a later git command, follow rule 11.
1. Check that you are on the default branch, `git status --porcelain` is empty, and `git rev-parse HEAD` equals `git rev-parse origin/<default>`.
1. Check CI on that commit. Read both lists, because CI services report to either one:

   ```shell
   gh api "repos/{owner}/{repo}/commits/<sha>/check-runs?per_page=100" --jq '.check_runs[] | [.name, .status, .conclusion] | @tsv'
   gh api "repos/{owner}/{repo}/commits/<sha>/status" --jq '.statuses[] | [.context, .state] | @tsv'
   ```

Stop when a check failed or still runs. When both lists are empty, say that no CI result exists for this commit. If the repository has CI configuration, ask before you go on.

Without `gh` or GitHub access, say what you could not check, and ask the user.

Done when: you know the release rules, and the commit to release is current and passed CI, or you told the user what is missing.

### 2. Find what changed

1. Name the component. A repository with several components, such as plugins or packages, releases one at a time. Ask when it is unclear.
1. Find the previous tag of the same component. `<prefix>` is the part before the number, such as `v` or `<component>-v`:

   ```shell
   git -c versionsort.suffix=- tag --merged HEAD --list '<prefix>[0-9]*' --sort=-v:refname
   ```

   Take the first one. For a stable release, skip prereleases such as `-rc.1`.
1. List the commits. Add `-- <path>` only when the repository has several components:

   ```shell
   git log --first-parent --format='%h %s' <previous-tag>..HEAD -- <path>
   ```

   For the first release there is no previous tag: use `HEAD` in place of `<previous-tag>..HEAD`.
1. Find the pull request of each commit:

   ```shell
   gh api "repos/{owner}/{repo}/commits/<sha>/pulls" --jq '.[] | select(.merged_at != null and .base.ref == "<default>") | .number'
   ```

   Count each pull request once. Read it with `gh pr view <number> --json title,body`.
1. Read the full messages of the commits it brings in, to find `BREAKING CHANGE:`: `git log --format=%B <sha>^1..<sha>`.

A commit with no pull request is a direct commit: use its message. Without `gh`, use the commit messages only, and say so.

Done when: every commit in the range has a pull request or is listed as a direct commit.

### 3. Choose the version

A written rule wins. Without one, sort the changes by their effect on users, not by file type. A file that users run or read, such as a Markdown skill or a user guide, is part of the product.

| Changes since the previous tag | Next version |
|---|---|
| A breaking change | MAJOR. Before 1.0.0: MINOR |
| New behavior users can use (`feat`) | MINOR |
| Only fixes, speed (`perf`), or other changes users notice | PATCH |
| Only contributor docs, tests, CI, or chores | No release. Say so and stop |

Show the number, the changes behind it, and the rule.

If a manifest already holds the version, check it. It must be higher than the previous tag and large enough for the changes. Report a mismatch, and do not tag.

A MAJOR bump, or the move from 0.x to 1.0.0, needs a separate approval. List the breaking changes and what stops working, and ask about the number alone. Never propose it as a routine step.

Name the tag by the written rule. The default is `v1.2.3`, `<component>-v1.2.3` for several components, or `<plugin>--v1.2.3` for Claude Code plugins.
When existing tags use another form, ask which to follow.

Then check that the tag is free (rule 4). All three must find nothing: `git rev-parse -q --verify refs/tags/<tag>`, `git ls-remote --tags origin <tag>` (SSH fails: rule 11), and `gh release view <tag>`.

Done when: the user can see why this version and tag are right.

### 4. Write the notes

Use `assets/release_notes_template.md` in this skill's base directory, unless a written rule sets another format.

The source for each pull request is its "Release note" section, or a line that starts with "Release note". Without one, rewrite its title and body for users. Leave out "None" notes, and tell the user when the diff shows a user effect anyway.

Sort each change by its effect. The usual signals:

| Signal | Section |
|---|---|
| `!`, `BREAKING CHANGE:`, or a removal | Breaking changes |
| `feat` | Added |
| `fix` | Fixed |
| `perf` | Changed. Fixed only when it repairs a slowdown |
| Something is now deprecated | Deprecated |
| Another change in existing behavior | Changed |
| Unclear | Ask the user |

Only the user can say whether a change fixes a vulnerability: never decide that alone. Unless the request already says, ask once per release, in step 5. When you stop after the notes, ask with the notes.
If yes, put the change under Security. If the fix is under embargo, leave it out until the user says it can go in (rule 10).

Line rules:

- One line per change, ending with the pull request number `(#123)`, or the commit hash for a direct commit.
- Name flags, output fields, and config keys exactly, in backticks.
- Say what the user notices, not how the code changed.
- Leave out a bug that was added and fixed after the previous tag.
- In a repository with several components, keep only what concerns this component.

A pull request text can leave out a change. Read the commit messages, and the diff of manifests and build files, for example for a raised minimum runtime version or a security update.

Remove empty sections and all hints. Make "Full changelog" a real link: `https://github.com/<owner>/<repo>/compare/<previous-tag>...<tag>`. Remove it for a first release.
Check each line against the diff, not only the pull request text (rule 3). Write the notes to a file outside the repository.

Done when: each line matches the diff, and no hint is left.

### 5. Show the plan and wait

Follow rule 2. Show the user the version and its reasons, the tag name, the commit, the tag message, and the notes. Add the exact commands for steps 6 and 7.

Unless the user already answered, ask in the same message whether any change fixes a vulnerability (step 4). If the answer is yes, change the notes and the tag message. Show them again, and get the user's OK before you tag.

Say that pushing the tag is the point of no return. Some package systems, such as Go modules, serve a version as soon as its tag exists.

Done when: the user approved the plan and you know the answer about vulnerabilities. Until then, create no tag, push nothing, and create no release.

### 6. Tag and draft

1. Check the name: `git check-ref-format refs/tags/<tag>`.
1. Write the tag message to a file: `Release <tag>`, a blank line, then the bullets from the notes.
1. Create an annotated tag:

   ```shell
   git tag -a --cleanup=whitespace -F <message-file> <tag> <sha>
   ```

   Keep `--cleanup=whitespace`: by default git deletes lines that start with `#`, such as a wrapped `#123`.
   When `git config user.signingkey` or `git config tag.gpgSign` is set, use `-s` instead of `-a`.
1. Push this one tag by name, never with `--tags`: `git push origin refs/tags/<tag>`. If SSH fails, follow rule 11.
1. Create a draft release. Add `--prerelease` for a prerelease version:

   ```shell
   gh release create <tag> --draft --verify-tag --title <tag> --notes-file <notes-file>
   ```

Done when: the draft release exists, and the user has its URL.

### 7. Publish

Publish only when the user says so. One answer can approve steps 6 and 7 together.

```shell
gh release edit <tag> --draft=false
gh release view <tag> --json url,isDraft,isPrerelease
```

Done when: `isDraft` is `false`, or the user chose to keep the draft.

## When a release is bad

- Never move, force, or delete a published tag. Never run `gh release delete`.
- Propose a new patch version that fixes the problem. For Go, also add a `retract` line for the bad version in `go.mod`.
- Tag rulesets and immutable releases are repository settings. Warn when they affect a release, and never change them.
- Move a major tag, such as `v1`, only when the repository publishes GitHub Actions and the user asks for it.
