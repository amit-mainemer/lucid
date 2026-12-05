---
name: index-large-repo
description: Index a large or multi-service repo for coding agents. Writes a short root AGENTS.md that maps the whole repo, a CONTEXT.md inside every service or domain (responsibility, owners, dependencies, how to run and test, stack, APIs, structure), and docs/CODE_CONVENTIONS.md. Use when asked to index the repo, map the codebase, document a monorepo for agents, or set up AGENTS.md in a large project.
---

# index-large-repo

A small map at the root, the details next to the code. An agent reads `AGENTS.md` to find where to go, then reads that service's `CONTEXT.md` to work there. It never loads context the task doesn't need.

## Writing style

Write like a person explaining the repo to a new teammate. Short sentences, plain words. Never use em dashes or double dashes; use a comma, colon or a new sentence. No filler, no marketing.

## Principles

- **Map, not manual.** `AGENTS.md` stays under about 80 lines. Details live in each `CONTEXT.md`.
- **Facts from the code.** Every line comes from code, config, CI or ownership files. If you can't find it, write `unknown` and add it to the open questions. Never guess an owner or a dependency.
- **Update, don't overwrite.** If a file already exists, merge into it and keep what people wrote.
- **Docs only.** Never change code, config or CI.

## Process

1. **Survey the repo.** Read `README.md`, any existing `AGENTS.md` or `CLAUDE.md`, `CODEOWNERS`, workspace files (`package.json` workspaces, `pnpm-workspace.yaml`, `turbo.json`, `nx.json`, `go.work`, `Cargo.toml`, `settings.gradle`, `pom.xml`), `docker-compose*`, Helm or k8s manifests, CI config and the `Makefile`.
2. **Find the units.** A unit is a service, an app, a shared library or a clear domain: something with its own package, deploy or boundary. List each with its path. If there are more than about 15, group them by area in the map.
3. **Gather each unit's context:**
   - **Responsibility**: what it owns in the system, in plain words.
   - **Owners**: from `CODEOWNERS`, package metadata or docs.
   - **Talks to**: HTTP clients, queue topics, gRPC, shared databases, imports of other packages in the repo.
   - **Run and test**: scripts, `Makefile` targets, docker commands. Try the commands that are safe to run (tests, lint), and say which you ran.
   - **Tech stack**: language, framework, database, queue, key libraries.
   - **APIs**: route files, OpenAPI specs, `.proto` files, event schemas.
   - **Structure**: the folder tree, 2 levels deep, with a few words per folder.

   For a large repo, spawn read-only subagents in parallel, one per unit or small group of units. Give each the unit's path and the `CONTEXT.md` template, and verify what they return.
4. **Write `CONTEXT.md`** in the root folder of every unit, using the template below. About 100 lines at most.
5. **Write `docs/CODE_CONVENTIONS.md`.** Start from the project's linter, formatter and type checker configs and the patterns the code already follows. Fill the gaps with the default conventions below. Mark which rules tooling enforces and which rely on review.
6. **Write the root `AGENTS.md`** using the template below.
7. **Point other agent files at it.** If `CLAUDE.md`, `GEMINI.md` or similar files exist, make them a short pointer to `AGENTS.md` (for example a single `@AGENTS.md` line in `CLAUDE.md`) instead of a second copy. Don't create files for harnesses the repo doesn't use.

## Templates

### AGENTS.md

````markdown
# <Project name>

<2 or 3 lines: what the product is, who uses it, and which larger system it belongs to.>

## Map
| Service or domain | Path | What it does | Owner |
|---|---|---|---|
| checkout | `services/checkout` | Carts, orders and payment flow | Payments team |
| shared-types | `packages/types` | Types shared by all services | Platform team |

## How to work here
- Before you change a service, read its `CONTEXT.md`.
- Code conventions: `docs/CODE_CONVENTIONS.md`.
- Install: `<command>` · Run all: `<command>` · Test all: `<command>`

## Shared
- <shared infra, config location, environments, one line each>
````

### CONTEXT.md

````markdown
# <service name>

<1 or 2 lines: what this service is for.>

## Responsible for
- <what it owns, one line each>

## Owner
<team, and their channel if known>

## Talks to
| Service | How | Why |
|---|---|---|
| billing | HTTP `POST /v1/invoices` | Creates an invoice after checkout |
| orders.events | Kafka topic, publishes | Tells others an order was paid |

## Run and test
```bash
<run command>
<test command>
```

## Tech stack
<language, framework, database, queue, key libraries>

## APIs
- <route file, OpenAPI spec or .proto path, one line each>

## Structure
```
src/
  routes/     HTTP routes
  services/   business logic
  repos/      database access
```
````

### docs/CODE_CONVENTIONS.md

Group the rules under: Files and folders, Naming, Constants and types, Functions, Comments, Backend layers, Errors and logging, Tests, AI docs. Project rules come first. Where the project has no rule, use these defaults:

- No file over 300 lines of code.
- Folders follow the domain. Nest a folder once it holds more than 30 files.
- No magic values: statuses, roles, limits and keys live in constants or enums.
- Small functions with names that explain them. Code reads like an article, not a math formula.
- No comments, unless the logic is truly hard to follow and a better name can't fix it.
- Backend layers stay apart: routers, then services and handlers, then repositories and models.
- Each type lives at the scope of its users: file, folder, service, a group of services, or the whole project.
- When a change adds a module, command, env var or convention, update `AGENTS.md` or the right `CONTEXT.md` in the same change.

## Output

When you are done, reply with only this:

````markdown
# Indexed: <repo>

- **AGENTS.md**: created | updated, <n> units mapped
- **CONTEXT.md**: <n> files: `services/checkout`, `services/billing`, ...
- **docs/CODE_CONVENTIONS.md**: created | updated
- **Commands checked**: <which run and test commands you ran, and the result>

## Open questions
- <unknown owner, unclear boundary or dependency, with a suggested answer>
````
