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
3. Ask the open questions in one batch, with a suggested default for each so the user can just say yes. Don't start coding while a decision that changes the design is still open.

## 2. Architecture pass

Run the **architect** skill on the spec and the code it touches (as a subagent if the change is large). It checks for N+1 queries, circular dependencies, god classes, missing abstractions, tight coupling, missing error handling, blocking calls, race conditions, observability, API and database design, indexes and DB typing, and ranks the options on functionality, scalability, fault tolerance, security and simplicity.

Fold its recommendation into the spec: repo structure, explicit names, patterns. If it suggests a refactor of existing code, ask the user before taking it on.

## 3. Implement

- **Files under 300 lines.** Split by responsibility before you reach the limit.
- **Small, named functions.** One job each. The name says what it does, so it needs no comment.
- **Few comments.** Comment only the *why* the code can't say: a workaround, a business rule, a constraint. Never restate the code.
- **Constants and types, not magic values.** Statuses, roles, limits, event names, routes and config keys go in constants or enums, at the narrowest level that owns them: module, then service, then project. Reuse what exists before adding new ones.
- **Explicit names** for files, modules, functions and types, following the architect's structure.
- **Follow the house style** of the codebase over your own preferences.
- **Validate at the edges**: user input, API payloads, external data. Trust nothing you didn't produce.
- **Handle errors where you can act on them.** No silent catches. Add timeouts to remote calls.
- Work in vertical slices (data, then service, then UI) and keep the build green after each one. Run the existing tests and linters as you go.

## 4. Independent review

When the implementation is done:

1. Spawn a subagent that runs the **code-reviewer** skill on the full diff, with the spec as the intent. Use a **different model** from the one that wrote the code when the harness allows it (Claude Code: pass a different `model`, or use the `code-reviewer` agent; OpenCode: the `code-reviewer` agent has its own model).
2. If it returns `REVIEW_RESULT: REJECT`, fix every Critical and High comment, then review again. At most 3 rounds. If it still rejects, stop and show the user what's left.
3. Medium and Low comments: fix the cheap ones, list the rest.

## 5. Hand off

```markdown
# Done: <feature>

**What was built**: <2 or 3 sentences>
**Spec**: `docs/specs/<feature>.md`
**Files**: <list, one line each>
**Review**: PASS after N rounds. Scores: Functionality x, Scalability x, ...
**Not done / follow ups**: <anything left, with the reason>
**How to try it**: <commands or steps>
```
