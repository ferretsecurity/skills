# Architecture

<name> is organized as described below, for contributors who need to find their way around the code.
The content changes rarely, so it is revised a few times a year rather than on every change.

## Bird's eye view

<The problem the code solves, and how data flows from input to output, in a few sentences.>

## Code map

<One entry per top-level package or directory, in the order `tree` shows them.
Name files and types as code text, for example `internal/scan`, so readers find them with symbol search. Links go stale.>

### `<path>`

<What lives here and what to look for, in one to three sentences.>

## Invariants

- <Something that must stay true. Invariants are often an absence, for example "`<package>` never imports `<package>`".>

## Boundaries

- <A boundary between layers or systems, and the interface that crosses it.>

## Cross-cutting concerns

### Testing

<Where tests live and how they are organized.>

### Errors

<How errors are created, wrapped, and reported.>

### Configuration

<Where configuration comes from and how it reaches the code.>
