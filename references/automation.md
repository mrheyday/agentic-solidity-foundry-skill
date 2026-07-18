# Automation — the definition of done, and how an agent drives Foundry hands-free

This is the automation spine of the skill: the single gate that decides "done," the
goal→command map an agent runs, and the advanced verification you wire into CI. Built to
run without a human in the loop.

## The definition of done: `scripts/verify.sh`

One command, exits non-zero on the first failure — gate CI, pre-commit, or an autonomous
agent loop on it. **Do not claim work is complete until this is green.**

```bash
scripts/verify.sh [project-dir]
FOUNDRY_PROFILE=ci  scripts/verify.sh    # heavy fuzz/invariant
COVERAGE_MIN=90     scripts/verify.sh    # enforce line coverage >= N%
RUN_SLITHER=1       scripts/verify.sh    # + static analysis
```
Stages: `fmt --check` → `build` → `lint src` → `test` → **size gate** (EIP-170 24576 /
EIP-3860 49152) → optional coverage → optional slither. (Verified green on
`templates/foundry-starter/`.)

## Autonomous agent loop

```
implement a change
  → scripts/verify.sh
     ├─ green?  → done (show the output)
     └─ red?    → read the FAILING stage's output, fix that, repeat
```
Never widen scope on a red gate — fix the failing stage. Never assert green without a run.

## Goal → command (agent cheat sheet)

| Goal | Command |
|---|---|
| New project (verified starter) | `scripts/scaffold.sh <dir>` |
| Add one new contract + test to an existing project | `scripts/new-contract.sh <Name> [dir]` |
| Add CI + test dirs + pipeline to a project | `scripts/setup-foundry-pipeline.sh` |
| Build | `forge build` (`--sizes` for size) |
| Prove it works (the gate) | `scripts/verify.sh` |
| Run tests | `forge test -vvv` (`--match-test`, `--match-contract`, `--match-path`) |
| Heavy fuzz/invariant | `FOUNDRY_PROFILE=ci forge test` |
| Coverage | `forge coverage --report summary` (or lcov for tooling) |
| Fork test | `forge test --fork-url $RPC --match-path 'test/fork/*'` (pattern: `templates/foundry-starter/test/fork/`) |
| Format / lint | `forge fmt` · `forge lint src -D warnings` |
| Gas of a change | `scripts/gas-diff.sh` (or `forge snapshot --diff`) |
| Static analysis | `scripts/security-scan.sh` (Slither+Aderyn+4naly3er+lint) |
| Upgrade-safety (storage) | `scripts/storage-check.sh <Contract>` / `--all` |
| ABI / breaking-change check | `scripts/abi-diff.sh <base-ref> <head-ref>` (needs `jq`; fails with an install hint if missing) |
| Generate docs (NatSpec → site) | `scripts/gen-docs.sh` (`forge doc` + a NatSpec-completeness hint) |
| Deploy (dry-run → broadcast) | `forge script script/Deploy.s.sol --rpc-url $RPC [--broadcast --verify]` — see `deployment-security.md` for signing |
| Interact with a live contract | `cast call` / `cast send` (see `cast-advanced.md`) |
| REPL a snippet | `chisel` |
| Package the skill for distribution | `scripts/bundle.sh` |

## Advanced automated verification (wire into CI for high-value code)

- **Coverage gate:** `forge coverage --report summary`; fail below a threshold
  (`COVERAGE_MIN=… scripts/verify.sh`). `--report lcov` for Codecov upload.
- **Property fuzzing:** Echidna / Medusa. Write `echidna_*`/property tests; run in CI on a
  schedule. `medusa fuzz` (parallel). Config: `echidna.yaml` / `medusa.json`.
- **Symbolic / bounded proof:** Halmos — write a `check_*`-prefixed function (not
  `test_*`) in a normal `forge` test file and it becomes a symbolic proof over all
  inputs (bounded by `--loop N`), e.g. `check_ValueConservation` proving
  `deposit == withdraw + remaining` for every possible input, not just fuzzed samples:
  `halmos --function check_ValueConservation --loop 4`.
- **Formal spec (Certora):** CVL spec files with **ghost variables** + **hooks** prove
  cross-storage invariants a single-function proof can't reach — e.g. a ghost tracking
  sum-of-balances, updated on every storage write:
  ```cvl
  ghost mathint sumBalances;
  hook Sstore balances[KEY address user] uint256 newValue (uint256 oldValue) {
      sumBalances = sumBalances + newValue - oldValue;
  }
  invariant sumOfBalancesEqualsTotal() sumBalances == totalSupply();
  ```
  Run via `certoraRun certora/conf/Token.conf`. Reach for this over Halmos when the
  invariant spans many storage slots/functions, not just one function's inputs.
- **Mutation testing:** measure test strength — `gambit mutate` / `vertigo-rs` /
  `necessist`. A surviving mutant = a test that should have failed but didn't. Gate on a
  minimum mutation score for critical modules.
- **Static analysis in CI:** the `crytic/slither-action` GitHub Action; commit a
  `slither.config.json` so results are deterministic (see `templates/foundry-starter/slither.config.json`).
- **Gas regression:** commit `.gas-snapshot`; `forge snapshot --check` fails CI on regression;
  a PR-comment bot (e.g. `Rubilmax/foundry-gas-diff`) surfaces the diff.
- **Fuzz/invariant reproducibility:** pin `fuzz.seed`; persist the corpus dir so CI failures
  reproduce locally.

## Pre-commit (fast local gate)

`.pre-commit-config.yaml` (or a `.git/hooks/pre-commit` calling `scripts/verify.sh`):
```yaml
repos:
  - repo: local
    hooks:
      - id: forge-fmt
        name: forge fmt
        entry: forge fmt --check
        language: system
        pass_filenames: false
      - id: forge-verify
        name: forge verify gate
        entry: scripts/verify.sh
        language: system
        pass_filenames: false
```

## CI

- Minimal: `templates/foundry-starter/.github/workflows/ci.yml` (fmt → lint → build → test → gas snapshot).
- Full pipeline into an existing repo: `scripts/setup-foundry-pipeline.sh` writes
  `.github/workflows/foundry.yml` + a local runner. Extend with coverage upload, the
  slither-action, and a gas-diff comment for a best-in-class gate.

## Make / just (standard entrypoints)

`templates/foundry-starter/Makefile` exposes the canonical targets
(`make build test fmt lint cov gas scan verify`) so humans, CI, and agents share one
vocabulary. `verify` == the gate above.
