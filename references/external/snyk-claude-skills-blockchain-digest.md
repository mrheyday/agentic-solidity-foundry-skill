# Snyk — "Top Claude Skills for Smart Contract & Blockchain Developers" (digest)

> **Source (read in full):** https://snyk.io/articles/top-claude-skills-smart-contract-blockchain-developers/
> This is an **attributed digest** of the durable guidance — the article is commercial/copyrighted, so
> it is summarised here rather than copied verbatim. The audit-workflow, weird-token, and
> dependency-scanning material it inspired is folded into `../security.md` and `../resources.md`.

## What Claude skills are (and are not)

A skill is a directory with a `SKILL.md` (YAML frontmatter + Markdown) plus optional `scripts/`,
`references/`, and `assets/`. It is **not**: a `CLAUDE.md` (persistent project memory), a custom slash
command (now merged into skills), an MCP server (a running process exposing tools), or a plugin (a
bundle packaging skills + agents + hooks + MCP servers). Skills can execute code in `scripts/` and
inject dynamic output via `` !`command` `` syntax. A precise `description` is what makes a skill
trigger reliably — vague descriptions activate inconsistently.

## Recommended skills for smart-contract developers

| Skill | Focus | Value | Source |
|-------|-------|-------|--------|
| Trail of Bits — Building Secure Contracts | Algorand, Cairo, Cosmos, Solana, Substrate, TON | Platform-specific scanners + dev guidelines; `/secure-workflow-guide`, `/audit-prep-assistant` | github.com/trailofbits/skills (bundled: `trailofbits-skills.md`) |
| SecSkills — Web3 Pentesting | Multi-chain exploitation | Attack vectors, DeFi exploits, weird-token analysis, Hardhat/Foundry examples | github.com/trilwu/secskills (bundled: `secskills.md`) |
| Arkham Intelligence API | On-chain analytics | Whale tracking, token flows, entity analysis | github.com/Vyntral/arkham-intelligence-claude-skill |

Caveat from the article: the blockchain skill ecosystem is **sparse** — at the time of writing there
were no mature skills for Foundry test generation, gas optimization, or ERC scaffolding (part of why
this `foundry-solidity` skill exists).

## Audit workflow & vulnerability classes (folded into `security.md`)

- **5-step validation** (Trail of Bits `/secure-workflow-guide`): static analysis → special-features
  scan → visual inspection → property/invariant testing → manual review.
- **Pre-audit prep** 1–2 weeks before an external audit.
- **Vulnerability classes** to scan for: reentrancy, integer overflow/underflow, access-control
  bypass, unchecked external calls, delegatecall injection, front-running/MEV, price-oracle
  manipulation.
- **Token integration:** SecSkills covers 20+ "weird" token patterns beyond standard ERC-20/721
  (see `weird-erc20.md`).

## Dependency & skill supply-chain

- **Snyk Vulnerability DB** — https://security.snyk.io/ — disclosed advisories per package/version
  (e.g. `@openzeppelin/contracts`). Scan before pinning/bumping dependencies.
- **Skill safety:** research cited in the article found a meaningful share of public skills carried
  prompt-injection or unsafe code. Before installing any third-party skill, **read its `SKILL.md` and
  bundled scripts** and prefer skills from established sources.

## Authoring

Build custom skills against the **Agent Skills specification** (see `agent-skills-spec.md`) — the
cross-tool format adopted by Claude Code, Codex, Cursor, and Gemini CLI.
