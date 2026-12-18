# Architecture

Contributors use this map to find where things live in the <name> code and what must stay true.
Update it when the code map, an invariant, or a boundary changes.

## Bird's eye view

<The problem the code solves, and how data flows from input to output, in a few sentences.>

## Code map

<One entry per top-level package or directory, in the order `tree` shows them.
Name files and types as code text, for example `internal/scan`, so readers find them with symbol search. Links go stale.
Name a type instead of copying its definition, because a copy goes stale when the code changes.
For behavior users see, such as exit codes or output fields, link to the feature page.>

### `<path>`

<What lives here and what to look for, in one to three sentences.>

## Invariants

- <Something that must stay true. Invariants are often an absence, for example "`<package>` never imports `<package>`". An invariant can restate a guarantee that users see, because it binds the code.>

## Boundaries

- <A boundary between layers or systems, and the interface that crosses it.>

## Cross-cutting concerns

### Testing

<Where tests live and how they are organized.>

### Errors

<How errors are created, wrapped, and reported.>

### Configuration

<Where configuration comes from and how it reaches the code.>
