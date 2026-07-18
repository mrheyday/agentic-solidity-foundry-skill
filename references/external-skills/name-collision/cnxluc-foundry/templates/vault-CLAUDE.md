# {{VAULT_NAME}} — Schema

This is {{USER_NAME}}'s agent-maintained knowledge vault, scaffolded by the [`foundry`](https://github.com/CnxLuc/foundry) skill. **This file is the single source of truth for how Claude operates inside this vault.**

Inspired by Karpathy's LLM-wiki pattern and James Bedford's Foundry. The agent writes, reorganizes, and lints. The human reads, queries, and occasionally corrects.

---

## Mission

This vault is a thinking companion. It ingests two streams:

- **Readings** — articles, papers, transcripts, podcasts, tweets worth keeping
- **Queries** — questions you ask while working, with their answers

It builds **evergreen concept pages** that grow denser as material accumulates. Concepts cross-reference each other. The vault compounds over time.

The vault is **agent-maintained**. Claude writes, reorganizes, and lints. You read, query, and occasionally correct.

---

## Directory structure

Three folders, flat inside each. Tags discriminate note kind.

| Directory  | Purpose                                                                 | Who writes                          |
|------------|-------------------------------------------------------------------------|-------------------------------------|
| `inbox/`   | Staging for unprocessed drops (PDFs, URLs, screenshots, pasted text)    | You drop, agent clears              |
| `sources/` | Immutable atomic source notes — one per article/paper/transcript/tweet  | Agent on ingest; minor edits only after creation |
| `wiki/`    | Agent-maintained pages: concepts, queries, people, index, log, health   | Agent maintains                     |

Inside `wiki/`, three always-present files:

- `wiki/index.md` — master index of concept notes, grouped by `area`
- `wiki/log.md` — append-only activity log (what the agent did and when)
- `wiki/health.md` — auto-generated lint dashboard (overwritten by each `/foundry-lint` run — **do not edit manually**, edits get clobbered)

Everything else in `wiki/` is a concept, query, or person note — discriminated by `type` frontmatter.

---

## Tag taxonomy

Three axes.

### `type` — what kind of note (closed list, 7 values)

| Value     | Location        | Purpose                                              |
|-----------|-----------------|------------------------------------------------------|
| `concept` | `wiki/`         | Evergreen concept article. The wiki's core unit. Filename is the descriptive title (e.g., `Two-layer knowledge systems.md`). |
| `query`   | `wiki/`         | Logged Q&A. Date-prefixed filename.                  |
| `person`  | `wiki/`         | First-class person page. Named after the person.     |
| `source`  | `sources/`      | Atomic source note — one per external reading.       |
| `index`   | `wiki/`         | Index/list page. Only `wiki/index.md` for now.       |
| `log`     | `wiki/`         | Activity log. Only `wiki/log.md` for now.            |
| `health`  | `wiki/`         | Lint dashboard. Only `wiki/health.md` for now.       |

### `area` — broad knowledge domain (closed list, extensible)

**Empty by default.** Add your own as you go. Convention: lowercase, slash-nested (e.g. `work/research`, `life/health`, `craft/writing`). Update this list every time you introduce a new area — never silently invent.

Current areas:

- (none yet — add as you write your first notes)

### `keyword` — free-form, accumulates organically

No predefined list. Lowercase, hyphen-separated (e.g., `knowledge-management`, `prediction-markets`). The lint dashboard counts usage and flags singletons (keywords used only once — likely typos or over-specific).

---

## Frontmatter schema

All notes use YAML frontmatter. Required fields marked with *.

### Concept note (`type: concept`)

```yaml
---
type: concept*
area: <area>*                         # single value from closed list
keyword:                              # list of free-form keywords
  - <kebab-keyword>
date_created: <YYYY-MM-DD>*
sources:                              # what this concept draws on
  - "[[sources/<Source Title>]]"
related:                              # other concept notes
  - "[[<Other Concept>]]"
---
```

### Query note (`type: query`)

```yaml
---
type: query*
area: <area>*
keyword:
  - <kebab-keyword>
date_created: <YYYY-MM-DD>*
question: "<verbatim question>"*
answered_from:                        # which concepts / sources / people were cited
  - "[[<Concept or Source>]]"
---
```

Filename convention: `YYYY-MM-DD-<kebab-slug>.md`.

### Person note (`type: person`)

```yaml
---
type: person*
area: <primary area>                  # people can span; pick one
keyword:
  - <kebab-keyword>
date_created: <YYYY-MM-DD>*
aliases:                              # other ways the person is referred to
  - <Other Name>
  - "<@handle>"
sources_by:                           # sources authored by this person
  - "[[sources/<Source>]]"
concepts_informed:                    # concepts this person's work informs
  - "[[<Concept>]]"
---
```

Filename: the person's name (`<Person Name>.md`).

### Source note (`type: source`, lives in `sources/`)

```yaml
---
type: source*
area: <area>*
keyword:
  - <kebab-keyword>
date_created: <YYYY-MM-DD>*
title: "<title>"*
author: "<author>"*
url: "<canonical URL>"*               # placeholder "—" if no URL, flagged by lint
published_date: <YYYY-MM-DD>          # nullable
ingested_from: <web-clipper|readwise|manual|inbox-drop>
concepts_informed:                     # concepts that cite this source
  - "[[<Concept>]]"
---
```

Filename: short descriptive title with optional author suffix (e.g., `<Title> (<Author Last Name>).md`).

### Index / Log / Health

Single files with minimal frontmatter:

```yaml
---
type: index   # or log / health
date_updated: <YYYY-MM-DD>
---
```

---

## Note templates

### Concept template

```markdown
---
type: concept
area: <area>
keyword: [<kw1>, <kw2>]
date_created: <YYYY-MM-DD>
sources: []
related: []
---

# <Concept Title>

## What it is

<One paragraph: crisp definition of the concept. No filler.>

## Why it matters

<One paragraph: the tension this concept resolves or the question it answers.>

## How it works / key moves

<Bulleted list or short prose: the mechanism, the moving parts, the non-obvious properties.>

## Evidence

- <Quote or datapoint> — [[source]]
- <Quote or datapoint> — [[source]]

## Open questions

- <What's unresolved, what would change this view>
```

### Query template

```markdown
---
type: query
area: <area>
keyword: [<kw1>]
date_created: <YYYY-MM-DD>
question: "<the question>"
answered_from: []
---

## Short answer

<2–4 sentence answer, dense.>

## Evidence

- <Point> — [[reference]]
- <Point> — [[reference]]

## Follow-ups

- <New questions this answer surfaces>
```

### Person template

```markdown
---
type: person
area: <primary area>
keyword: []
date_created: <YYYY-MM-DD>
aliases: []
sources_by: []
concepts_informed: []
---

# <Person Name>

## Who

<One paragraph: what they do, what they're known for, why they show up in this vault.>

## Lines of thinking

<Bulleted list: distinctive ideas or positions. Each links to a concept or source.>

- <Idea> — [[concept or source]]

## Notes

<Anything personal: interactions, impressions, why you care.>
```

### Source template

```markdown
---
type: source
area: <area>
keyword: []
date_created: <YYYY-MM-DD>
title: ""
author: ""
url: ""
published_date:
ingested_from: <web-clipper|readwise|manual|inbox-drop>
concepts_informed: []
---

# <Title>

## Summary

<3–5 bullet summary. The core claims.>

## Key quotes

> "<Verbatim quote>"

> "<Verbatim quote>"

## Why it matters

<One or two lines connecting this source to existing concepts or active interests.>
```

---

## Auto-behaviors when cwd is inside this vault

1. **Auto-log substantive queries.** After answering a question that took real research or synthesis (not trivial back-and-forth), create a `wiki/<YYYY-MM-DD>-<slug>.md` query note with full frontmatter.
2. **Enforce frontmatter on every new note.** No untyped notes. If `type` is ambiguous, ask.
3. **Wikilinks for all internal references.** Never bare text. `[[Note Name]]` style.
4. **No writes outside the vault.** Never edit anything in `~/` or other project folders unless explicitly asked.
5. **Densify on every touch.** Triage and ask both propose concept-page work. Don't let sources sit un-mined.
6. **Log significant actions** to `wiki/log.md`. One line per action.

---

## Slash commands

- `/foundry-ask "<question>"` — logs a query, writes the answer with wikilinks, optionally crystallises as a concept
- `/foundry-triage` — processes everything in `inbox/`, writes sources, proposes concept densifications
- `/foundry-densify` — periodic pass to weave recent sources/queries into concept pages
- `/foundry-lint` — refreshes `health.md` and `index.md`, surfaces issues

---

## Optional: second-vault read contract

If you have a separate read-only vault (e.g. an existing Obsidian vault) you want to cite into, declare it here:

```
Second vault: <absolute path>
Read-only. Cite via [[<full-path>]] wikilinks. Never write or modify.
```

When this section is present, the agent may search and cite into that vault. Without it, the agent stays self-contained.

---

## Extending this schema

Changes to this file are meaningful — this is the operating contract.

- **Adding an `area/*`**: add it to the closed list above in the same session as the first note using it.
- **Adding a `type`**: rare. Needs a real justification.
- **Adding a frontmatter field**: document here first, then use it. Backfill existing notes if the field is required.

Keep it simple. When in doubt, fewer types, fewer required fields, more freedom in `keyword`.
