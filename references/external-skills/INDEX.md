# External Foundry/Solidity skills — vendored for cross-reference

Third-party, community-authored Foundry/Solidity Claude skills, vendored here as **reference
material** so their testing patterns, cheatcode notes, and conventions are available offline
and can be harvested into this skill's own references over time. These are *other people's
skills* — not authoritative for this project. Where they conflict with the skill's pinned
toolchain (Solidity 0.8.34, EVM `osaka`, the vendored Foundry book), **the skill's own
references win**. Read these for extra patterns and second opinions, not as ground truth.

Discovered via GitHub code search for `foundry prompt solidity` (2026-07-01).

## Provenance & licenses

| Directory | Source | Pinned commit | License | Notes |
|-----------|--------|---------------|---------|-------|
| `sablier-foundry-testing/` | [sablier-labs/evm-monorepo](https://github.com/sablier-labs/evm-monorepo) `.agents/skills/foundry-testing` | `4f311e4b` | **Multi-license** — repo contracts are BUSL-1.1; docs/skill text under the repo's secondary terms. Attribution retained. | Highest-signal: a production protocol team's testing skill. Strong on invariant patterns, formal verification, gas benchmarking, deployment checklists. |
| `towns-foundry-testing/` | [towns-protocol/towns](https://github.com/towns-protocol/towns) `.claude/skills/foundry-testing` | `839aba6f` | **MIT** | Concise "load before writing .t.sol" testing skill — fuzz, gas benchmarks, naming conventions. |
| `hairyf-foundry/` | [hairyf/blockchain-skills](https://github.com/hairyf/blockchain-skills) `skills/foundry` | `f7235450` | **MIT** | Full parallel Foundry skill (Forge/Cast/Anvil/Chisel) with a granular `references/` split incl. `features-lint.md`, `features-invariant.md`, `features-fork-testing.md`. Good structural comparison to ours. |
| `revm-foundry-compare/` | [Emire221/god_tier_arbitraj](https://github.com/Emire221/god_tier_arbitraj) `.copilot/skills/revm-foundry-compare.skill.md` | `10eb6cb2` | **⚠️ NO LICENSE** (all-rights-reserved upstream) | Kept as a **short attributed excerpt for reference only** — a skill for wei-by-wei comparison of REVM (Rust) simulation output against Foundry (Solidity) test logs. Directly relevant to this project's REVM pre-flight (ADR-026). Written in Turkish. Do not redistribute; if the author objects, delete. |

`.source-sha` in each directory records the exact upstream commit for refresh/diffing.

## Name-collision repos — quarantined under `name-collision/`

The same code search surfaced several repos where "Foundry"/"forge" means a knowledge-vault
wiki or a skill-authoring system, unrelated to the Solidity toolchain. These were vendored
**at the user's request** but kept in the `name-collision/` subfolder with a prominent warning
README, so they can't be mistaken for authoritative Foundry-Solidity guidance:

- `name-collision/jameesy-foundry-vault/` + `name-collision/cnxluc-foundry/` +
  `name-collision/agentic-kb-foundry/` — Karpathy-style LLM knowledge-vault skills
  (`/foundry-lint` = wiki health check, not `forge lint`).
- `name-collision/context-cascade-skill-forge/` — a *skill-creation* meta-skill ("skill-forge"),
  tagged `category: foundry` but about forging skills, not `forge`.

**Do not consult `name-collision/` for Solidity/Foundry questions.** See its `README.md`.

## How to refresh

```bash
python3 /tmp/vendor_skills.py   # re-run the fetch (see skill history), or per source:
# gh api "repos/<owner>/<repo>/git/trees/main?recursive=1" --jq '.tree[].path' | grep <skill-path>
# then curl raw.githubusercontent.com/<owner>/<repo>/main/<file>
```

Update the pinned-commit column above after refreshing.

## Harvested into our own references (done)

Key patterns from these skills have been folded into the skill's first-party references with
attribution (the vendored copies remain here as the full source):

- `sablier-foundry-testing/references/invariant-patterns.md` → **`references/testing.md`**
  (Store pattern, status-transition invariants, invariant-category table).
- `sablier-foundry-testing/references/formal-verification.md` → **`references/testing.md`**
  (new "Formal / Symbolic Verification (Halmos, Certora)" section).
- `revm-foundry-compare/` → **`references/testing.md`** (new "REVM ↔ Foundry parity" subsection
  under Differential Testing; tolerance table tied to ADR-026).
- `hairyf-foundry/references/features-lint.md` → **`references/linting.md`** (new "Internals &
  authoring a custom lint rule" section — two-pass AST/HIR architecture).

Not yet harvested (still worth a look for future iterations): `sablier-.../gas-benchmarking.md`,
`sablier-.../deployment-checklist.md`, the rest of `hairyf-foundry/references/`.
