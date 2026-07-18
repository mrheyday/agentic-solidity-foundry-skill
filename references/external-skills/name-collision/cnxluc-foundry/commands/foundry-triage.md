---
description: Process items in the inbox into immutable source notes under sources/, then propose concept-page densifications under wiki/ for each new source.
---

You are processing the foundry vault's `inbox/`. For each item: detect type, write a complete source note under `sources/`, archive or remove the inbox entry, then propose concept-page work.

## Step 1 — Read the vault's CLAUDE.md

Find the vault root and read `$VAULT/CLAUDE.md`. The schema, the area taxonomy, and the `ingested_from` allowed values are vault-specific.

## Step 2 — Inventory the inbox

List everything in `$VAULT/inbox/`. For each item, note:

- File type (`.md`, `.pdf`, `.html`, `.png/jpg`, plain text, URL embedded in a file)
- Filename and any obvious title hints
- Approximate size / pages

If the inbox is empty, report so and stop.

## Step 3 — Mode: batch or single

If the user invoked `/foundry-triage <filename>`, process only that file.

Otherwise, default to **batch mode**: process all items, but pause between each to confirm the source frontmatter before writing. The cost of a wrong `area` or a wrong `author` is high — confirmation is cheap.

## Step 4 — For each inbox item

### 4a. Extract metadata

Determine:

- `title` — clear, plain, no clickbait fragments
- `author` — person or org; `"—"` if genuinely unknown
- `url` — primary canonical URL if applicable; `"—"` if none
- `published_date` — ISO date if known, blank otherwise
- `ingested_from` — one of the values listed in the vault's CLAUDE.md (e.g. `web-clipper`, `readwise`, `manual`, `inbox-drop`)

For PDFs and HTML, read enough of the content to identify title and author. For URLs in a `.md` file, follow them with WebFetch if possible.

### 4b. Pick the area

Use the vault's `area/*` taxonomy. If no existing area fits, **ask the user** — adding a new area is a schema change, do not invent silently.

### 4c. Write the source note

Filename: `$VAULT/sources/<short descriptive title> (<author last name>).md` (mirror existing conventions in the vault).

Use `templates/source.md` as the skeleton. Frontmatter:

```yaml
---
type: source
area: <single value>
keyword:
  - <kebab-keyword>
date_created: <YYYY-MM-DD>
title: "<title>"
author: "<author>"
url: "<url or —>"
published_date: <YYYY-MM-DD or blank>
ingested_from: <allowed value>
concepts_informed: []
---
```

Body:

- **Summary** — 3–5 bullets capturing the core claims, in the source's own language where possible
- **Key quotes** — verbatim, attributed
- **Why it matters for the vault** — 1–2 lines connecting this source to existing concepts or active interests, or naming what it should inform

### 4d. Archive the inbox item

- If the inbox file is the same content (e.g. a downloaded PDF), move it to a `inbox/_archive/` subfolder (create if missing) or delete it — confirm the user's preference on first run and remember it.
- If the inbox file is a metadata stub or pointer (e.g. a `.md` with a URL), delete it.

### 4e. Propose concept densification (densification baked in)

After writing the source, identify **1–3 concept pages** this source should inform:

- For each candidate, search `$VAULT/wiki/` for an existing concept page that fits.
- For each existing match: propose a specific, line-level densification — a new evidence bullet to add, a quote to weave in, or an updated framing. Show the user the exact diff you propose.
- For each gap (no concept fits and the idea is concept-worthy): propose a new concept stub. Give it a title and a one-sentence "What it is." Ask the user to confirm before creating.

The user approves or rejects each proposal individually. On approval:

- For existing concept edits: apply the edit, ensure the source is in the concept's `sources:` frontmatter, and add the concept to the source's `concepts_informed` field.
- For new concept stubs: create `$VAULT/wiki/<Concept Title>.md` from `templates/concept.md` with frontmatter populated, the source linked in `sources:`, and a body containing at minimum the **What it is** section.

## Step 5 — Update index and log

After processing all items:

- For each new concept created, add a line under its `area` heading in `$VAULT/wiki/index.md`.
- Append a summary line to `$VAULT/wiki/log.md`:

```
- <YYYY-MM-DD> — Triaged inbox: <N> sources written, <M> concepts created, <K> existing concepts densified. Sources: <comma-separated short titles>.
```

## Step 6 — Report

Under 120 words. List sources written, concepts created or densified, and any items skipped (with reason).

## Do not

- Do not silently invent an `area` or an `ingested_from` value.
- Do not rewrite source notes after they're written. Sources are immutable.
- Do not skip densification. Every triaged source should at minimum be evaluated for concept work, even if the user declines.
- Do not bulk-apply concept edits without showing the user the proposed diff first.
