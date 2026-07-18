# Foundry master snippets — one-page copy-paste index

The most-used commands and config in one place, pinned to Solidity 0.8.36 / Foundry latest.
For depth, follow the linked references. For a *runnable* project, use
`templates/foundry-starter/`; for the quality gate, `scripts/verify.sh`.

## 1. Bootstrap
```bash
forge init my-project && cd my-project
forge install foundry-rs/forge-std
forge install vectorized/solady
forge remappings > remappings.txt
forge build && forge test && forge fmt && forge lint src -D warnings
```

## 2. Canonical `foundry.toml`
```toml
[profile.default]
src = "src"; test = "test"; script = "script"; out = "out"; libs = ["lib"]
solc = "0.8.36"
evm_version = "osaka"          # transient→cancun+, clz→osaka, amsterdam only where activated. PIN it.
optimizer = true
optimizer_runs = 200
via_ir = false                 # enable for stack-too-deep / heavy optimization
extra_output = ["storageLayout"]   # for storage-check / upgrade safety
gas_reports = ["*"]

fuzz.runs = 256
fuzz.seed = "0x1234"           # reproducible fuzzing
invariant.runs = 256
invariant.depth = 50

[profile.ci]
fuzz.runs = 10000
invariant.runs = 1000
invariant.depth = 256

[lint]
lint_on_build = true

[rpc_endpoints]
mainnet  = "${MAINNET_RPC_URL}"
sepolia  = "${SEPOLIA_RPC_URL}"
arbitrum = "${ARBITRUM_RPC_URL}"

[etherscan]
mainnet = { key = "${ETHERSCAN_API_KEY}" }
```
Full option reference: `references/configuration.md`.

## 3. Dependencies
```bash
# git submodules (Foundry default)
forge install OpenZeppelin/openzeppelin-contracts@v5.1.0
forge install vectorized/solady
forge update && forge remove <dep>
forge remappings > remappings.txt

# Soldeer (package manager alternative)
forge soldeer init
forge soldeer install @openzeppelin-contracts~5.1.0
forge soldeer install forge-std~1.9.4
forge soldeer update
```
Remapping lines: `@openzeppelin/=lib/openzeppelin-contracts/contracts/` ·
`solady/=lib/solady/src/` · `forge-std/=lib/forge-std/src/`. Details: `references/dependencies.md`.

## 4. Test / verify
```bash
forge test -vvv
forge test --match-test test_X --match-contract Y -vvvv
FOUNDRY_PROFILE=ci forge test          # heavy fuzz/invariant
forge coverage --report summary
forge test --fork-url $ARBITRUM_RPC_URL --match-path 'test/fork/*' -vvv
scripts/verify.sh                       # the full gate (definition of done)
```
Patterns + cheatcodes: `references/testing.md`. Automation: `references/automation.md`.

## 5. Deploy / verify
```bash
forge script script/Deploy.s.sol --rpc-url $SEPOLIA_RPC_URL                    # dry run
forge script script/Deploy.s.sol --rpc-url $SEPOLIA_RPC_URL --broadcast --verify
forge verify-contract $ADDR src/Token.sol:Token --chain sepolia
forge create src/Token.sol:Token --rpc-url $RPC --private-key $KEY --broadcast
```
Deterministic (CREATE2/CREATE3), multisig, timelock: `references/deployment.md`.

## 6. Interact (cast) / debug / REPL
```bash
cast call  $C "balanceOf(address)(uint256)" $USER --rpc-url $RPC
cast send  $C "transfer(address,uint256)" $TO $AMT --private-key $KEY
cast sig "transfer(address,uint256)"; cast 4byte 0xa9059cbb
cast storage $C 0 --rpc-url $RPC
forge test --debug test_X            # interactive debugger
chisel                               # Solidity REPL
```
More: `references/cast-advanced.md`, `references/debugging.md`, `references/chisel.md`.

## 7. Quality & security
```bash
forge fmt --check && forge lint src -D warnings
forge snapshot --diff                 # gas delta
scripts/security-scan.sh              # slither + aderyn + 4naly3er + lint
scripts/storage-check.sh --all        # storage layout (upgrade safety)
```
Vuln→fix: `references/security-patterns.md`. Audit: `references/audit-mode.md`.
Contract layout & imports: `references/contract-style.md`. Footguns: `references/llm-footguns.md`.
