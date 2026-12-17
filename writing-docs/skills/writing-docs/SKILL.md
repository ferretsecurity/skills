---
name: writing-docs
description: Write and edit repository docs. Use when creating or changing README.md, docs/*.md pages, CONTRIBUTING.md, ARCHITECTURE.md, SECURITY.md, MAINTAINERS.md, or GLOSSARY.md, or when documenting a new feature, flag, or behavior.
---

# Writing docs

Docs follow the [GitLab documentation guidelines](https://docs.gitlab.com/development/documentation/), with the [differences](#differences-from-the-gitlab-guidelines) listed below.
This file restates the parts you apply on every edit. For anything it does not cover, the GitLab guide is the reference.

## Steps

### 1. Place the content

Decide where each piece of content belongs, using the [doc map](#doc-map) and the [topic types](#topic-types-and-page-order).
Extend the page that already covers the feature before creating a new page.

Done when: for every piece of content you can name the target file, the heading, and the topic type.

### 2. Start from a template

For a new file, copy its template from `assets/`: `README.md`, `docs-index.md` for `docs/README.md`, `overview-page.md`, `feature-page.md`, `CONTRIBUTING.md`, `ARCHITECTURE.md`, `SECURITY.md`, `MAINTAINERS.md`.
For `GLOSSARY.md`, follow the Structure and Rules sections of `assets/GLOSSARY-FORMAT.md`.
Keep the section order. Delete sections the repository has no content for.
An HTML comment marks an optional section: keep the comment unchanged, or replace it with the filled-in section.

Done when: no `<placeholder>` remains outside HTML comments.

### 3. Write

Apply the [page rules](#page-rules) and the [writing rules](#writing-rules).
Run every command you document and use its real output, trimmed.
Check every flag, path, file name, and field name against the code.
When the tool behaves inconsistently, for example one flag printed in two forms, ask the user to choose.
The choices are a ticket to change the tool, or an explanation in the docs.

Done when: every command, flag, path, and output in your change is verified by running it or by reading the code.

### 4. Lint

From the repository root, run both linters on the files you changed.
`<skill-dir>` is this skill's base directory, which Claude Code shows when the skill loads.

```shell
vale --config <skill-dir>/lint/.vale.ini <files>
npx --yes markdownlint-cli2@0.23.2 --config <skill-dir>/lint/.markdownlint-cli2.yaml <files>
```

The markdownlint version matches the GitLab commit that the lint config comes from, so every run gives the same results.

Fix every error. For each warning and suggestion, fix it or keep the text and state the reason in your report.
If a linter is not installed, tell the user and continue with the other.

Done when: each installed linter reports zero errors, and every remaining warning has a stated reason.

### 5. Check

Confirm each item for every page you changed:

- The page opens with its purpose, and each task lists its prerequisites.
- A runnable command appears within the first 30 lines of the README and of each feature page.
- Each task whose result the reader must check shows the expected output.
- Each troubleshooting heading names the symptom or error text the reader sees.
- Every project term matches `GLOSSARY.md`.
- Every relative link resolves: the linked file exists (`test -f <path>`), and each anchor matches a heading in that file.
- `docs/README.md` links to every other doc in the doc map, and `README.md` links to `docs/README.md`.
- Each feature page has a `## Related topics` section.

Done when: every item holds, or your report names the item that fails and why.

## Doc map

Navigate by feature, not by document type: everything about one feature lives on that feature's page.

| File | Holds |
|------|-------|
| `README.md` | Front door: what the tool is, install, quick start, short main tasks, and links to `docs/README.md` and, when there is one, the overview. Holds only what a new user needs to install and run the tool for the first time. Other facts go on feature pages. Under about 150 lines. |
| `docs/README.md` | Docs index: links to every other doc, grouped by what the reader wants to do. The overview, when there is one, comes first. GitHub shows this file when a reader opens the `docs/` folder. |
| `docs/<overview>.md` | Optional overview, for a tool with a flow of three or more steps. See [Overview page](#overview-page). |
| `docs/cli.md` | For a command-line tool: every command, flag, and exit code. |
| `docs/<feature>.md` | One page per feature: concept, tasks, reference, related topics, troubleshooting. |
| `CONTRIBUTING.md` | Development setup, tests and lint, repository-specific contributor tasks, the pull request checklist, and review and approval. |
| `ARCHITECTURE.md` | Bird's eye view, code map, invariants, boundaries, cross-cutting concerns. |
| `SECURITY.md` | Private vulnerability reporting, response timeline, supported versions, disclosure. |
| `MAINTAINERS.md` | Who maintains the project and which areas each person owns. |
| `GLOSSARY.md` | Project terms, in the format of `assets/GLOSSARY-FORMAT.md`. |

Docs describe current behavior. What changed goes in release notes and pull request descriptions, instead of a `CHANGELOG.md`.

### Overview page

The overview shows how the parts of the tool work together, and sends the reader to the feature pages for details.

- Follow one example through every step, so the reader follows one story.
- Give each step at most three sentences and a link to its feature page.
- Put each fact on its feature page first, and only then summarize it in the overview. Then the two pages cannot disagree.
- Keep the overview to about 100 lines, so a reader finishes it in one sitting.

The overview has its own order: the example, then one heading per step, then `## Related topics`.

## Topic types and page order

Each heading starts one topic, and each topic has one type:

| Type | Purpose | Title | Body |
|------|---------|-------|------|
| Concept | What something is and when it matters | Noun: "Custom rules" | One or two paragraphs. May link inline to its tasks. |
| Task | Steps to do one thing | Verb and noun: "Write a custom rule" | Optional one-line intro, a `Prerequisites:` list, numbered steps, and example output when the reader must check the result. |
| Reference | Facts to look up | Noun: "Rule file keys" | A table or a list. |
| Troubleshooting | Fix one problem | The error text or symptom: "Error: `rule file not found`" | The cause in one sentence, then the fix. |

A page follows this order: concept, then tasks and reference, then `## Related topics` (a list of links), then `## Troubleshooting` last.

## Page rules

- Open every page with one or two sentences on what it is for, so a reader who lands on it directly knows where they are.
- Put a runnable command within the first 30 lines. Explain after the reader has something working.
- Link a project term or feature to the page that explains it at its first mention on a page. Later mentions stay plain text, so links do not crowd the page.
- Use headings that name the content, for example "Rule file keys" instead of "Overview" or "Details".
- Write one `# Title` per file as plain Markdown, with no front matter.
- Number ordered steps with `1.` on every item, so reordering needs no renumbering.

## Differences from the GitLab guidelines

GitLab writes for its own docs website, so some of its rules do not fit a repository. Where this file and GitLab differ, follow this file.
The rules above already cover these differences:

- `README.md` as the front door, and `docs/README.md` as the docs index.
- A plain `# Title`.
- One root `GLOSSARY.md`.
- Inline links at the first mention of a term.

Two more differences:

- Docs carry no tier, offering, or version-history badges.
- Files in `docs/` use lowercase names with dashes, for example `custom-rules.md`. GitLab uses underscores. Root files keep their usual uppercase names.

## Writing rules

1. Write in active voice and name who acts: the user, the tool, or the component. Then readers and agents can tell who does each action.
1. Describe current behavior in present tense. Future and past tense hide whether something works now.
1. Use each term exactly as `GLOSSARY.md` defines it, and use only that term. Add a missing project term to `GLOSSARY.md` before you rely on it. A synonym reads as a different concept, especially to an agent.
1. Give one action per step, as an imperative, with the condition or location first: "In `rules.yaml`, add ...". Readers act before they finish a long step.
1. Write "for example" and "that is" in full. Describe behavior without judging its difficulty. State what is true now, without dates or promises. These match the GitLab word list; ease words frustrate readers who struggle, and status words go stale.
1. Use plain words instead of idioms and jargon. Idioms and jargon fail non-native readers and translation.
1. Put parallel items in a list or a table. A list is easier to scan than a long sentence.
1. Keep sentences to 25 words or fewer. Short sentences are the one rule all controlled languages share, and the GitLab lint checks it.
1. State requirements with "must" or "must not", recommendations with "should", and options with "can". These words have fixed meanings; phrases like "need to" or "ideally" leave the obligation unclear.
1. Name exact values: the command, flag, path, file name, field name, or exit code. Vague instructions make agents guess.
1. Show the expected output for every task whose result the reader must check. Give every non-obvious rule a one-sentence reason. Readers compare against examples, and reasons let them apply a rule to a new case.
1. For each config file the project reads, give a reference of every key: whether it is required, its allowed values, and its default. Readers guess keys that appear only in examples.
1. For each state, label, or code the project prints or returns, say what it means and what the reader should do next. Readers cannot act on output they cannot interpret.

## Improving this skill

When the user corrects your docs for the same reason twice, propose adding or sharpening a rule in this file, with its one-line reason.

## Sources

- GitLab: [topic types](https://docs.gitlab.com/development/documentation/topic_types/), [style guide](https://docs.gitlab.com/development/documentation/styleguide/), [word list](https://docs.gitlab.com/development/documentation/styleguide/word_list/)
- Glossary format: [mattpocock/skills GLOSSARY-FORMAT.md](https://github.com/mattpocock/skills/blob/main/skills/engineering/domain-modeling/GLOSSARY-FORMAT.md), copied in `assets/`
- Architecture template: [matklad, ARCHITECTURE.md](https://matklad.github.io/2021/02/06/ARCHITECTURE.md.html)
- Security, maintainers, and contributing templates: [CNCF project template](https://github.com/cncf/project-template)
