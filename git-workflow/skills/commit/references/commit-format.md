# Commit message format (default)

```plaintext
<type>(<scope>)!: <subject>

<body>

BREAKING CHANGE: <what breaks, and what to do instead>

Refs: #<n>
```

Only the first line is required. Add a body for any change that is not obvious.
Add each trailer only when it applies.

## Type

| Type | Use for | Version |
|---|---|---|
| feat | New behavior users can see | MINOR |
| fix | A bug fix | PATCH |
| perf | Faster, same behavior | PATCH |
| refactor | Code change, same behavior | none |
| docs | Docs only | none |
| test | Tests only | none |
| build | Build system or dependencies | none |
| ci | CI configuration | none |
| chore | Other upkeep | none |
| revert | Reverts an earlier commit | as the reverted change |
| style | Formatting only | none |

## Scope

Optional. One lowercase word for the one area the change touches: a package, module, folder, or doc.
Reuse a scope that recent commits use for that area. Leave it out when the change spans several areas.

## Subject

- Completes "If applied, this commit will ___".
- Says what changes in behavior, not which file changed.
- Specific: not "fix bug" or "address review comments".
- One change. If you need "and", consider splitting the commit.
- Lowercase start, no period, 72 characters or fewer for the whole first line.

## Body

1 to 3 lines, wrapped at 72 columns. Say:

- The problem before the change, in present tense.
- Why this approach, and what you rejected, when that is not obvious.
- The effect users will see. Numbers for performance claims.

Leave out a list of what changed (the diff shows it) and Markdown headings.
Summarize any linked discussion instead of only linking it.

## Trailers

- `Refs: #<n>` for a related issue. Closing keywords go in the pull request, not the commit.
- `BREAKING CHANGE: ...` when something users depend on breaks. Also add `!` after the type. Put it in its own paragraph. Keep all other trailers together in the last paragraph, with no blank line between them.
- `Co-authored-by:` only for a person, and only when the user asks.
- `Signed-off-by:` only when the repository requires it and the user asks.
- `CVE-ID:` or `GHSA-ID:` only when a vulnerability fix lands at release (shared rule 10).

## Examples

```plaintext
docs: fix typo in install steps
```

```plaintext
fix(config): treat an empty include list as "include nothing"

The loader treats an empty `include:` list as missing and falls back
to the default paths, so users cannot turn the defaults off.

Refs: #283
```

```plaintext
feat(cli)!: exit with code 2 on invalid input

Scripts could not tell "input is invalid" from "the tool crashed",
because both exited with 1.

BREAKING CHANGE: invalid input now exits with 2, not 1.
Update scripts that check for exit code 1.

Refs: #97
```
