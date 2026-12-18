# Glossary rules

Apply these rules when you create or change `GLOSSARY.md`, together with the Structure, Rules, and "Single vs multi-context repos" sections of `assets/GLOSSARY-FORMAT.md`.

- Put term groups as `###` headings under `## Language`.
- Write a term in sentence case in its entry, for example `**Custom rule**:`. In a sentence, write it in lowercase, for example `a **custom rule**`, unless it is a proper noun. This replaces the capitalized terms in the examples of `GLOSSARY-FORMAT.md`.
- If the repository has a glossary under another name, such as `CONTEXT.md` or `docs/glossary.md`, ask the user first, as step 1 of `SKILL.md` says. If they agree, rename it to `GLOSSARY.md` and update every link to it. Merge two glossaries that cover the same part of the project. When the repository has a `GLOSSARY-MAP.md`, keep one glossary per part, as `GLOSSARY-FORMAT.md` describes.
- Define concepts in the glossary. When a concept's allowed values are its meaning, list them, for example the states of an order: pending, paid, shipped. Document field names and CLI flags on reference pages, and link to them.
- When a term is new or has several names in the code and docs, agree on it with the user before you add it. If the `domain-modeling` skill is installed, use it for this.
- When the docs use a short form of a term widely, name it in the term's entry, for example "a *config* for short". The short form then counts as the term.
