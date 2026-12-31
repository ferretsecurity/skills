---
name: making-releases
description: Prepare a release, choose the next version number, write release notes, and tag a version on GitHub. Use when releasing or publishing a new version, writing or revising release notes or a release description, deciding what the next version is, or creating a release tag.
---

# Making releases

Before step 1, read `references/rules.md` in this skill's base directory and follow it.

When the user asks only for notes or a version number, stop after that part. Make no tag and no release.

When the release brings a private fix (rule 10), do steps 2 to 5 before the fix is public. After the user's OK, land the fix, do step 1, check that the plan still matches the commit, and do steps 6 and 7 at once.

## Steps

### 1. Read the repository's rules and check the state

Follow rule 1. Look for:

- A release section in `CONTRIBUTING.md`, or a release document.
- Release configs, such as `release-please-config.json`, `.changeset/`, `.goreleaser.yaml`, or `.github/release.yml`, and workflows that run on a tag push.

Check who makes the tag:

- A tool that also makes the tag, such as `release-please`, `changesets`, or `semantic-release`: do not tag. Tell the user how that tool releases, for example by merging its release pull request, and stop.
- A workflow that runs on a pushed tag, such as GoReleaser: tag as in step 6. The OK to push the tag is then also the OK to publish.

Then check the state:

1. `<remote>` is the remote you release to, usually `origin`, with repository `<owner>/<repo>`. If `gh repo view --json nameWithOwner` shows another one, ask.
1. Find the default branch: `git symbolic-ref --short refs/remotes/<remote>/HEAD`, else `gh repo view <owner>/<repo> --json defaultBranchRef`.
1. If `git rev-parse --is-shallow-repository` prints `true`, run `git fetch --unshallow --tags <remote>`. Else run `git fetch --tags <remote>`. `would clobber existing tag` for a moving tag, such as `v1`, is not a failure. If SSH fails for this or a later git command, follow rule 11.
1. Release from the default branch, `<default>`. For a patch to an older version, use its release branch, and read `<default>` as that branch.
1. Check that you are on `<default>`, `git status --porcelain` is empty, and `git rev-parse HEAD` equals `git rev-parse <remote>/<default>`.
1. Check CI on that commit. CI services report to either of two lists. Each command prints the total, then what did not succeed:

   ```shell
   gh api --paginate "repos/<owner>/<repo>/commits/<sha>/check-runs?per_page=100" --jq '.total_count, (.check_runs[] | select(.conclusion != "success") | [.name, .status, .conclusion] | @tsv)'
   gh api --paginate "repos/<owner>/<repo>/commits/<sha>/status?per_page=100" --jq '.total_count, (.statuses[] | select(.state != "success") | [.context, .state] | @tsv)'
   ```

Stop when a check failed or still runs. `skipped` and `neutral` are not failures. When both totals are 0, say that no CI result exists for this commit. If the repository has CI configuration, ask before you go on.

Without `gh` or GitHub access, say what you could not check, and ask the user. Then use the commit messages in place of pull requests, and say so.

Done when: you know the release rules, and the commit to release is current and passed CI, or you told the user what is missing.

### 2. Find what changed

1. Name the component. A repository with several components, such as plugins or packages, releases one at a time. Ask when it is unclear.
1. Find the previous tag of the same component. `<prefix>` is the part before the number, such as `v` or `<component>-v`:

   ```shell
   git -c versionsort.suffix=- tag --merged HEAD --list '<prefix>[0-9]*' --sort=-v:refname
   ```

   Take the first one. For a stable release, skip prereleases such as `-rc.1`.
   Run it also without `--merged HEAD`. If a higher stable tag exists on another branch, tell the user. The new version must be higher than it, unless you release from an older branch.
1. List the commits. Add `-- <path>` only when the repository has several components, with the shared code that this component uses:

   ```shell
   git log --first-parent --format='%h %s' <previous-tag>..HEAD -- <path>
   ```

   With `-- <path>`, also run it without, and tell the user which commits you left out.
   For the first release there is no previous tag: use `HEAD` in place of `<previous-tag>..HEAD`.
1. Find the pull request of each commit:

   ```shell
   gh api "repos/<owner>/<repo>/commits/<sha>/pulls" --jq '.[] | select(.merged_at != null and .base.ref == "<default>") | .number'
   ```

   If this finds nothing and the subject ends in `(#<n>)`, read that pull request.
   Count each pull request once. Read it with `gh pr view <number> -R <owner>/<repo> --json title,body`.
1. Read the full messages of the commits it brings in, to find `BREAKING CHANGE:`: `git log --format=%B <sha>^1..<sha>`. For the root commit, use `git log -1 --format=%B <sha>`.
1. Read `git diff <previous-tag> HEAD` for manifests and build files. Pull request texts can leave out a raised minimum runtime version or a security update.

A commit with no pull request is a direct commit: use its message.

Done when: every commit in the range has a pull request or is a listed direct commit.

### 3. Choose the version

A written rule wins. Without one, sort the changes by their effect on users, not by file type. A file that users run or read, such as a Markdown skill or a user guide, is part of the product.

| Changes since the previous tag | Next version |
|---|---|
| A breaking change, such as a removal or a raised minimum runtime version | MAJOR. Before 1.0.0: MINOR |
| New behavior users can use (`feat`) | MINOR |
| Only fixes, speed (`perf`), or other changes users notice | PATCH |
| Only contributor docs, tests, CI, or chores | No release. Say so and stop |

For a first release, use the version in the manifest. Without one, propose `0.1.0`, and ask.
For a prerelease, choose the stable version first, counted from the last stable tag, and add `-rc.<n>`. From the last `-rc.<n>` to stable, drop the suffix.

Compare each manifest, such as `package.json`, `pyproject.toml`, or `Cargo.toml`, with this version. When one holds a higher version, tell the user and ask. When one holds an older or development version, or a kept `CHANGELOG.md` lacks this release, a version change comes before the tag (step 5).

A MAJOR bump, or the move from 0.x to 1.0.0, needs a separate approval. List the breaking changes and what stops working, and ask about the number alone.

Name the tag by the written rule. The default is `v1.2.3`, `<component>-v1.2.3` for several components, or `<plugin>--v1.2.3` for Claude Code plugins.
A package system that reads tags sets the form. A Go module in a subfolder needs `<folder>/v1.2.3`. From v2 on, the module path in its `go.mod` must end in the major version, such as `/v2`.
When existing tags use another form, ask which to follow.

Then check that the tag is free (rule 4). All three must find nothing: `git rev-parse -q --verify refs/tags/<tag>`, `git ls-remote --tags <remote> refs/tags/<tag>`, and `gh release view <tag> -R <owner>/<repo>`.

Done when: the user can see the version, the changes and rule behind it, and the tag.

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
- Leave out a change that was reverted, and a bug that was added and fixed, after the previous tag.
- In a repository with several components, keep only what concerns this component.

Remove empty sections and all hints. Make "Full changelog" a real link: `https://github.com/<owner>/<repo>/compare/<previous-tag>...<tag>`. Remove it for a first release.
Check each line against the diff, not only the pull request text (rule 3). Write the notes to a file outside the repository.

Done when: each line matches the diff, and no hint is left.

### 5. Show the plan and wait

Follow rule 2. Show the user the version and its reasons, the tag name, the commit, the tag message, and the notes. Add the exact commands for steps 6 and 7.

When step 3 found a version change, plan it instead of the tag. Cover each manifest, its lock file, and a changelog entry that matches the notes. Edit only after the user's OK, then use the `writing-commits` and `writing-prs` skills and stop. After the merge, start again at step 1.

Unless the user already answered, ask in the same message whether any change fixes a vulnerability (step 4). If the answer is yes, change the notes and the tag message. Show them again, and get the user's OK before you tag.

Say that pushing the tag is the point of no return. Some package systems, such as Go modules, serve a version as soon as its tag exists.

Done when: the user approved the plan and you know the answer about vulnerabilities. Until then, create no tag, push nothing, and create no release.

### 6. Tag and draft

1. Write the tag message to a file: `Release <tag>`, a blank line, then the bullets from the notes.
1. Create an annotated tag:

   ```shell
   git tag -a --cleanup=whitespace -F <message-file> <tag> <sha>
   ```

   Keep `--cleanup=whitespace`: by default git deletes lines that start with `#`, such as a wrapped `#123`.
   When `git config user.signingkey` prints a key, or `git config --type=bool tag.gpgSign` prints `true`, use `-s` instead of `-a`. If signing fails, show the error and ask. Never fall back to an unsigned tag.
1. Push this one tag by name, never with `--tags`: `git push <remote> refs/tags/<tag>`. If SSH fails, follow rule 11.
1. Create a draft release. Add `--prerelease` for a prerelease version:

   ```shell
   gh release create <tag> -R <owner>/<repo> --draft --verify-tag --title <tag> --notes-file <notes-file>
   ```

   When a workflow makes the release, skip this command. After the workflow ends, offer to set the approved notes with `gh release edit <tag> -R <owner>/<repo> --notes-file <notes-file>`.

Done when: the draft or the workflow's release exists, and the user has its URL.

### 7. Publish

Skip this step when a workflow published the release. Publish only when the user says so. One answer can approve steps 6 and 7 together.
When another version must stay "Latest", such as a newer major version or the main component, add `--latest=false` to the first command.

```shell
gh release edit <tag> -R <owner>/<repo> --draft=false
gh release view <tag> -R <owner>/<repo> --json url,isDraft,isPrerelease
```

Move a major tag, such as `v1`, only when the repository publishes GitHub Actions and the user asks for it.

Done when: `isDraft` is `false`, or the user chose to keep the draft.

## Revise a published release

1. Read it: `gh release view <tag> -R <owner>/<repo> --json body`.
1. Do step 2 with `--merged <tag>^` to find the previous tag, and with `<tag>` in place of `HEAD` elsewhere. Then do step 4. Skip the CI check and step 3.
1. Show the new text. After the user's OK, run `gh release edit <tag> -R <owner>/<repo> --notes-file <file>`.

## When a release is bad

- Never move, force, or delete a published tag. Never run `gh release delete`.
- Propose a new patch version that fixes the problem. For Go, also add a `retract` line for the bad version in `go.mod`.
- Never change tag rulesets or immutable releases. Warn when they affect a release.
