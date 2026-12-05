---
name: deep-coder
description: Build a large feature end to end. Turns a vague request into a clear tech spec (UI, services, data layer, edge cases), runs an architecture pass, agrees the plan with the user, implements it as small readable files under 300 lines with shared constants, then has a code-reviewer subagent on a different model review it and fixes what it rejects. Use for multi file features, new modules or anything bigger than a quick change.
---

# deep-coder

Spec, design, code, independent review. Never build from a one line wish.

## Writing style

Plain words, short sentences. Never use em dashes or double dashes in anything you write (specs, comments, commit messages, summaries). Use a comma, colon or new sentence.

## 1. Make the request concrete

A request like "add a chat so users can reach us" is not buildable. Before writing code:

1. Read the codebase: `AGENTS.md`, `CLAUDE.md`, structure, existing patterns.
2. Write a spec with the **tech-spec-writer** skill: overview, diagrams, UI, database structure, API design, configuration, migration, open questions. Add an **Edge cases** list (concurrency, limits, bad input, slow or offline network, partial failure, permissions, scale) and a **Files** list (each file to create or change, one line each).
3. The spec skill first shows a product outline and waits for the user to approve it. Ask the open questions in that same message, with a suggested default for each so the user can just say yes. Don't start coding while a decision that changes the design is still open.

## 2. Architecture pass

Run the **architect** skill on the spec and the code it touches (as a subagent if the change is large). It checks for N+1 queries, circular dependencies, god classes, missing abstractions, tight coupling, missing error handling, blocking calls, race conditions, observability, API and database design, indexes and DB typing, and ranks the options on functionality, scalability, fault tolerance, security and simplicity.

Fold its recommendation into the spec: repo structure, explicit names, patterns. If it suggests a refactor of existing code, ask the user before taking it on.

## 3. Implement

Follow the **Conventions** below, then:

- **Explicit names** for files, modules, functions and types, following the architect's structure.
- **Follow the house style** of the codebase over your own preferences.
- **Validate at the edges**: user input, API payloads, external data. Trust nothing you didn't produce.
- **Handle errors where you can act on them.** No silent catches. Add timeouts to remote calls.
- Work in vertical slices (data, then service, then UI) and keep the build green after each one. Run the existing tests and linters as you go.

### Conventions

Project rules beat these. When a project is small or a throwaway, apply only what helps. When it is a production project, follow them in new code and suggest them where the existing code drifts.

- **Short files.** No file over 300 lines of code. Split by responsibility before you reach the limit.
- **Meaningful folders.** The folder structure follows the domain and matches the project's existing layout. When a folder holds more than 30 files, nest it into subfolders.
- **No magic values.** Statuses, roles, limits, event names, routes and config keys live in constants or enums, never as bare strings or numbers.
- **Small, named functions.** Break large functions into smaller ones whose names explain what they do. Good code reads like an article, not a math formula.
- **No comments.** The code is the documentation. Comment only when the logic is truly hard to follow and a better name or a smaller function can't fix it.
- **Layers in the backend.** Keep routers, business logic (services, handlers) and data access (repositories, models) apart, in the shape the project already uses.
- **Types at the right scope.** Put each type where its users are: one file, a folder, a service, a few services, or the whole project. If the project needs shared types and has no place for them, suggest one.
- **AI docs stay current.** When a change adds a module, a command, an env var or a convention, update `AGENTS.md` (or the project's `CLAUDE.md` or `docs/` for agents) in the same change.

## 4. Independent review

When the implementation is done:

1. Spawn a subagent that runs the **code-reviewer** skill on the full diff, with the spec as the intent. Use a **different model** from the one that wrote the code when the harness allows it (Claude Code: pass a different `model`, or use the `code-reviewer` agent; OpenCode: the `code-reviewer` agent has its own model).
2. If it returns `REVIEW_RESULT: REJECT`, fix every Critical and High comment, then review again. At most 3 rounds. If it still rejects, stop and show the user what's left.
3. Medium and Low comments: fix the cheap ones, list the rest.

## 5. Hand off

Before you hand off, update `AGENTS.md` (or the project's `CLAUDE.md` or `docs/` for agents) with any new module, command, env var or convention. If a production project has no such file, create a short `AGENTS.md` and say so.

```markdown
# Done: <feature>

**What was built**: <2 or 3 sentences>
**Spec**: `docs/specs/<feature>.md`
**Files**: <list, one line each>
**AI docs**: <what changed in AGENTS.md or docs/, or "no change needed">
**Review**: PASS after N rounds. Scores: Functionality x, Scalability x, ...
**Not done / follow ups**: <anything left, with the reason>
**How to try it**: <commands or steps>
```
