# Contract verification troubleshooting

`deployment.md` covers the basic `forge verify-contract`/`--verify` flow. This is the
troubleshooting layer for when verification fails or needs multi-chain/explorer variants —
the actual friction points, not the happy path.

## Multi-explorer verification (not just Etherscan)

```bash
# Explicit verifier + a custom verifier URL (both flags are real Foundry options —
# see foundry-book/pages/reference/common/verifier-options.mdx)
forge verify-contract $ADDR src/Token.sol:Token --chain sepolia \
  --verifier etherscan --verifier-url "$VERIFIER_URL"

# Etherscan's unified V2 API covers every chain it supports with ONE API key —
# check Etherscan's current docs for the exact endpoint if this doesn't match:
#   --verifier-url "https://api.etherscan.io/v2/api?chainid=<CHAIN_ID>"

# Sourcify (no API key needed)
forge verify-contract $ADDR src/Token.sol:Token --chain sepolia --verifier sourcify

# Blockscout / Routescan-style explorers (often no *real* key required — pass a
# placeholder literal; confirm against the specific explorer's docs)
forge verify-contract $ADDR src/Token.sol:Token --chain $CHAIN \
  --verifier blockscout --verifier-url "https://<explorer-host>/api?" \
  --etherscan-api-key "verifyContract"
```
Note `--verifier`'s options are `etherscan`, `sourcify`, `blockscout` (Foundry's own
enum — confirm current options with `forge verify-contract --help`); for Blockscout,
the book's own guidance is to append `/api?` to the explorer's homepage URL.

## Bytecode mismatch ("already verified" / hash doesn't match)

The usual cause is a **build environment drift** between what actually got deployed and
what you're rebuilding now (a dependency updated, a different solc, a dirty working
tree). Recovery sequence:

```bash
# 1. Find the exact commit that produced the deployment
jq -r '.commit' broadcast/Deploy.s.sol/<chainid>/run-latest.json

# 2. Check it out (separate worktree if your working tree is dirty — see the git
#    safety notes in this session's instructions before any checkout that could
#    discard uncommitted work)
git checkout <that-commit>

# 3. Reinstall deps exactly (the usual culprit — lib/ or node_modules drift)
forge install   # or: rm -rf lib && forge install for a fully clean pull

# 4. Rebuild and diff the actual bytecode against what's on-chain
forge build
diff <(cast code $ADDR --rpc-url $RPC) \
     <(jq -r '.deployedBytecode.object' out/Token.sol/Token.json)
```
If they still don't match, check `optimizer`/`optimizer_runs`/`evm_version` in
`foundry.toml` weren't different at deploy time (compare against the deployment's
recorded metadata if you have it) — a solc/optimizer setting mismatch produces
different bytecode from identical source.

## Constructor args for factory-deployed contracts

When a contract was deployed via a factory (not a direct `CREATE`/`forge create`), the
constructor args aren't in the top-level broadcast transaction — they're embedded in the
factory call's `initCode`. To extract them: find the Solidity metadata hash marker in the
factory calldata (`64736f6c6343` + version bytes + `0033`) and take everything after it —
that tail is the ABI-encoded constructor arguments. Pass it to verification with
`--constructor-args <hex>` (or `--constructor-args-path` for a file).

## Verifying proxies

Verify the **implementation** and the **proxy** as two separate contracts:
```bash
forge verify-contract $IMPL_ADDR src/TokenV1.sol:TokenV1 --chain $CHAIN
forge verify-contract $PROXY_ADDR lib/openzeppelin-contracts/.../ERC1967Proxy.sol:ERC1967Proxy \
  --chain $CHAIN \
  --constructor-args $(cast abi-encode "constructor(address,bytes)" $IMPL_ADDR $INIT_CALLDATA)
```
`$INIT_CALLDATA` is the exact calldata passed to the proxy constructor for its
`initialize()` call — pull it from the broadcast JSON (`broadcast/.../run-latest.json`),
don't reconstruct it by hand (easy to get argument encoding subtly wrong).

## See also
`deployment.md` (the basic flow), `deployment-security.md` (signing/secrets for the
deploy itself), `scripts/abi-diff.sh` (confirm the verified ABI matches what you expect
across versions).
