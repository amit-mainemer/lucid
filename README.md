# lucid

**Understand your agent. Readable AI workflows.**

A skill hub for coding agents that hands back **clear, readable artifacts**: a root cause report, a ranked architecture plan, a tech spec, a scored review, a test suite a person can run.

AI native in how it works, human first in what it produces. Every skill ends in a fixed format you can skim in 30 seconds, written in plain words.

```
  ┃  lucid                                                      ┃
  ┃  understand your agent. readable ai workflows.              ┃
```

Works with **Claude Code**, **OpenCode**, **Codex**, **Cursor**, **Gemini CLI**, **GitHub Copilot**, **Amp** and any harness that reads `SKILL.md` files.

Website: **[amit-mainemer.github.io/lucid](https://amit-mainemer.github.io/lucid)**

---

## Contents

- [Skills](#skills)
- [Agents](#agents)
- [Install](#install)
- [Usage](#usage)
- [How the skills work together](#how-the-skills-work-together)
- [Layout](#layout)
- [Writing a new skill](#writing-a-new-skill)

---

## Skills

| Skill | What you get | Mode |
|---|---|---|
| [`debugger`](skills/debugger/SKILL.md) | Root Cause, Conclusion, Evidence, Suggested Solution | read only |
| [`architect`](skills/architect/SKILL.md) | Findings, options with trade offs, ranking on 5 areas, a plan and repo structure | read only |
| [`tech-spec-writer`](skills/tech-spec-writer/SKILL.md) | Full-stack or backend template. A product outline you approve first, then only the sections that apply: diagrams, UI, DB, OpenAPI, events and statuses, scale, fault tolerance, config, migration | writes docs |
| [`code-reviewer`](skills/code-reviewer/SKILL.md) | Critical / High / Medium / Low comments (TL;DR, reasoning, fix), 1 to 10 scores on 6 areas, and short inline comments when it reviews a PR | read only |
| [`deep-coder`](skills/deep-coder/SKILL.md) | Spec, architecture pass, code that follows the house conventions, feature tests that act like real users, review by another model, AGENTS.md kept current | writes code |
| [`index-large-repo`](skills/index-large-repo/SKILL.md) | A short root `AGENTS.md` map, a `CONTEXT.md` per service, and `docs/CODE_CONVENTIONS.md` | writes docs |
| [`write-test-suites`](skills/write-test-suites/SKILL.md) | `test/{feature}-test-suites.md` with IDs like `CHK-01`, permissions and happy flows first | writes docs |

## Agents

Ready made subagents that wrap the read only skills.

| Agent | Claude Code | OpenCode |
|---|---|---|
| `debugger` | [agents/debugger.md](agents/debugger.md) | [.opencode/agents/debugger.md](.opencode/agents/debugger.md) (primary or subagent) |
| `architect` | [agents/architect.md](agents/architect.md) | [.opencode/agents/architect.md](.opencode/agents/architect.md) (primary or subagent) |
| `code-reviewer` | [agents/code-reviewer.md](agents/code-reviewer.md) | [.opencode/agents/code-reviewer.md](.opencode/agents/code-reviewer.md) (subagent) |

## Install

### One line, any harness

```bash
curl -fsSL https://amit-mainemer.github.io/lucid/install.sh | bash
```

This clones lucid to `~/.lucid` and links the skills into every harness it finds, plus the shared `~/.agents/skills` folder. Run it again to update.

- `bash install.sh claude` (or `opencode`, `agents`, `cursor`, `gemini`, `copilot`) installs for one harness.
- `bash install.sh all --project ./my-app` installs into one project instead of your home folder.

### Claude Code plugin

```bash
/plugin marketplace add amit-mainemer/lucid
```

```bash
/plugin install lucid@lucid
```

### Skills CLI

```bash
npx skills add amit-mainemer/lucid
```

> **Pick the reviewer's model.** `deep-coder` asks a reviewer on a *different* model to check its work. In OpenCode, set `model:` in [`.opencode/agents/code-reviewer.md`](.opencode/agents/code-reviewer.md). In Claude Code, [`agents/code-reviewer.md`](agents/code-reviewer.md) uses `sonnet`; change it if that's your main model.

## Usage

Skills load on their own when the request matches. You can also call them directly:

| | Claude Code | OpenCode |
|---|---|---|
| Debug | `/debugger checkout returns 500 since Friday` | `/debug checkout returns 500 since Friday` |
| Architecture | `/architect split the orders module` | `/architect split the orders module` |
| Spec | `/tech-spec-writer support chat` | `/spec support chat` |
| Review | `/code-reviewer` | `/review` |
| Build | `/deep-coder add a support chat` | `/build add a support chat` |
| Tests | `/write-test-suites checkout` | `/test-suites checkout` |
| Index | `/index-large-repo` | `/index` |

In other harnesses, ask in plain words ("use the debugger skill on this error").

## How the skills work together

```
deep-coder
  1. tech-spec-writer   spec the feature, agree it with you
  2. architect          check the design, rank the options
  3. implement          small files, explicit names, constants
  4. verify             feature tests that act like real users, then run them
  5. code-reviewer      on another model, fix Critical and High, max 3 rounds

write-test-suites  ->  test/{feature}-test-suites.md  ->  run by hand or by an agent
debugger           ->  root cause report               ->  fix with deep-coder
```

## Layout

```
skills/<name>/SKILL.md        the skills (single source of truth)
agents/                       Claude Code subagents
.claude-plugin/               Claude Code plugin and marketplace manifests
.opencode/skills/             symlinks to skills/
.opencode/agents/             OpenCode agents
.opencode/commands/           OpenCode slash commands
install.sh                    links everything into each harness
index.html                    the website (GitHub Pages)
```

## Writing a new skill

Keep the house style:

1. `skills/<name>/SKILL.md` with a `name` that matches the folder and a `description` that says **what** and **when**.
2. A **Writing style** section. Plain words, short sentences, no em dashes or double dashes.
3. Process in numbered steps.
4. A fixed **output template**. The artifact is the product.
5. Link it in `.opencode/skills/`, add a command in `.opencode/commands/`, and add it to `SKILLS` in `index.html`.

## License

MIT © Amit Mainemer
