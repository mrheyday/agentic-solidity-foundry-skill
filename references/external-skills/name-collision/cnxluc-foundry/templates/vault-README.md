# {{VAULT_NAME}}

An agent-maintained personal knowledge vault, scaffolded by the [`foundry`](https://github.com/CnxLuc/foundry) skill.

## What this is

A self-contained wiki where Claude does the maintenance work and you do the thinking. Drop sources in `inbox/`, ask questions with `/foundry-ask`, and a compounding library of concept notes builds itself in `wiki/` over time.

## How to use it

| You want to… | Run |
|---|---|
| Drop something for later | Put the file or URL in `inbox/` |
| Process the inbox | `/foundry-triage` |
| Ask a question worth keeping | `/foundry-ask "<your question>"` |
| Weave recent material into concepts | `/foundry-densify` |
| Check vault health | `/foundry-lint` |

## The contract

The load-bearing file is `CLAUDE.md` at the root. It defines:

- the directory structure (`inbox/` / `sources/` / `wiki/`)
- the note types (`concept`, `query`, `person`, `source`, plus the three singletons)
- the frontmatter schema
- the area taxonomy (starts empty — you grow it)
- the agent's auto-behaviors

Read it. It's the source of truth.

## The discipline

- Sources are **immutable**. Once triaged, they don't get rewritten.
- Concepts are **evergreen**. They get edited, densified, cross-linked over time.
- `wiki/index.md` and `wiki/health.md` are **agent-owned**. Don't edit them by hand — `/foundry-lint` overwrites both.
- Everything else is fair game.

## Privacy

Nothing in this vault leaves your machine unless you sync it somewhere. If you do sync (Git, Obsidian Sync, iCloud), check what's in `inbox/` and `wiki/` first.
