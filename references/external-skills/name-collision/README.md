# ⚠️ Name-collision repos — NOT the EVM Foundry toolkit

These skills were vendored **at the user's explicit request**. They share the word
"Foundry"/"forge" with the Solidity toolchain but have **nothing to do with `forge`/`cast`/
`anvil`/`chisel` or smart-contract development**. Do **not** consult them for Solidity/Foundry
questions — they will mislead. They are kept here only for completeness/reference.

For actual Foundry/Solidity work, use the parent skill's own references and the on-topic
community skills one level up in `references/external-skills/` (sablier, towns, hairyf).

## What each one actually is

| Directory | Source | License | What "Foundry"/"forge" means here |
|-----------|--------|---------|-----------------------------------|
| `jameesy-foundry-vault/` | [jameesy/foundry-vault](https://github.com/jameesy/foundry-vault) `b8719a8f` | **⚠️ NO LICENSE** (all-rights-reserved) | An **Obsidian knowledge vault** — Karpathy-style "second brain" LLM wiki. `/foundry-ingest`, `/foundry-compile`, `/foundry-lint` operate on *notes*, not code. Only the `.claude/commands/` + CLAUDE.md + README vendored; the personal wiki content was left upstream. Attribution-only; delete if the author objects. |
| `cnxluc-foundry/` | [CnxLuc/foundry](https://github.com/CnxLuc/foundry) `1b3c078c` | **MIT** | Same knowledge-vault concept as above (a clean-room "Foundry" wiki skill): `/foundry-init`, `/foundry-ask`, `/foundry-triage`, `/foundry-densify`, `/foundry-lint` (= wiki health check). Full skill vendored (MIT). |
| `agentic-kb-foundry/` | [jaydubya818/Agentic-KB](https://github.com/jaydubya818/Agentic-KB) `24f2a5bf` | **⚠️ NO LICENSE** | A larger agentic knowledge-base with a "Foundry" note-capture pipeline (`/foundry-capture-*`, `/foundry-ingest`, `/foundry-propose`). Only the `foundry-*` commands + supporting scripts vendored. Attribution-only. |
| `context-cascade-skill-forge/` | [DNYoussef/context-cascade](https://github.com/DNYoussef/context-cascade) `12bc124e` `skills/foundry/skill-forge` | **MIT** | A **skill-authoring meta-skill** ("skill-forge" — a system for *creating Claude skills*). Tagged `category: foundry` but "forge" = forging skills, not `forge` the CLI. Full skill-forge tree vendored (MIT). |

`.source-sha` in each directory records the exact upstream commit.

## Why they were flagged as collisions

The GitHub code search `foundry prompt solidity` matches on the token "foundry" in file paths
and text. Three distinct communities use "Foundry"/"forge" for unrelated things: (1) the
Solidity toolkit, (2) Karpathy-style knowledge vaults / LLM wikis, (3) skill-authoring
systems. Only (1) belongs in this skill; (2) and (3) are quarantined here so they can't be
mistaken for authoritative Foundry-Solidity guidance.
