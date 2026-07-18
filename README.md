# Agentic Solidity/Foundry Skill

A comprehensive, **self-verifying** [Claude Code](https://claude.com/claude-code) skill
for building, testing, securing, and automating Solidity 0.8.36 smart contracts with
[Foundry](https://getfoundry.sh) (EVM target Osaka/Fusaka).

This isn't a documentation dump — every claim in it is checked. The starter project
`forge test`s green (8/8), the eval fixtures prove their own planted bugs are real
(4/4 tests), and `scripts/self-test.sh` verifies the whole skill's internal consistency
(no dead links, no orphaned docs, no stray build artifacts) on every change.

## What's inside

| Path | What it is |
|---|---|
| `SKILL.md` | The skill definition Claude Code loads — start here. |
| `references/` | Vendored Solidity 0.8.36 + Foundry Book docs, a contract-style guide, a security vulnerability→fix catalogue, an audit workflow with a severity rubric, BTT testing, explorer-verification troubleshooting, gas cookbook, decision trees, deployment security, an LLM-footguns doc, and a drop-in "senior Solidity engineer" agent prompt. |
| `templates/foundry-starter/` | A **verified, runnable** Foundry project (custom errors, checks-effects-interactions, a transient reentrancy guard, unit+fuzz+invariant tests, CI, Makefile) — copy it as a starting point. |
| `scripts/` | 11 automation scripts: the one-command quality gate (`verify.sh`), project scaffolding, security scanning, gas diffing, storage-layout/ABI-breaking-change checks, doc generation, packaging, and the whole-skill integrity check (`self-test.sh`). |
| `evals/` | A graded task suite with verified fixtures — a real reentrancy exploit/fix pair and an audit target with two test-proven planted bugs — for measuring how well an agent applies this skill. |
| `FOUNDRY_MASTER_SNIPPETS.md` | One-page copy-paste index of the most-used commands and config. |
| `MAINTENANCE.md` | The re-vendor/version-bump checklist that keeps the pinned toolchain current. |

## Requirements

- [Claude Code](https://claude.com/claude-code) (CLI, desktop app, or web).
- [Foundry](https://getfoundry.sh) installed (`curl -L https://foundry.paradigm.xyz | bash && foundryup`) — needed to actually run `forge`/`cast`/`anvil`, not to load the skill itself.
- Optional, for specific scripts: `jq` (`scripts/abi-diff.sh`), `slither`/`aderyn` (`scripts/security-scan.sh` — gives an install hint if missing).

## Adding the skill

Skills live as a directory under `~/.claude/skills/<name>/` (global, available in every
project) or `<project>/.claude/skills/<name>/` (scoped to one project). Either way, the
directory just needs to be this repo's contents with `SKILL.md` at its root:

```bash
# Global — available in every Claude Code session
git clone https://github.com/mrheyday/agentic-solidity-foundry-skill.git \
  ~/.claude/skills/foundry-solidity

# Or project-scoped — only active inside one repo
git clone https://github.com/mrheyday/agentic-solidity-foundry-skill.git \
  <your-project>/.claude/skills/foundry-solidity
```

No build step, no config — Claude Code discovers it automatically from `SKILL.md`'s
frontmatter (`name`, `description`) the next time you start a session.

## Running it

You don't "run" the skill directly — you work in Claude Code and it activates
automatically on relevant requests (Foundry commands, Solidity files, testing/auditing/
deployment questions — see the `description` in `SKILL.md` for the exact triggers). What
you *can* run directly:

```bash
# Confirm the skill itself is intact after cloning (or after any edit to it)
./scripts/self-test.sh

# Scaffold a new, verified Foundry project from the starter
./scripts/scaffold.sh ~/my-new-project
cd ~/my-new-project
forge test -vvv          # 8/8 passing out of the box

# The one-command quality gate — run this on YOUR project, not just the starter
./scripts/verify.sh ~/my-new-project
```

To have Claude Code work as a senior Solidity engineer grounded in this skill's
standards, point it at (or paste) `references/agent-prompt.md` — it's a drop-in
role prompt covering the security-first workflow, where each reference lives, coding/
testing standards, a pre-"done" checklist, and token-efficient execution habits.

## License

Apache License 2.0 — see [`LICENSE.txt`](LICENSE.txt). Vendored third-party content
(the Solidity/Foundry doc mirrors, `forge-std`, harvested external skills under
`references/external-skills/`) retains its own upstream license — see each vendored
directory's own `LICENSE`/`INDEX.md` for attribution and terms.
