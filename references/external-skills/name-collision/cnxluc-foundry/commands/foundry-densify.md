---
description: Periodic densification pass — scan recent sources and queries, propose concept stubs for gaps and edits for existing concepts. Run weekly or after a batch import.
---

You are running a densification pass on the foundry vault. This is the heartbeat of the compounding wiki: sources and queries enter through ingestion, but they only compound when their claims are woven into concept pages.

## Step 1 — Read the vault's CLAUDE.md

Find the vault root and read `$VAULT/CLAUDE.md` for the schema and conventions.

## Step 2 — Decide the scope

Default scope: everything in `$VAULT/sources/` and `$VAULT/wiki/<YYYY-MM-DD>-*.md` (query notes) **not yet referenced by any concept page**, plus the 14 most recent items overall.

The user may pass a narrower scope:

- `/foundry-densify --since 2026-04-01` — only items dated on/after a given date
- `/foundry-densify --area craft/ai` — only items in a given area
- `/foundry-densify <filename>` — focus on a single source or query

If the scope is ambiguous, ask the user.

## Step 3 — Build the candidate set

Walk the in-scope sources and query notes. For each, ask: **what concept(s) does this support, contradict, or refine?**

For each candidate item, output a short reasoning trace:

- Item: `<filename>`
- Core claim(s): `<1–2 sentences>`
- Existing concept matches: `<list of [[Concept Title]]>` (or "none")
- Proposed action: densify [[X]] / create new concept [[Y]] / skip (reason)

Show this reasoning to the user before applying any edits. The user accepts or rejects each proposal individually. Defer to the user on close calls.

## Step 4 — Apply densifications

For each user-approved densification on an **existing** concept:

- Open the concept note. Find the right section (usually `## Evidence` or a relevant H3).
- Add the new evidence bullet or quote with a wikilink to the source/query.
- Update the concept's `sources:` frontmatter to include the new wikilink if missing.
- Update the source's `concepts_informed:` field to include the concept if missing.
- Show the diff before saving.

For each user-approved **new** concept:

- Create `$VAULT/wiki/<Concept Title>.md` from `templates/concept.md`.
- Populate frontmatter: pick the right `area`, infer `keyword` from the source(s), set `date_created`, link the source(s) in `sources:`, leave `related: []` initially.
- Body: minimum **What it is** (one paragraph) and **Why it matters** (one paragraph). Don't overreach — a thin concept is fine as a seed.
- Add the concept to `$VAULT/wiki/index.md` under its area heading.

## Step 5 — Look for cross-links

After applying densifications, do one more pass: walk the touched concepts and look for `related:` opportunities. If two concepts you just edited bear on each other, propose adding each to the other's `related:` field. Show the user.

This is where the graph grows. A single source that produces an edit on three different concepts AND surfaces a `related:` link between two of them is the densification working as designed.

## Step 6 — Log

Append one line to `$VAULT/wiki/log.md`:

```
- <YYYY-MM-DD> — Ran /foundry-densify. Scope: <description>. <N> concepts densified, <M> concepts created, <K> related: links added. Items processed: <count>.
```

## Step 7 — Report

Under 150 words. Structured as:

- **Densified:** list of `[[Concept]]` with one-line on what was added
- **Created:** list of new `[[Concept]]`
- **Cross-linked:** new `related:` pairs
- **Skipped:** items the user rejected (with brief reason)

## When to refuse to densify

Some items genuinely don't deserve concept-page work — they may be too narrow, too dated, or duplicative of existing material. Flag these and skip rather than force a weak concept. The wiki compounds because its concepts are load-bearing, not because there are many of them.

## Do not

- Do not apply edits without showing the diff.
- Do not create concepts the user didn't approve.
- Do not invent an `area` to fit a new concept — if no existing area fits, surface that as a question.
- Do not modify source notes' bodies (they are immutable). Only update their `concepts_informed:` frontmatter field.
