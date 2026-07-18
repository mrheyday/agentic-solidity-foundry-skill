# Foundry starter (verified reference project)

A minimal, security-hardened Foundry project that **builds and passes `forge test`**
on Solidity 0.8.36 (EVM `cancun`). Copy it as a starting point, or read it to see the
skill's standards applied end-to-end.

```bash
cp -R templates/foundry-starter my-project && cd my-project
forge build
forge test -vvv
forge fmt && forge lint
FOUNDRY_PROFILE=ci forge test      # heavy fuzz/invariant runs
```

## What it demonstrates

- **`src/StakingVault.sol`** — custom errors, checks-effects-interactions, a
  transient (EIP-1153) reentrancy guard, NatSpec, and the canonical element order
  from `references/contract-style.md`.
- **`test/StakingVault.t.sol`** — unit tests for every happy + revert path
  (`vm.expectRevert(Err.selector)`), a real **reentrancy attacker**, and **fuzz**
  properties (`bound` inputs, assert invariants not fixed outputs).
- **`test/StakingVault.invariant.t.sol`** — a handler + **stateful invariants**
  (`invariant_Solvency`: tracked total == actual ETH; `invariant_GhostMatchesAccounting`).
- **`script/Deploy.s.sol`** — deploy script (dry-run vs `--broadcast --verify`).
- **`foundry.toml`** — pinned `solc`/`evm_version`, `[profile.ci]` for heavy runs.
- **`.github/workflows/ci.yml`** — fmt-check → lint → build → test (CI profile) → gas snapshot.
- **`lib/forge-std`** vendored so it runs offline out of the box.

## Result (verified)

```
Ran 2 test suites: 8 tests passed, 0 failed, 0 skipped
[PASS] invariant_Solvency  [PASS] invariant_GhostMatchesAccounting
```

Bump `evm_version` in `foundry.toml` to `osaka` for `clz`/EIP-7939, or drop to the
target your deployment chain supports. Transient storage needs `cancun`+.
