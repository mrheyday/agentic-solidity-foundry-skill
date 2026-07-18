# Maintenance — keeping this skill best-in-market

Skills rot. This is the checklist to keep the pinned toolchain, docs, and refs current.
Update the "Last verified" stamp each pass.

**Last verified:** 2026-07-18 · **Solidity pin:** 0.8.36 · **Foundry book commit:** `8a3eab90` (2026-06-29)

## When a new Solidity release lands

1. Download the release source (has `docs/`) — e.g. `solidity-0.8.NN/`.
2. Re-vendor the language docs:
   ```bash
   SRC=<release>/docs
   DEST=references/solidity-0.8.NN-language
   mkdir -p "$DEST"
   cp "$SRC"/*.rst "$DEST"/; cp -R "$SRC"/{contracts,types,internals,grammar,examples} "$DEST"/
   cp "$SRC"/bugs.json "$SRC"/bugs_by_version.json "$DEST"/
   ```
3. Rewrite `$DEST/INDEX.md` (copy the prior one; update the "what changed" section from
   the release `Changelog.md`).
4. Remove the old `solidity-0.8.<old>-language/`.
5. Bump every `0.8.<old>` → `0.8.NN` in `SKILL.md` and `references/*.md`
   (preserve feature-version mentions like `0.8.26+`). Update `solidity-modern.md`'s
   version table + EVM-version section with the new features.
6. Update the starter's `pragma`/`foundry.toml` if the pin moves.

## When Foundry updates

- The Foundry book is a git mirror. Re-vendor by re-cloning `foundry-rs/book` at a newer
  commit into `references/foundry-book/` (update the pinned-commit + Reviewed lines in its
  `INDEX.md`), or spot-fetch changed pages from https://getfoundry.sh and note the review date.
- Verify `references/*.md` command flags against `foundry-book/pages/reference/`.

## After ANY edit to the skill itself

Run `scripts/self-test.sh` — one command covering script syntax/exec bits, the
starter's full quality gate, the eval fixtures, orphan-reference detection, dead-link
detection in SKILL.md, and stray-build-artifact cleanup. Idempotent (self-cleans after
each run — safe to run repeatedly). Don't consider a skill edit done until this is green.

## Every quarter (or on demand)

- [ ] `scripts/self-test.sh` — whole-skill integrity (see above).
- [ ] Re-run the eval suite (`evals/README.md`) against the current model — target 100% on T1–T5.
- [ ] Re-verify external links in `references/resources.md` (dead-link sweep).
- [ ] Check EIP statuses (`references/contract-style.md` external-standards) — final/updated.
- [ ] Confirm the vendored `bugs_by_version.json` covers the pinned version.
- [ ] Update this file's "Last verified" stamp.

## Invariants of the skill (don't break these)

- Exactly **one** pinned `solidity-0.8.NN-language/` reference dir at a time.
- The starter **always** builds + `forge test` green on the pin (it's the credibility anchor).
- `SKILL.md` References list points to every `references/*.md` (no orphans, no dead links).
- No secrets, no `.env`, no `out/`/`cache/`/`broadcast/` vendored.
