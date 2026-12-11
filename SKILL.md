---
name: writing-docs
description: Write and edit repository docs to the team standard, based on the GitLab documentation guidelines. Use when creating or changing README.md, docs/*.md feature pages, CONTRIBUTING.md, ARCHITECTURE.md, SECURITY.md, MAINTAINERS.md, or GLOSSARY.md.
---

# Writing docs

Docs follow the [GitLab documentation guidelines](https://docs.gitlab.com/development/documentation/) with the exceptions listed below.
This file restates the parts you apply on every edit. For anything it does not cover, the GitLab guide is the reference.

## Steps

### 1. Place the content

Decide where each piece of content belongs, using the [doc map](#doc-map) and the [topic types](#topic-types-and-page-order).
Extend the page that already covers the feature before creating a new page.

Done when: for every piece of content you can name the target file, the heading, and the topic type.

### 2. Start from a template

For a new file, copy its template from `assets/`: `README.md`, `feature-page.md`, `CONTRIBUTING.md`, `ARCHITECTURE.md`, `SECURITY.md`, `MAINTAINERS.md`.
For `GLOSSARY.md`, follow `assets/GLOSSARY-FORMAT.md`.
Keep the section order. Delete sections the repository has no content for.

Done when: no `<placeholder>` remains in the new file.

### 3. Write

Apply the [page rules](#page-rules) and the [writing rules](#writing-rules).
Run every command you document and use its real output, trimmed.
Check every flag, path, file name, and field name against the code.

Done when: every command, flag, path, and output in your change is verified by running it or by reading the code.

### 4. Lint

From the repository root, run both linters on the files you changed:

```shell
vale --config .claude/skills/writing-docs/lint/.vale.ini <files>
npx --yes markdownlint-cli2 --config .claude/skills/writing-docs/lint/.markdownlint-cli2.yaml <files>
```

Fix every error. For each warning and suggestion, fix it or keep the text and state the reason in your report.
If a linter is not installed, tell the user and continue with the other.

Done when: both linters report zero errors, and every remaining warning has a stated reason.

### 5. Check

Confirm each item for every page you changed:

- The page opens with its purpose, and each task lists its prerequisites.
- A runnable command appears on the first screen of the README and of each feature page.
- Each task has an example with its expected output.
- Each troubleshooting heading names the symptom or error text the reader sees.
- Every project term matches `GLOSSARY.md`.
- Every relative link and anchor resolves.
- The README links to every feature page.

Done when: every item holds, or your report names the item that fails and why.

## Doc map

Navigate by feature, not by document type: everything about one feature lives on that feature's page.

| File | Holds |
|------|-------|
| `README.md` | Front door: what the tool is, install, quick start, short main tasks, links to every other doc. Under about 150 lines. |
| `docs/<feature>.md` | One page per feature: concept, tasks, reference, related topics, troubleshooting. |
| `CONTRIBUTING.md` | Development setup, tests and lint, repository-specific contributor tasks, the pull request checklist, and review and approval. |
| `ARCHITECTURE.md` | Bird's eye view, code map, invariants, boundaries, cross-cutting concerns. |
| `SECURITY.md` | Private vulnerability reporting, response timeline, supported versions, disclosure. |
| `MAINTAINERS.md` | Who maintains the project and which areas each person owns. |
| `GLOSSARY.md` | Project terms, in the format of `assets/GLOSSARY-FORMAT.md`. |

Move a section to its own page when it grows large: a long reference table, or five or more troubleshooting topics.
Docs describe current behavior. Release notes and pull request descriptions record what changed.

## Topic types and page order

Each heading starts one topic, and each topic has one type:

| Type | Purpose | Title | Body |
|------|---------|-------|------|
| Concept | What something is and when it matters | Noun: "Custom rules" | One or two paragraphs. May link inline to its tasks. |
| Task | Steps to do one thing | Verb and noun: "Write a custom rule" | Optional one-line intro, a `Prerequisites:` list, numbered steps, example output. |
| Reference | Facts to look up | Noun: "Rule file keys" | A table or a list. |
| Troubleshooting | Fix one problem | The error text or symptom: "Error: `rule file not found`" | The cause in one sentence, then the fix. |

A page follows this order: concept, then tasks and reference, then `## Related topics` (a list of links), then `## Troubleshooting` last.

## Page rules

- Open every page with one or two sentences on what it is for, so a reader who lands on it directly knows where they are.
- Put a runnable command as early as the page allows. Explain after the reader has something working.
- Use headings that name the content, for example "Rule file keys" instead of "Overview" or "Details".
- Write one `# Title` per file as plain Markdown, with no front matter.
- Number ordered steps with `1.` on every item, so reordering needs no renumbering.
- Name files in `docs/` in lowercase with dashes. Root files keep their usual uppercase names.

## Exceptions to the GitLab guidelines

GitLab writes for its own docs website. In a repository:

- `README.md` is the front door. GitLab uses `_index.md`.
- Titles are a plain `# Title`. GitLab puts titles and metadata in front matter.
- Docs carry no tier, offering, or version-history badges. GitLab adds them for its product tiers.
- One `GLOSSARY.md` lives at the root. GitLab puts glossaries inside feature pages.
- Concept topics may link inline to their tasks. GitLab relies on its website navigation, which a Markdown file lacks.

## Writing rules

1. Write in active voice and name who acts: the user, the tool, or the component. Then readers and agents can tell who does each action.
1. Describe current behavior in present tense. Future and past tense hide whether something works now.
1. Use each term exactly as `GLOSSARY.md` defines it, and use only that term. A synonym reads as a different concept, especially to an agent.
1. Give one action per step, as an imperative, with the condition or location first: "In `rules.yaml`, add ...". Readers act before they finish a long step.
1. Write "for example" and "that is" in full. Describe behavior without judging its difficulty. State what is true now, without dates or promises. These match the GitLab word list; ease words frustrate readers who struggle, and status words go stale.
1. Use plain words. Define each project term in `GLOSSARY.md` before you rely on it. Idioms and jargon fail non-native readers and translation.
1. Put parallel items in a list or a table. A list is easier to scan than a long sentence.
1. Keep sentences to 25 words or fewer. Short sentences are the one rule all controlled languages share, and the GitLab lint checks it.
1. State requirements with "must" or "must not", recommendations with "should", and options with "can". These words have fixed meanings; phrases like "need to" or "ideally" leave the obligation unclear.
1. Name exact values: the command, flag, path, file name, field name, or exit code. Vague instructions make agents guess.
1. Give every task a runnable example with its expected output, and give every non-obvious rule a one-sentence reason. Readers copy examples, and reasons let them apply a rule to a new case.

## Improving this skill

When the user corrects your docs for the same reason twice, propose adding or sharpening a rule in this file, with its one-line reason.

## Sources

- GitLab: [topic types](https://docs.gitlab.com/development/documentation/topic_types/), [style guide](https://docs.gitlab.com/development/documentation/styleguide/), [word list](https://docs.gitlab.com/development/documentation/styleguide/word_list/)
- Glossary format: [mattpocock/skills GLOSSARY-FORMAT.md](https://github.com/mattpocock/skills/blob/main/skills/engineering/domain-modeling/GLOSSARY-FORMAT.md), copied in `assets/`
- Architecture template: [matklad, ARCHITECTURE.md](https://matklad.github.io/2021/02/06/ARCHITECTURE.md.html)
- Security, maintainers, and contributing templates: [CNCF project template](https://github.com/cncf/project-template)
