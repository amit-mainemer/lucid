---
name: tech-spec-writer
description: Write a technical spec for a feature or system that people can read in minutes. Starts with a product outline (the product, its users, the data, and the implementation in plain words) that the user approves, then writes the full spec: Diagrams (high level flow and a system diagram), UI, Database structure, API design as an OpenAPI YAML, Configuration, Migration and Open questions. Use when asked for a tech spec, design doc, RFC or feature spec, or before building a large feature.
---

# tech-spec-writer

A spec a teammate can read over coffee and then build from.

## Writing style

- Write like a person explaining the feature to a colleague. Short sentences, plain words, active voice.
- Never use em dashes or double dashes. Use a comma, a colon, parentheses or a new sentence.
- No filler ("robust", "seamless", "leverage"). Say what it does.
- Prefer tables and short lists over long paragraphs.
- Skip a section when it doesn't apply, and say so in one line.

## Before writing

Read the codebase (`AGENTS.md`, `CLAUDE.md`, structure, existing APIs and schema) so the spec matches what already exists: naming, stack, conventions.

## Step 1: Product outline (approval gate)

Do not write the detailed spec yet. First write a short outline, show it to the user and **wait for their approval**. Change it until they agree. Only then go to step 2.

The outline speaks from the product's point of view. Someone from product should understand all of it.

### Overview
- **The problem**: what is missing or broken for users today.
- **Who it's for**: the users, and what they are trying to do.
- **What we're building**: the feature in 2 or 3 sentences, as the user will experience it.
- **User flows**: the main paths through the feature, one line each.
- **Goals**, **Non goals** and **Success**: short lists. Success is measurable (for example "+5% add to cart from product pages").

### The data
Every piece of data the feature shows or depends on, in product terms:

| Data | What it means | Where it comes from |
|---|---|---|
| Similar products | Up to 8 products shown under the current one | New recommendation service |
| Brand | The product's brand, used to find related items | Product catalog |
| Sales | How well a product sells, used in ranking | Orders |
| Clicks and add to cart | What users do with a recommendation | New tracking events |

### Implementation
The approach in general terms and plain language: which new parts exist, what each one does, and how we'll know it works. A short paragraph, or bullets if that's clearer. No tables, schemas, endpoints or config yet.

> To show similar products while a user browses, we add a recommendation service. For the product being viewed, it scores other products by how close they are (same brand, same category, similar price) and how well they sell, adjusts the score with what this user has viewed and bought, and returns the top results. We track how users act on each recommendation (views, clicks, add to cart, purchases), so we can see how relevant the results are and improve the ranking over time.

### Spec outline
The sections the full spec will have, with one line each on what goes in it, and the ones you plan to skip.

### Open questions
The decisions that change the design. Batch them, numbered, each with a suggested default so the user can just say yes.

End with one line asking the user to approve the outline or say what to change.

## Step 2: Full spec

After approval, write the full spec. It starts with the approved outline (Overview, The data, Implementation), then the detailed sections below.

## Sections

### 1. Overview, data and implementation
The approved outline from step 1, updated with the user's answers.

### 2. Diagrams
Use Mermaid so it renders on GitHub. Keep diagrams small: only large components, each with a short label.

**High level flow**, left to right, the path a request takes:

```mermaid
flowchart LR
  FE[Web app] --> GW[API gateway] --> API[Orders API] --> SVC[Pricing service] --> DB[(Postgres)]
  SVC --> Q[[Queue]]
```

**System diagram**: the feature inside the wider system, grouped by domain, with new parts marked "(new)". One line under it per component saying what it owns.

### 3. UI (if the feature has one)
Pages and components, what each one shows and does, its states (empty, loading, error, success) and who can see it. A table works well:

| Page / component | Purpose | Notes |
|---|---|---|

### 4. Database structure
For each table or collection, a short header line, then its columns:

**`orders`** (table, Postgres): one row per placed order.

| Column | Type | Notes |
|---|---|---|
| id | uuid, PK | |
| user_id | uuid, FK users.id | indexed |
| status | enum `order_status` | `pending`, `paid`, `shipped` |
| total_cents | integer | money in cents, never float |
| created_at | timestamptz | |

Then list indexes and constraints, and say why each exists.

### 5. API design
Short intro on what the API is for. Then one OpenAPI 3 YAML block with every endpoint: method, path, a one line `summary` saying what it's for, request body, responses with status codes and payloads, and auth.

```yaml
openapi: 3.0.3
info: { title: Orders API, version: 1.0.0 }
paths:
  /orders:
    post:
      summary: Place an order from the current cart
      security: [{ bearerAuth: [] }]
      requestBody:
        required: true
        content:
          application/json:
            schema: { $ref: '#/components/schemas/CreateOrder' }
      responses:
        '201': { description: Order created, content: { application/json: { schema: { $ref: '#/components/schemas/Order' } } } }
        '400': { description: Invalid payload }
        '401': { description: Not signed in }
        '409': { description: Cart changed, refresh and retry }
components:
  securitySchemes:
    bearerAuth: { type: http, scheme: bearer }
  schemas:
    CreateOrder: { type: object, required: [cartId], properties: { cartId: { type: string, format: uuid } } }
    Order: { type: object, properties: { id: { type: string, format: uuid }, status: { type: string, enum: [pending, paid, shipped] } } }
```

### 6. Configuration (if needed)
Env vars, feature flags, secrets and infra settings the feature needs.

| Name | Where | Default | Purpose |
|---|---|---|---|

### 7. Migration (if needed)
Schema changes, backfills and data moves, in order. Say if each step can run with no downtime, and how to roll back.

### 8. Open questions
Numbered. Each one names the decision, the options, and your suggested default.

## Output

Step 1: show the outline in your reply and stop for approval.

Step 2: write to `docs/specs/<feature>.md`, or the project's existing docs folder. Title it `# Tech Spec: <Feature>` with a line underneath for the author, date and status (Draft, In review, Approved).
