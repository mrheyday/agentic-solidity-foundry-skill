---
description: Run health checks on the foundry vault. Regenerate health.md and index.md, surface broken links, orphans, singletons, missing frontmatter, and template deviations. Append a one-line run record to log.md.
---

You are running a full lint pass on the foundry vault. This refreshes the health dashboard and the master index, and flags issues that need user attention.

`health.md` and `index.md` are **regenerated wholesale** — they are agent-owned. Do not preserve manual edits to those two files.

## Step 1 — Read the vault's CLAUDE.md

Find the vault root and read `$VAULT/CLAUDE.md`. The lint rules, the closed taxonomy values, and the `ingested_from` allowed values are vault-specific.

## Step 2 — Inventory

Walk the vault and count:

- **Sources** — files in `$VAULT/sources/` with `type: source` frontmatter
- **Concepts** — files in `$VAULT/wiki/` with `type: concept`
- **Queries** — files in `$VAULT/wiki/` with `type: query`
- **People** — files in `$VAULT/wiki/` with `type: person`
- **Singletons** — `index.md`, `log.md`, `health.md`

Count per-area for each note kind. This produces the per-area growth table.

## Step 3 — Wikilink stats

Walk every note and extract every `[[...]]` wikilink. For each:

- Resolve the target (which note in the vault does it point to?)
- Classify: **internal** (target is in `$VAULT/`), **cross-vault** (target is in a declared second vault, per CLAUDE.md), or **broken** (target does not exist)

Aggregate:

- Total internal wikilinks
- Total cross-vault wikilinks (if any)
- Total broken wikilinks (with file + target)
- Per-note in-degree (how many notes link *to* this note)
- Per-note out-degree (how many notes this note links *out* to)

## Step 4 — Surface issues

Build a list of issues, grouped:

### Frontmatter validation

- Missing required fields: any note without `type`, `area`, or `date_created`
- Sources with placeholder URLs (`url: "—"`) — flag count and per-file list
- Notes with `area` values outside the closed list in CLAUDE.md
- Notes with `ingested_from` (sources only) outside the allowed set

### Structural issues

- **Orphan notes** — in-degree 0 and out-degree 0
- **Singleton keywords** — keywords used exactly once across the vault (likely typos or over-specific)
- **Stale wikilinks** — references to notes that no longer exist (broken cross-vault links too)
- **Under-cited sources** — sources where `concepts_informed:` is empty (the source has not yet been densified into the wiki)
- **Concept stubs** — concepts that are missing expected template sections (e.g. no "Evidence" section), or have fewer than 2 wikilinks total

### Content drift

- Concepts whose `sources:` list includes wikilinks to notes that no longer exist
- Person notes with empty `sources_by:` AND empty `concepts_informed:` (the person is referenced but the page is a stub)

## Step 5 — Regenerate `index.md`

Overwrite `$VAULT/wiki/index.md`. Use `templates/index.md` as the skeleton. Group concepts under their `area` heading, alphabetised. One line per concept: `- [[Concept Title]] — <one-line description from the concept's "What it is" section, truncated to ~100 chars>`.

If the concept has no "What it is" section, just list the title.

## Step 6 — Regenerate `health.md`

Overwrite `$VAULT/wiki/health.md`. Use `templates/health.md` as the skeleton. Include:

- **Stats block** — total counts, last lint run date
- **Per-area growth** — table of `area` → (concepts, queries, sources)
- **Wikilink stats** — internal, cross-vault, broken
- **Issues** — each section from Step 4 with counts and per-file lists where applicable
- **Top of mind** — list 3 specific actions the user could take to improve health (e.g. "X sources have empty concepts_informed; consider /foundry-densify")

## Step 7 — Log

Append one line to `$VAULT/wiki/log.md`:

```
- <YYYY-MM-DD> — Ran /foundry-lint. <S> sources, <C> concepts, <Q> queries, <P> people. <I> validation issues flagged (<broken-links count> broken links, <orphans count> orphans, <singletons count> singleton keywords).
```

## Step 8 — Report

Under 150 words. Surface:

- Total counts
- The top 3–5 most actionable issues (with specific filenames)
- A pointer: "See `$VAULT/wiki/health.md` for the full dashboard."

## Do not

- Do not preserve manual edits in `health.md` or `index.md`. They are regenerated. If the user has been editing those files manually, warn them before overwriting.
- Do not fix issues automatically. Lint *surfaces* issues; the user (or `/foundry-densify`, `/foundry-triage`) acts on them.
- Do not silently drop entries from the index. Every concept must appear.
