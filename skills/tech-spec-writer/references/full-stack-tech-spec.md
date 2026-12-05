# Full-stack tech spec

For features with a user interface and a backend behind it. Follow the guidelines in `SKILL.md`. Leave out any section that doesn't apply to this feature.

## Part 1: Product outline (approval gate)

Write only this part first. Show it to the user and wait for approval.

### Overview
- **The problem**: what is missing or broken for users today.
- **Who it's for**: the users, and what they are trying to do.
- **What we're building**: the feature in 2 or 3 sentences, as the user will experience it.
- **User flows**: the main paths through the feature, one line each.
- **Goals**, **Non goals** and **Success**: short lists. Success is measurable.

### The data
Every piece of data the feature shows or depends on, in product terms.

| Data | What it means | Where it comes from |
|---|---|---|
| <data> | <what it means to the user> | <existing system, new service, user input> |

### Implementation
The approach in plain language: which new parts exist, what each one does, and how we'll know it works. A short paragraph, or bullets if that's clearer. No schemas, endpoints or config yet.

> To <goal>, we add <new part>. It <what it does, in one or two sentences>. We track <signals>, so we can see <how well it works> and improve it over time.

### Spec outline
The sections of part 2 you will write, one line each on what goes in it. Only the ones that apply.

### Open questions
Numbered. Each names the decision, the options and your suggested default.

## Part 2: Full spec

Starts with the approved part 1, updated with the user's answers. Then:

### Diagrams
Mermaid, so it renders on GitHub. Only large components, each with a short label.

**High level flow**, left to right, the path a request takes:

```mermaid
flowchart LR
  UI[<client>] --> GW[<gateway>] --> API[<api>] --> SVC[<service>] --> DB[(<database>)]
```

**System diagram**: the feature inside the wider system, grouped by domain, new parts marked "(new)". One line under it per component saying what it owns.

### UI
| Page or component | Purpose | States | Who sees it |
|---|---|---|---|
| <name> | <what it shows and does> | empty, loading, error, success | <roles> |

### Database
For each table or collection, one header line, then its columns.

**`<table>`** (<table or collection>, <database>): <one row per what>.

| Column | Type | Notes |
|---|---|---|
| id | <type>, PK | |
| <foreign_id> | <type>, FK `<table>.id` | indexed |
| status | enum `<status_enum>` | `<value>`, `<value>` |
| created_at | timestamp with time zone | |

Then the indexes and constraints, each with why it exists.

### API
One line on what the API is for, then one OpenAPI 3 YAML block with every endpoint: method, path, a one line `summary`, request body, responses with status codes and payloads, and auth.

```yaml
openapi: 3.0.3
info: { title: <API name>, version: 1.0.0 }
paths:
  /<resources>:
    post:
      summary: <what this call is for>
      security: [{ bearerAuth: [] }]
      requestBody:
        required: true
        content:
          application/json:
            schema: { $ref: '#/components/schemas/<CreateRequest>' }
      responses:
        '201': { description: Created }
        '400': { description: Invalid payload }
        '401': { description: Not signed in }
```

### Configuration
| Name | Where | Default | Purpose |
|---|---|---|---|
| <ENV_VAR or flag> | <env, flag service, secret store> | <value> | <why it exists> |

### Migration
Schema changes, backfills and data moves, in order. For each step: can it run with no downtime, and how to roll back.

### Open questions
Anything still open after the outline was approved, each with a suggested default.
