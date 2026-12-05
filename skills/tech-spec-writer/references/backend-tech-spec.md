# Backend tech spec

For services, APIs, jobs, pipelines and integrations with no user interface of their own. Follow the guidelines in `SKILL.md`. Leave out any section that doesn't apply to this feature.

## Part 1: Outline (approval gate)

Write only this part first. Show it to the user and wait for approval.

### Overview
- **The problem**: what is missing or broken today, and for whom (users, other teams, other services).
- **What we're building**: the service or change in 2 or 3 sentences.
- **Who calls it**: the clients and services that will use it.
- **Goals**, **Non goals** and **Success**: short lists. Success is measurable (latency, error rate, throughput, a business number).

### Implementation
The approach in plain language: the new parts, what each one does, how they talk to each other, and how we'll know it works. A short paragraph, or bullets if that's clearer. No schemas, endpoints or config yet.

### Spec outline
The sections of part 2 you will write, one line each on what goes in it. Only the ones that apply.

### Open questions
Numbered. Each names the decision, the options and your suggested default.

## Part 2: Full spec

Starts with the approved part 1, updated with the user's answers. Then:

### Diagram
Mermaid. The service inside the wider system: callers, the service, its storage, queues and the services it calls. New parts marked "(new)". One line under it per component saying what it owns.

```mermaid
flowchart LR
  C[<caller>] --> API[<service> API (new)] --> SVC[<service> logic (new)]
  SVC --> DB[(<database>)]
  SVC --> Q[[<queue or topic>]] --> W[<consumer>]
  SVC --> EXT[<external service>]
```

### Layers
How the code is split, matching the project's existing layout:

| Layer | Folder | Owns |
|---|---|---|
| Routes or handlers | `<path>` | HTTP or message entry points, validation |
| Services | `<path>` | Business logic |
| Data | `<path>` | Repositories, models, queries |
| Clients | `<path>` | Calls to other services and vendors |

### Data
The storage the service uses (database, cache, queue, object store) and why each one.

For each table or collection, one header line, then its columns:

**`<table>`** (<table or collection>, <database>): <one row per what>.

| Column | Type | Notes |
|---|---|---|
| id | <type>, PK | |
| status | enum `<status_enum>` | see Statuses |
| created_at | timestamp with time zone | |

Then the indexes and constraints, each with why it exists. For a cache: the key, the value, the TTL and what invalidates it.

### API
One OpenAPI 3 YAML block for HTTP endpoints, or a `.proto` block for gRPC: method, path, a one line `summary`, request, responses with status codes, and auth. For message consumers, list the topics here and describe them under Events.

### Important types

**Entities**: the core objects the service owns.

| Entity | What it is | Key fields | Owned by |
|---|---|---|---|
| <Entity> | <one line> | <fields> | <this service or another> |

**Events**: what the service publishes and consumes.

| Event | Producer | Consumers | Payload | When |
|---|---|---|---|---|
| `<domain>.<entity>.<happened>` | <service> | <services> | `{ id, ... }` | <trigger> |

**Statuses**: every logical status, as a constant or enum, with the allowed transitions.

```mermaid
stateDiagram-v2
  [*] --> <created>
  <created> --> <processing>
  <processing> --> <done>
  <processing> --> <failed>
  <failed> --> <processing>: retry
```

### Scale
A short calculation from expected usage to what the system needs. Show the numbers.

| | Estimate | How we got it |
|---|---|---|
| Requests per second (average / peak) | <n> / <n> | <users × actions per day ÷ 86,400, × peak factor> |
| Data growth | <n> GB per month | <rows per day × row size> |
| Messages per second | <n> | <events per action × actions per second> |
| Instances needed | <n> | <peak RPS ÷ RPS one instance handles, plus headroom> |

Then the first bottleneck you expect and what you'll do when you reach it.

### Fault tolerance
What happens when each dependency breaks.

| If this breaks | What callers or users see | What the service does | How we notice |
|---|---|---|---|
| <database> | <effect> | <retry, fallback, fail fast, queue for later> | <alert or metric> |
| <external service> | <effect> | <timeout, circuit breaker, cached answer> | <alert or metric> |
| <consumer> | <effect> | <dead letter queue, replay> | <alert or metric> |

Also cover: idempotency (what happens on a retry or a duplicate message), timeouts on every remote call, and how to recover data after an outage.

### Configuration
| Name | Where | Default | Purpose |
|---|---|---|---|
| <ENV_VAR or flag> | <env, flag service, secret store> | <value> | <why it exists> |

### Migration
Schema changes, backfills and data moves, in order. For each step: can it run with no downtime, and how to roll back.

### Open questions
Anything still open after the outline was approved, each with a suggested default.
