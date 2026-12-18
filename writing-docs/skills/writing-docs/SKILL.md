---
name: writing-docs
description: Write, edit, and audit repository docs. Use when creating or changing README.md, files under docs/, CONTRIBUTING.md, ARCHITECTURE.md, SECURITY.md, MAINTAINERS.md, or GLOSSARY.md, when documenting a new feature, option, or behavior, or when auditing docs.
---

# Writing docs

Docs follow the [GitLab documentation guidelines](https://docs.gitlab.com/development/documentation/), with the [differences](#differences-from-the-gitlab-guidelines) listed below.
This file restates the parts you apply on every edit.
For a case this file does not cover, read the matching page of the GitLab guide instead of relying on memory. Name the page in your report.

## Steps

For a small change that adds no page or section, such as a typo fix or an updated sentence, skip steps 1 and 2.
Apply step 3 to the lines you changed, lint the changed files, and run only the step 5 items that your change touches.

### 1. Place the content

Decide where each piece of content belongs, using the [doc map](#doc-map) and the [topic types](#topic-types-and-page-order).
Fetch the default branch first, for example `git fetch origin`. Read the pages from it with `git show origin/<default>:<path>`, because your local files can be older.
If your branch is behind the default branch, tell the user before you edit. Without a remote, read the local pages.
A repository can have a convention that this file contradicts, such as front matter, file names, a glossary name, or a `CHANGELOG.md`. Ask the user before you edit. The choices are to keep the repository's convention, or to follow this file. If no one can answer, keep the convention and name the difference in your report.
Extend the page that already covers the feature before creating a new page.
Some pages must change with the code, such as a list of supported formats or a CLI reference. When you add one, add a line to `CONTRIBUTING.md` that says which code change requires updating it.

Done when: for every piece of content you can name the target file, the heading, and the topic type.

### 2. Start from a template

For a new file, copy its template from `assets/`: `README.md`, `docs-index.md` for `docs/README.md`, `overview-page.md`, `feature-page.md`, `CONTRIBUTING.md`, `ARCHITECTURE.md`, `SECURITY.md`, `MAINTAINERS.md`.
When you create or change `GLOSSARY.md`, read `references/glossary.md` first.
Keep the section order. Delete sections the repository has no content for.
An HTML comment marks an optional section: fill it in, or delete it.

To restructure a file or move text between pages, keep three separate changes. First move the text or rename the file. Then correct the facts you verified in step 3, then restructure.
If the user asks you to commit, make one commit per change. Then `git log --follow` keeps the history, and each fact change stays visible in review.
Without a request to commit, tell the user how the changes split.
After restructuring, check that every sentence of the old file is in the new one, or was removed on purpose.

Done when: no `<placeholder>` remains outside HTML comments.

### 3. Write

Apply the [page rules](#page-rules) and the [writing rules](#writing-rules).
Run each documented command that only reads, and use its real output, trimmed. Check that the output matches what the text says the command does.
Run a command that writes files in a temporary copy of the repository.
Check a command that publishes, deploys, deletes, installs, or calls a remote service against the code or its `--help` instead of running it. List it in your report as not run.
Check every flag, path, file name, and field name against the code.
Check moved text like new text. Verify each fact by running it or by reading the code. When you can do neither, keep the text, and list it in your report as unverified. The user decides.

When the project behaves inconsistently, for example one option spelled two ways, ask the user to choose.
The choices are a ticket to change the project, or an explanation in the docs.
When the project has a bug or a gap, tell the user, so they can record it. Document how the project works now, with a workaround if there is one, without waiting for the fix.
Write a promise to readers, such as a response time or a supported version, only with a value a maintainer gave you. Otherwise delete that section, and tell the user which decisions the maintainers must make.

Then run the [sentence check](#sentence-check) on every sentence you wrote.

Each section you changed has a size budget, in prose words without code blocks and tables:

| Section | Budget |
|---------|--------|
| Opening, before the first task | About 150 words |
| Each task section | About 250 words |
| Each reference section, text outside tables | About 300 words |

Other sections have no budget. To count the words of each section in a file, run:

```shell
awk '/^[ \t]*```/{c=!c;next} c||/^[ \t]*\|/{next} /^#/{if(h)print n, h; h=$0; n=0; next} {n+=NF} END{print n, h}' <file>
```

When a section is over its budget, cut what the reader does not need first, then split the section or keep it.
Keep every fact the reader needs, even over budget. The user decides.

Done when: every command, flag, path, and output in your change is verified by running it or by reading the code.
Your report names the sentences you deleted or split, and each section that is over budget, by how much, and why.

### 4. Lint

From the repository root, run both linters on the files you changed.
`<skill-dir>` is this skill's base directory, which Claude Code shows when the skill loads.

```shell
vale --config <skill-dir>/lint/.vale.ini <files>
npx --yes markdownlint-cli2@0.23.2 --config <skill-dir>/lint/.markdownlint-cli2.yaml <files>
```

The markdownlint version matches the GitLab commit that the lint config comes from, so every run gives the same results.

Fix every error. For each warning, fix it or state the reason in your report.
Fix suggestions in the text you wrote, and report the rest as a count per rule.
If a linter is not installed, tell the user and continue with the other. If neither linter is installed, tell the user, and report step 4 as not done.

Done when: each installed linter reports zero errors, and every remaining warning has a stated reason.

### 5. Check

Confirm each item for every page you changed. When an item does not fit the page, for example task items on `GLOSSARY.md`, mark it as not applicable:

- The page opens with its purpose, and each task lists the prerequisites that the page's setup section does not already cover.
- The README and each feature page show the first thing the reader does within the first 30 lines.
- Each task whose result the reader must check shows the expected output.
- Each troubleshooting heading names the symptom or error text the reader sees.
- Every project term matches `GLOSSARY.md`.
- Every relative link outside HTML comments resolves: the linked file or folder exists (`test -e <path>`), and each anchor matches a heading in that file. When you rename or remove a heading, search all docs for links to its old anchor.
- Every table starts with a header row and a `|---|` line. Without them, the rows render as one paragraph, and the linters do not report it.
- When there is a `docs/README.md`, it links to every user page, not records or decision records, and `README.md` links to it.
- Each feature page has `## Related topics`, followed only by `## Troubleshooting`, if there is one.

Done when: every item holds or does not apply, and your report names each item that fails or does not apply, and why.
Text you added in steps 4 and 5 has passed the sentence check. The word counts in your report come from the final text.

## Audit existing docs

To report how the existing docs meet this skill without changing them, read `references/audit.md` and follow it instead of the steps above.

## Doc map

Navigate by feature, not by document type: everything about one feature lives on that feature's page.

| File | Holds |
|------|-------|
| `README.md` | Front door: what the project is, install, quick start, short main tasks, and links to `docs/README.md` and, when there is one, the overview. Holds only what a new user needs to install and use the project for the first time. Other facts go on feature pages. Under about 150 lines. |
| `docs/README.md` | Docs index: links to every user page, grouped by what the reader wants to do. The overview, when there is one, comes first. GitHub shows this file when a reader opens the `docs/` folder. |
| `docs/<overview>.md` | Optional overview, for a project with a flow of three or more steps. Before you write or change it, read `references/overview-page.md`. |
| `docs/cli.md` | For a command-line tool: every command, flag, and exit code. |
| `docs/<feature>.md` | One page per feature: concept, tasks, reference, related topics, troubleshooting. |
| `docs/adr/NNNN-slug.md` | Optional decision records. Use them when the repository already keeps decision records, or the user asks for one. One decision per file, when it is hard to reverse, surprising without context, and a real trade-off. Write a record only when the reason is known. If the `domain-modeling` skill is installed, use it to write the record. |
| `docs/<records>/` | Optional folders of records, such as research findings or test results. |
| `CONTRIBUTING.md` | Development setup, tests and lint, repository-specific contributor tasks, where docs and other material go, the pull request checklist, and review and approval. |
| `ARCHITECTURE.md` | Bird's eye view, code map, invariants, boundaries, cross-cutting concerns. |
| `SECURITY.md` | Private vulnerability reporting, response timeline, supported versions, disclosure. |
| `MAINTAINERS.md` | Who maintains the project and which areas each person owns. |
| `GLOSSARY.md` | Project terms, in the format of `assets/GLOSSARY-FORMAT.md`. |

In a repository with several packages or plugins, the root `README.md` lists them in a table and links to each one's README.
Each package README follows the README rules and template: install steps, quick start, and main tasks go there.

Docs describe current behavior. What changed goes in release notes and pull request descriptions, instead of a `CHANGELOG.md`.
Keep plans, designs, and proposals for work not built yet out of the user docs. Put them where the project keeps plans: an issue by default.

Some files in `docs/` are records, not user pages: research findings or test results, each true on a stated date.
Before you create, change, link, or delete a record, read `references/records.md`.

## Topic types and page order

Each heading starts one topic, and each topic has one type:

| Type | Purpose | Title | Body |
|------|---------|-------|------|
| Concept | What something is and when it matters | Noun: "Custom rules" | One or two paragraphs. May link inline to its tasks. |
| Task | Steps to do one thing | Verb and noun: "Write a custom rule" | Optional one-line intro, a `Prerequisites:` list, numbered steps, and example output when the reader must check the result. |
| Reference | Facts to look up | Noun: "Rule file keys" | A table or a list. |
| Troubleshooting | Fix one problem | The error text or symptom: "Error: `rule file not found`" | The cause in one sentence, then the fix. |

README sections keep their usual names, such as Install and Quick start.

A page follows this order: concept, then tasks and reference, then `## Related topics` (a list of links), then `## Troubleshooting` last.

## Page rules

- Open every page with one or two sentences on what it is for.
- A feature page leaves how the project works to the overview. When there is an overview, link from the opening to the step the feature belongs to. For example: "For where custom rules fit in a run, see How the project works". Lookup pages, such as a CLI reference, skip that link.
- Within the first 30 lines, show the first thing the reader does. It can be a command to run, code to paste, a file to create, or an install step. Explain after the reader has something working.
- Link a project term or feature to the page that explains it at its first mention on a page. Later mentions stay plain text, so links do not crowd the page.
- Use headings that name the content, for example "Rule file keys" instead of "Overview" or "Details".
- Write one `# Title` per file as plain Markdown, with no front matter.
- Name a feature page after its feature, with a noun, for example "Custom rules". A page that holds only one task takes the task's title, for example "Run the tests in CI".

## Differences from the GitLab guidelines

GitLab writes for its own docs website, so some of its rules do not fit a repository. Where this file and GitLab differ, follow this file.
Two differences are not stated elsewhere in this file:

- Docs carry no tier, offering, or version-history badges.
- Files in `docs/` use lowercase names with dashes, for example `custom-rules.md`. GitLab uses underscores. Root files keep their usual uppercase names.

## Writing rules

1. Write in active voice and name who acts: the user, the project, or the component. Then readers and agents can tell who does each action.
1. Describe current behavior in present tense. Future and past tense hide whether something works now.
1. Use each term exactly as `GLOSSARY.md` defines it, and use only that term. Add a missing project term to `GLOSSARY.md` before you rely on it. A synonym reads as a different concept, especially to an agent.
1. Give one action per step, as an imperative, with the condition or location first: "In `rules.yaml`, add ...". Readers act before they finish a long step.
1. Write "for example" and "that is" in full. Describe behavior without judging its difficulty. State what is true now, without dates or promises. These match the GitLab word list; ease words frustrate readers who struggle, and status words go stale.
1. Use plain words instead of idioms and jargon. Idioms and jargon fail non-native readers and translation.
1. Put parallel items in a list or a table. A list is easier to scan than a long sentence.
1. Keep sentences to 25 words or fewer. Short sentences are the one rule all controlled languages share. The GitLab lint checks it, but skips words in code, so count a sentence with many file names or commands yourself.
1. State requirements with "must" or "must not", recommendations with "should", and options with "can". These words have fixed meanings; phrases like "need to" or "ideally" leave the obligation unclear.
1. Name exact values: the command, flag, path, file name, field name, or exit code. Vague instructions make agents guess.
1. Show the expected output for every task whose result the reader must check. When the output is short or looks incomplete, say why in the line before it, instead of a bare "Example output:". When an agent or a user interface produces the result, show a short, trimmed sample of it, such as the agent's final report. Give every non-obvious rule a one-sentence reason. Readers compare against examples, and reasons let them apply a rule to a new case.
1. For each config file the project reads, give a reference of every key: whether it is required, its allowed values, and its default. Readers guess keys that appear only in examples.
1. For each state, label, or code the project prints or returns, say what it means and what the reader should do next. Readers cannot act on output they cannot interpret.
1. Spell out an acronym at its first use on each page, in the form `Role-based access control (RBAC)`. Put an acronym that is a code value, such as a field name, in backticks. Readers may not know the acronym, and the Vale `Uppercase` rule accepts it after the first use. If a heading would hold the first use, keep the acronym out of it, and spell it out in the first sentence below.
1. Give the count of a list that can grow, such as supported formats or built-in checks, only on the page that holds the list. Other pages link to the list. This includes words that fix a count, such as "both", "either", or "all three". Then a change to the list needs one edit.
1. When a doc asks the reader for information, such as a version or a log, say how to get it. Readers cannot send what they cannot find.

## Sentence check

Read each sentence you wrote once, and delete or fix a sentence that:

1. Uses a term the reader has not seen, without defining or linking it.
1. Opens a section with the feature instead of the reader's problem or goal.
1. States a fact that another page owns, or that this page already states. Link to the other page, or delete the repeat. A short summary that links to the owning page is fine in the overview and the README.
1. Restates the heading, an example, or a default, so the reader does nothing different.
1. Uses an internal code word, such as a class or variable name, instead of the words the reader sees.
1. Names one thing with a second term.
1. Joins two unrelated facts with "and" or a semicolon. Split it.
1. Repeats an example that shows the same output shape as another.
1. Uses a category word where the exact text exists, such as "unsupported characters" for `:`, `%`, or `$`.
