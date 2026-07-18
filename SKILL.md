---
name: foundry-solidity
description: Build, test, secure, and automate Solidity 0.8.36 smart contracts with the Foundry toolkit (EVM target Osaka/Fusaka). Use when developing Ethereum/EVM contracts, writing Forge tests (unit/fuzz/invariant/fork), auditing/reviewing contracts for vulnerabilities, setting up CI/gas-regression/ABI-breaking-change gates, deploying (incl. signing/multisig/secrets hygiene), debugging with Cast/Anvil/Chisel, configuring foundry.toml, or checking 0.8.36 language semantics. Bundles the authoritative Solidity 0.8.36 + Foundry docs, a verified runnable starter project, a one-command quality gate (scripts/verify.sh), a security vulnerability→fix catalogue and audit workflow with a severity rubric, and a graded eval suite. Triggers on Foundry commands (forge, cast, anvil, chisel), Solidity testing/auditing/security-review requests, smart-contract development, gas optimization, deployment/signing questions, solc/EVM-version questions, or files like foundry.toml, *.t.sol, *.s.sol.
metadata:
  version: "0.7.0"
  openclaw:
    homepage: https://github.com/tenequm/skills/tree/main/skills/foundry-solidity
    emoji: "⚒️"
    primaryEnv: PRIVATE_KEY
    requires:
      bins:
        - forge
        - cast
        - anvil
    envVars:
      - name: PRIVATE_KEY
        required: false
        description: Deployer signing key. Use throwaway/testnet keys.
      - name: ETHERSCAN_API_KEY
        required: false
        description: Etherscan verification API key.
      - name: MAINNET_RPC_URL
        required: false
        description: Ethereum mainnet RPC endpoint.
      - name: SEPOLIA_RPC_URL
        required: false
        description: Sepolia testnet RPC endpoint.
      - name: ARBITRUM_RPC_URL
        required: false
        description: Arbitrum RPC endpoint.
      - name: OPTIMISM_RPC_URL
        required: false
        description: Optimism RPC endpoint.
      - name: ARBISCAN_API_KEY
        required: false
        description: Arbiscan verification key.
      - name: OPTIMISTIC_ETHERSCAN_API_KEY
        required: false
        description: Optimistic Etherscan verification key.
      - name: POLYGONSCAN_API_KEY
        required: false
        description: Polygonscan verification key.
      - name: BASESCAN_API_KEY
        required: false
        description: Basescan verification key.
      - name: DEPLOYER_PRIVATE_KEY
        required: false
        description: Alternative deployer key alias.
      - name: TEST_ADMIN
        required: false
        description: Test admin address used in fork tests.
---

# Foundry Solidity Development

Complete guide for building secure, efficient smart contracts with **Foundry (latest)** and **Solidity 0.8.36**.

## When to Use This Skill

- Developing Ethereum/EVM smart contracts
- Writing Forge tests (unit, fuzz, invariant, fork)
- Deploying contracts with scripts
- Using Foundry tools (forge, cast, anvil, chisel)
- Working with `foundry.toml`, `*.t.sol`, `*.s.sol` files
- Debugging transactions and contract interactions

## Quick Start

```bash
# Create new project
forge init my-project && cd my-project

# Build contracts
forge build

# Run tests
forge test

# Deploy (dry-run)
forge script script/Deploy.s.sol --rpc-url sepolia

# Deploy (broadcast)
forge script script/Deploy.s.sol --rpc-url sepolia --broadcast --verify
```

## Project Structure

```
my-project/
├── foundry.toml          # Configuration
├── src/                  # Contracts
│   └── Counter.sol
├── test/                 # Tests (*.t.sol)
│   └── Counter.t.sol
├── script/               # Deploy scripts (*.s.sol)
│   └── Deploy.s.sol
└── lib/                  # Dependencies
    └── forge-std/
```

## Core Commands

### Build & Test

```bash
forge build                          # Compile
forge test                           # Run all tests
forge test -vvvv                     # With traces
forge test --match-test testDeposit  # Filter by test name
forge test --match-contract Vault    # Filter by contract
forge test --fork-url $RPC_URL       # Fork testing
forge test --gas-report              # Gas usage report
```

### Lint & Format

```bash
forge lint                           # native Solidity linter (also runs inside `forge build`)
forge lint --severity high med       # only high/medium severity buckets
forge lint -D warnings               # CI gate: non-zero exit on any finding
forge build --no-lint                # build once without linting (alias --skip-lint)
forge fmt                            # format sources
forge fmt --check                    # verify formatting (CI)
```

See `references/linting.md` for the full rule catalogue, config, and inline suppression.

### Deployment

```bash
# Single contract
forge create src/Token.sol:Token --rpc-url sepolia --private-key $KEY --broadcast

# Script deployment (recommended)
forge script script/Deploy.s.sol:Deploy --rpc-url sepolia --broadcast --verify

# Verify existing contract
forge verify-contract $ADDRESS src/Token.sol:Token --chain sepolia
```

### Cast - Blockchain Interactions

```bash
cast call $CONTRACT "balanceOf(address)" $USER --rpc-url mainnet
cast send $CONTRACT "transfer(address,uint256)" $TO $AMOUNT --private-key $KEY
cast decode-tx $TX_HASH
cast storage $CONTRACT 0 --rpc-url mainnet
```

### Anvil - Local Node

```bash
anvil                           # Start local node
anvil --fork-url $RPC_URL       # Fork mainnet
anvil --fork-block-number 18000000
```

## Basic Test Contract

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.36;

import {Test, console} from "forge-std/Test.sol";
import {Counter} from "../src/Counter.sol";

contract CounterTest is Test {
    Counter public counter;
    address public user;

    function setUp() public {
        counter = new Counter();
        user = makeAddr("user");
        deal(user, 10 ether);
    }

    function test_Increment() public {
        counter.increment();
        assertEq(counter.number(), 1);
    }

    function test_RevertWhen_Unauthorized() public {
        vm.expectRevert("Unauthorized");
        vm.prank(user);
        counter.adminFunction();
    }

    function testFuzz_SetNumber(uint256 x) public {
        x = bound(x, 0, 1000);
        counter.setNumber(x);
        assertEq(counter.number(), x);
    }
}
```

## Essential Cheatcodes

```solidity
// Identity & ETH
address alice = makeAddr("alice");          // Create labeled address
deal(alice, 10 ether);                      // Give ETH
deal(address(token), alice, 1000e18);       // Give ERC20

// Impersonation
vm.prank(alice);                            // Next call as alice
vm.startPrank(alice);                       // All calls as alice
vm.stopPrank();

// Time & Block
vm.warp(block.timestamp + 1 days);          // Set timestamp
vm.roll(block.number + 100);                // Set block number

// Assertions
vm.expectRevert("Error message");           // Expect revert
vm.expectRevert(CustomError.selector);      // Custom error
vm.expectEmit(true, true, false, true);     // Expect event
emit Transfer(from, to, amount);            // Must match next emit

// Storage
vm.store(addr, slot, value);                // Write storage
vm.load(addr, slot);                        // Read storage
```

## Deploy Script

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.36;

import {Script, console} from "forge-std/Script.sol";
import {Counter} from "../src/Counter.sol";

contract Deploy is Script {
    function run() external {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerKey);
        Counter counter = new Counter();
        counter.setNumber(42);
        vm.stopBroadcast();

        console.log("Deployed to:", address(counter));
    }
}
```

## Modern Solidity Patterns (0.8.36)

```solidity
// Custom errors (gas efficient)
error InsufficientBalance(uint256 available, uint256 required);

// Transient storage (0.8.28+) - cheap reentrancy guard
bool transient locked;
modifier nonReentrant() {
    require(!locked, "Reentrancy");
    locked = true;
    _;
    locked = false;
}

// Immutable variables (cheap reads)
address public immutable owner;

// Named mapping parameters
mapping(address user => uint256 balance) public balances;

// require with custom error (0.8.26+)
require(amount <= balance, InsufficientBalance(balance, amount));

// EIP-7939 CLZ (count-leading-zeros) — Osaka/Fusaka EVM, available in Yul.
// Useful for cheap log2 / bit-length math in hot paths.
function bitLength(uint256 x) internal pure returns (uint256 n) {
    assembly ("memory-safe") { n := sub(256, clz(x)) }
}

// erc7201 builtin (0.8.35+) — base slot of an ERC-7201 namespaced storage layout,
// computed at compile time. Replaces hand-rolled keccak(keccak(id)-1) & ~0xff.
bytes32 constant STORAGE_SLOT = erc7201("example.main");
```

## Configuration (foundry.toml)

```toml
[profile.default]
src = "src"
out = "out"
libs = ["lib"]
solc = "0.8.36"
optimizer = true
optimizer_runs = 200
evm_version = "osaka"           # 0.8.36 also supports "amsterdam" (newest); drop to "prague"/"cancun" for chains not yet on Fusaka

fuzz.runs = 256
invariant.runs = 256
invariant.depth = 50

[lint]
lint_on_build = true                 # linter runs on every `forge build` (default)
severity = ["high", "med", "low"]    # [] = all buckets; also info/gas/code-size
exclude_lints = []                   # disable rules by ID, e.g. ["asm-keccak256"]
ignore = ["test/**", "script/**"]    # glob patterns to skip

[rpc_endpoints]
mainnet = "${MAINNET_RPC_URL}"
sepolia = "${SEPOLIA_RPC_URL}"

[etherscan]
mainnet = { key = "${ETHERSCAN_API_KEY}" }
sepolia = { key = "${ETHERSCAN_API_KEY}" }

[profile.ci]
fuzz.runs = 10000
invariant.runs = 1000
```

## References

For detailed guides, see:

- **Solidity 0.8.36 language reference (authoritative)**: See `references/solidity-0.8.36-language/` — the official Solidity 0.8.36 documentation (types, inline-assembly, yul, security-considerations, list-of-known-bugs, contracts, NatSpec, the-optimizer, and more). Read the relevant page when you need ground-truth language semantics, ABI rules, or to check a construct against the known-bugs list for the pinned compiler. Start at `references/solidity-0.8.36-language/INDEX.md`.
- **Full Foundry Book (vendored offline)**: See `references/foundry-book/` — a complete offline mirror of the official docs (`getfoundry.sh`), pinned to a commit. Every `forge`/`cast`/`anvil`/`chisel` subcommand reference (`pages/reference/`), all guides (`pages/guides/`, incl. the Foundry v1.0 migration guide), the full `foundry.toml` config reference (`pages/config/`), and code snippets (`snippets/`). Start at `references/foundry-book/INDEX.md`. This is the authoritative ground-truth for any Foundry command flag or behaviour — read the relevant page rather than guessing.
- **Linting (`forge lint`)**: See `references/linting.md` for the native Solidity linter — commands, `[lint]` config, severity buckets, inline `// forge-lint:` suppression, and the full rule catalogue (high/med/low/info/gas/code-size). Per-rule detail is in `references/foundry-book/pages/forge/linting/`.
- **Testing**: See `references/testing.md` for complete testing patterns (unit, fuzz, invariant, fork), all cheatcodes, and best practices
- **BTT (Branching Tree Technique) testing**: See `references/btt-testing.md` — structured, spec-first test design (`.tree` files → `bulloak scaffold`/`check` generates and verifies `.t.sol` skeletons), guard-first branch ordering, and naming conventions. Use for any function with more than ~2-3 branches; plain unit tests are fine below that.
- **forge-std API**: See `references/forge-std-api.md` for complete library reference (150+ functions)
- **Senior Solidity engineer agent prompt**: See `references/agent-prompt.md` — a drop-in system/role prompt for a coding agent: security-first workflow, where ground-truth lives in these refs, coding/testing standards, a pre-"done" security checklist, and a token-efficient-execution section (read narrow, scope test runs, delegate with pointers not pasted context, match report length to the ask). Seed an agent with this to work as a senior contract engineer grounded in this skill.
- **Runnable starter project (verified)**: See `templates/foundry-starter/` — a security-hardened Foundry project (custom errors, CEI, transient reentrancy guard) with unit + fuzz + invariant tests + deploy script + CI that **builds and passes `forge test`** on 0.8.36. `scripts/scaffold.sh <dir>` copies it. This is the copy-paste starting point.
- **Security patterns (vuln → detection → fix)**: See `references/security-patterns.md` — before/after pairs for the top bug classes (reentrancy, unchecked calls, weird-ERC20, oracle manipulation, rounding, signature replay, storage collision, …).
- **Audit mode**: See `references/audit-mode.md` — structured review workflow, per-function checklist, an Impact×Likelihood **severity rubric**, and a findings-report template (every Critical/High needs a reproducing PoC).
- **LLM footguns**: See `references/llm-footguns.md` — the Solidity/Foundry mistakes coding agents specifically make (hallucinated cheatcodes/opcodes, wrong `evm_version`, mock-only tests, CEI slips, unrun "passing" claims) with the correction for each. **Read before writing or reviewing.**
- **Decision trees**: See `references/decision-trees.md` — "which to use when" for test type, EVM version, reentrancy guard, proxy pattern, math lib, approval flow, deployment.
- **Gas cookbook**: See `references/gas-cookbook.md` — measure-first workflow (`--gas-report`, `forge snapshot --diff`) + a technique table with representative deltas + reference opcode costs.
- **Adjacent stacks**: See `references/adjacent-stacks.md` — AA (ERC-4337/7702), Yul/Huff hot-paths, upgradeability/storage-safety (ERC-7201), cross-chain — when to reach for each and the authoritative ref.
- **Automation playbook (the definition of done)**: See `references/automation.md` — the one-command quality gate `scripts/verify.sh` (fmt→build→lint→test→size→coverage, exits non-zero on failure — verified green on the starter), the **autonomous agent loop**, a **goal→command map**, advanced verification (coverage/mutation/symbolic-Halmos/property-Echidna·Medusa), pre-commit, and CI recipes. Start here for anything hands-free.
- **Master snippets (one-page copy-paste)**: See `FOUNDRY_MASTER_SNIPPETS.md` — bootstrap, canonical `foundry.toml`, deps (git + Soldeer), test/verify, deploy, cast/debug/chisel, quality/security — each linking the deep reference.
- **Helper scripts**: See `scripts/` — `verify.sh` (the gate / definition of done), `scaffold.sh` (copy the verified starter), `new-contract.sh <Name>` (scaffold one contract + test into an *existing* project, correctly ordered), `setup-foundry-pipeline.sh` (bootstrap `foundry.toml` + `test/{unit,fuzz,invariant,fork}` + pipeline runner + GitHub workflow into an existing project), `security-scan.sh` (Slither+Aderyn+4naly3er+`forge lint`), `gas-diff.sh` (`forge snapshot` before/after), `storage-check.sh` (`forge inspect storageLayout`), `abi-diff.sh <base> <head>` (breaking-ABI-change detector — builds two git refs in isolated worktrees and diffs every contract's ABI; verified against real breaking/non-breaking/build-failure cases), `gen-docs.sh` (`forge doc` + a NatSpec-completeness hint), `bundle.sh` (package the skill as a `.tar.gz` or self-extracting installer). The starter also ships a `Makefile` (`make build test fmt lint cov gas scan verify ci`), `slither.config.json`, `.editorconfig`, and a **runnable fork-test pattern** (`test/fork/ExternalIntegration.fork.t.sol` — skips gracefully without `--fork-url` so `forge test` stays green offline).
- **Deployment security**: See `references/deployment-security.md` — signing (hardware wallets `--ledger`/`--trezor`, encrypted keystores via `cast wallet import`+`--account`), CI secrets hygiene (never a plaintext key, scope CI deployer keys), and governing privileged operations (multisig + timelock, never a lone EOA `owner`), plus a post-deploy checklist. Every CLI flag cited is verified against the vendored Foundry book.
- **Evals**: See `evals/README.md` — a 5-task suite (build a vault, find & fix reentrancy, fuzz math, gas-optimize under invariants, audit → report) with objective acceptance criteria, graded by `evals/run-eval.sh <task> <submission-dir>`. Ships **verified fixtures** (`evals/fixtures/` — a self-contained Foundry project, `forge test` 4/4 passing): a real vulnerable/fixed contract pair for T2, and an audit target with two planted, test-proven issues for T5 (`T5_ANSWER_KEY.md`, grader-only).
- **Maintenance**: See `MAINTENANCE.md` — the re-vendor/version-bump checklist + "last verified" stamp that keeps the pinned toolchain and docs current. Run `scripts/self-test.sh` after any edit to the skill itself — it's the whole-skill integrity check (script syntax, the starter's quality gate, the eval fixtures, orphan/dead-link detection, stray-artifact cleanup) in one command; idempotent, self-cleaning.
- **Contract building style (order of layout)**: See `references/contract-style.md` — the canonical element order (SPDX→pragma→imports→interfaces→libraries→contracts; inside a contract: types→state→events→errors→modifiers→functions; functions: constructor→receive→fallback→external→public→internal→private with view/pure last), the signature keyword order, a full canonical template snippet, an ERC-7201 namespaced-storage snippet, and a **complete cross-reference to every 0.8.36 doc page** for each contract element.
- **Modern Solidity (0.8.36)**: See `references/solidity-modern.md` for the version-feature summary, modern syntax, and EVM-version (Osaka/Fusaka) guidance
- **Deployment**: See `references/deployment.md` for scripting, verification, and multi-chain deployment
- **Explorer verification troubleshooting**: See `references/explorer-verification.md` — multi-explorer verification (Etherscan V2 unified API, Sourcify, Blockscout), the bytecode-mismatch recovery sequence, extracting constructor args for factory-deployed contracts, and verifying proxy + implementation separately.
- **Configuration**: See `references/configuration.md` for all foundry.toml options
- **Gas Optimization**: See `references/gas-optimization.md` for storage packing, compiler settings, and profiling
- **Patterns**: See `references/patterns.md` for access control, reentrancy guards, factories, and common idioms
- **Security**: See `references/security.md` for vulnerabilities, defensive patterns, the 5-step audit-review workflow, weird/non-standard ERC-20 integration hazards, dependency/supply-chain scanning, and audit preparation
- **Verification case study (Headless)**: See `references/headless/` (start at `INDEX.md`) — a vendored AGPL-3.0 Foundry artifact where a six-tier automated verification stack (unit/fuzz/invariant/Slither/Halmos/mutation) passed a contract with a critical drain bug that a fresh adversarial review caught. Study it for the limits of automated verification and why invariant/symbolic proofs inherit the author's blind spots. ⚠️ Unaudited specimen — study, never deploy or reuse the code.
- **EIP / ERC standards**: https://eips.ethereum.org — the canonical registry for token/interface/storage/EVM standards (ERC-20/721/1155/165/4626, ERC-7201, ERC-1967/2535, EIP-1153/712/2930/4788/4844/7939, RIP-7212, ERC-4337, ERC-8117). Cite the EIP/ERC for normative interface & behaviour; `references/contract-style.md` maps the ones this skill touches to their pages.
- **Resources**: See `references/resources.md` for official docs, libraries, security tools, and learning paths
- **External references (bundled offline)**: See `references/external/` — local copies/digests of the Agent Skills spec, the weird-ERC-20 catalogue, the Snyk smart-contract-skills survey, and the Trail of Bits / SecSkills security-skill READMEs. Start at `references/external/INDEX.md`. Each carries its source URL + license.
- **External Foundry/Solidity skills (community, vendored for cross-reference)**: See `references/external-skills/` (start at `INDEX.md`) — other people's Foundry skills harvested via GitHub search: Sablier's `foundry-testing` (invariant/formal-verification/gas-benchmark patterns), Towns' `foundry-testing`, hairyf's full `blockchain-skills` Foundry skill (granular per-feature references incl. its own `forge lint` take), and a REVM↔Foundry wei-by-wei comparison skill (relevant to REVM pre-flight). These are second opinions, **not** authoritative — where they conflict with this skill's pinned 0.8.36/osaka toolchain or the vendored Foundry book, our references win. Each entry carries source URL + pinned commit + license (one is no-license/attribution-only, one is BUSL-adjacent).
- **Debugging**: See `references/debugging.md` for traces, breakpoints, console.log, and the interactive debugger
- **Dependencies**: See `references/dependencies.md` for forge install, remappings, and Soldeer package manager
- **CI/CD**: See `references/cicd.md` for GitHub Actions workflows, caching, and gas tracking
- **Chisel**: See `references/chisel.md` for the interactive Solidity REPL
- **Cast Advanced**: See `references/cast-advanced.md` for decoding, encoding, wallet management, and batch operations
- **Anvil Advanced**: See `references/anvil-advanced.md` for impersonation, state manipulation, and mining modes
