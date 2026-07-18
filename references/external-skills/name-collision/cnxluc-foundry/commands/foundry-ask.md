---
description: Log a query to the foundry vault — answer the question substantively, write a wiki query note with full frontmatter and wikilinks, and offer to crystallise the answer as an evergreen concept if it deserves one.
---

You are answering a question that will be logged as a permanent query note in the foundry vault.

The question is provided as the command argument (`/foundry-ask "<question>"`). If the argument is empty or unclear, ask the user for the question first.

## Step 1 — Read the vault's CLAUDE.md

Find the vault root. Typically: the nearest ancestor of the current working directory containing a `CLAUDE.md` file with `# Foundry` or a foundry-style schema header. If multiple are candidates, ask the user.

Read `$VAULT/CLAUDE.md` in full before writing anything. It defines the schema, taxonomy, and any vault-specific conventions.

## Step 2 — Gather references

Before drafting the answer, search the vault for relevant material:

- `$VAULT/wiki/` — existing concept notes, query notes, person notes that bear on the question
- `$VAULT/sources/` — atomic source notes whose claims might inform the answer

If the vault's CLAUDE.md declares a one-way read contract to a second vault (rare but supported), search that vault too and cite via full-path wikilinks.

Note which references you'll cite. Aim for 3–8 wikilinks in the answer — fewer if the topic is thin, more if rich. **Do not invent references.** Cite only notes that actually exist (or, intentionally, ones you're about to create).

## Step 3 — Draft the answer

Use the query template from `templates/query.md` (or as documented in the vault's CLAUDE.md). Structure:

- **Short answer** — 2–4 sentences. Dense, declarative, no filler. This is the load-bearing summary.
- **Evidence** — bulleted points, each backed by at least one wikilink. Quote verbatim where you can.
- **Follow-ups** — open questions or angles the answer surfaces.

Voice: imitate prior query notes in the vault. If none exist yet, default to terse, opinionated, specific. No journalistic hedging.

## Step 4 — Write the query note

Filename: `$VAULT/wiki/YYYY-MM-DD-<kebab-slug>.md`

Slug: a short kebab-case summary of the question (3–6 words). Strip articles, prefer nouns.

Frontmatter (required):

```yaml
---
type: query
area: <single value from the vault's area taxonomy>
keyword:
  - <free-form kebab keyword>
  - <free-form kebab keyword>
date_created: <YYYY-MM-DD>
question: "<the full question, verbatim>"
answered_from:
  - "[[<wikilink>]]"
  - "[[<wikilink>]]"
---
```

If the area is ambiguous or no existing area in the vault fits, **ask the user before guessing**. Adding a new area is a schema change.

## Step 5 — Offer to crystallise as a concept (the densification step)

After writing the query note, evaluate whether the answer contains a stable, evergreen insight that deserves its own concept page.

Heuristics for "yes, crystallise":

- The short answer states a principle that will apply beyond this question
- The user is likely to ask related questions over time
- No existing concept page captures this exact framing
- The answer can be expressed as a declarative statement (e.g. *"Two-layer knowledge systems separate ingest from synthesis"*) rather than a how-to or a one-off opinion

If yes, ask the user:

> This answer has a concept-worthy core: **[[<proposed concept title>]]**. Want me to crystallise it as a concept note? It will link back to this query as one of its sources.

If the user accepts:

- Create `$VAULT/wiki/<Proposed Concept Title>.md` using `templates/concept.md`
- Backfill its `sources:` field with the new query note's wikilink, plus any source notes the answer cited
- Update `$VAULT/wiki/index.md` to include the new concept under its `area` heading
- Log the creation in `$VAULT/wiki/log.md`

If the user declines or the answer doesn't meet the bar, skip silently. Do not insist.

## Step 6 — Log

Append one line to `$VAULT/wiki/log.md`:

```
- <YYYY-MM-DD> — Logged query: <filename> — "<question>"
```

If a concept was crystallised, append a second line:

```
- <YYYY-MM-DD> — Crystallised concept: [[<Concept Title>]] from query <filename>.
```

## Step 7 — Report

Under 80 words. Include:

- Path to the new query file
- The slug used
- Which concepts/sources/people were referenced
- Whether a concept was crystallised (and to what title)

Do not pad the report with restatements of the answer; the answer lives in the file.

## Do not

- Do not write the query note before reading the vault's CLAUDE.md.
- Do not invent wikilinks to notes that don't exist (unless intentionally seeding a stub-to-be).
- Do not crystallise concepts silently. Always ask first.
- Do not write outside `$VAULT`. Never edit anything in a second vault even if a read contract is declared.
