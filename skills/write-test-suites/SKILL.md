---
name: write-test-suites
description: Write a QA test-suite document for a feature or project as test/{feature}-test-suites.md. Covers permissions and happy flows first, then edge cases, scale, multiple users, bad networks, non-technical users, input and API validation, and security. Each case has a feature-prefixed ID (e.g. CHK-01). Cases can be run by hand or by an agent. Use when asked for test cases, a test plan, QA coverage or a test suite.
---

# write-test-suites

Enough tests to trust the feature. Not more.

## Writing style

Write like a person explaining to a teammate. Short sentences, plain words. Never use em dashes or double dashes; use a comma, colon or a new sentence. No filler.

## 1. Understand the feature

Read the spec, PR, code and `AGENTS.md` / `CLAUDE.md`. Work out: who uses it, the roles, the inputs, the APIs it calls and exposes, the data it reads and writes.

**Don't trust assumptions.** Check the real DB schema, API contracts and validations in the code rather than guessing. Don't assume users are friendly or the data is clean.

If something that changes what to test is unclear (roles, limits, expected behavior on failure), ask before writing. Batch the questions.

## 2. Choose the prefix

A 2 to 4 letter uppercase code for the feature: `CHK` for checkout, `AUTH` for login, `ST` for settings. IDs are `{PREFIX}-01`, `{PREFIX}-02` and so on, numbered in file order.

## 3. Cover, in this order

1. **Permissions**: each role can do what it should and nothing else. Unauthenticated access. Accessing another user's data by ID.
2. **Happy flows**: the main paths work end to end.
3. **Edge cases**: empty, max length, boundaries, duplicates, unicode / RTL, time zones, double submit, back button, refresh mid-flow.
4. **Scale and concurrency**: many users at once, the same record edited by two users, large lists, pagination, rate limits.
5. **Network**: slow, offline, timeout, request retried, partial failure, response arriving out of order.
6. **Non-technical users**: unclear copy, wrong-format input, mis-clicks, error messages a person can act on.
7. **Input and API validation**: missing or extra fields, wrong types, oversized payloads, invalid enums, calling the API directly without going through the UI.
8. **Security**: injection (SQL / NoSQL / XSS / command), IDOR, auth bypass, CSRF, secrets in responses or logs, file upload abuse.

Merge cases that test the same thing. Skip categories that truly don't apply, and say so in one line.

## 4. Format

Write to `test/{feature}-test-suites.md` (create `test/` if missing; use the project's existing test docs folder if it has one).

```markdown
# {Feature} Test Suites

**Prefix**: `CHK` · **Scope**: <what is covered> · **Out of scope**: <what isn't>
**Roles**: guest, user, admin
**Preconditions**: <seed data, accounts, flags>

## Summary
| ID | Title | Category | Priority |
|---|---|---|---|
| CHK-01 | Guest cannot open checkout | Permissions | P0 |

---

### CHK-01 · Guest cannot open checkout
**Category**: Permissions · **Priority**: P0 · **Role**: guest
**Preconditions**: logged out, cart has 1 item
**Steps**
1. Open `/checkout`.
**Expected**
- Redirected to `/login?next=/checkout`.
- No order data in the response.
**Result**: ☐ Pass ☐ Fail · Notes:
```

Priority: **P0** blocks release, **P1** must pass before GA, **P2** nice to have.

Every case must have concrete steps and observable expected results, so a person or an agent can run it without guessing.

## 5. Running them

Offer to run the suite. With browser, API or shell tools, an agent can execute each case, fill in **Result**, and report failures with evidence. Otherwise it serves as a manual QA checklist.
