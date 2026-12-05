---
name: tech-spec-writer
description: Write a technical spec for a feature or system that people can read in minutes. Picks a full-stack or backend template, writes a short outline from the product's point of view that the user approves, then writes the full spec. Full-stack covers the data, diagrams, UI, database, API, configuration and migration. Backend covers diagrams, layers, data, API, events, entities and statuses, scale, fault tolerance, configuration and migration. Use when asked for a tech spec, design doc, RFC or feature spec, or before building a large feature.
---

# tech-spec-writer

A spec a teammate can read over coffee and then build from.

## Writing style

- Write like a person explaining the feature to a colleague. Short sentences, plain words, active voice.
- Never use em dashes or double dashes. Use a comma, a colon, parentheses or a new sentence.
- No filler ("robust", "seamless", "leverage"). Say what it does.
- Prefer tables and short lists over long paragraphs.
- **Only relevant sections.** If a section doesn't apply to this feature, leave it out completely. Don't add it just to say "not relevant". A short spec with five useful sections beats a long one with ten.

## 1. Learn the context

Read the codebase (`AGENTS.md`, `CLAUDE.md`, the service's `CONTEXT.md`, structure, existing APIs and schema) so the spec matches what already exists: naming, stack, layers, conventions. Use the project's real names in the spec, never invented ones.

## 2. Pick the template

| The feature | Template |
|---|---|
| Has a user interface (web, mobile, admin) and the backend behind it | [`references/full-stack-tech-spec.md`](references/full-stack-tech-spec.md) |
| Is a service, API, job, pipeline or integration with no UI of its own | [`references/backend-tech-spec.md`](references/backend-tech-spec.md) |

Read the template before you write. It holds the structure; this file holds the rules. If it's unclear which one fits, ask the user in the outline's open questions and start with your best guess.

## 3. Outline first, then wait

Every template starts with an outline. Write only the outline, show it to the user, and **wait for their approval**. Change it until they agree. Don't write the detailed sections before that.

The outline speaks from the product's point of view: the problem, who it's for, what we're building, how we'll measure success, and the implementation in plain language. Someone from product should understand all of it. Put the questions that change the design in the outline, batched, each with a suggested default so the user can just say yes.

## 4. Write the full spec

After approval, follow the rest of the template, keeping only the sections that apply.

- **Diagrams**: Mermaid, so they render on GitHub. Only large components, each with a short label.
- **Data**: money in integer minor units, never float. Statuses as enums. Every index and constraint says why it exists.
- **API**: one OpenAPI 3 YAML block (or `.proto` for gRPC) with every endpoint, its status codes and auth.
- **Types**: statuses, event names and roles are constants or enums, at the narrowest scope that owns them.
- **Numbers**: when the template asks for estimates, show how you got them.
- **Real names**: tables, services, routes and env vars use the project's naming.

## Output

Step 3: show the outline in your reply and stop for approval.

Step 4: write to `docs/specs/<feature>.md`, or the project's existing docs folder. Title it `# Tech Spec: <Feature>` with a line underneath for the author, date and status (Draft, In review, Approved).
