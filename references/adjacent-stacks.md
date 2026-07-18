# Adjacent stacks — AA, Yul/Huff, upgradeability, cross-chain

Pointers for the ecosystems around core Solidity that this skill's contracts and
libraries touch. Each notes when to reach for it and the authoritative reference.

## Account abstraction (ERC-4337 / EIP-7702)
- **ERC-4337** (smart-contract wallets via a separate mempool + `EntryPoint`): use when
  you need gas sponsorship (paymasters), batching, session keys, custom validation.
  Spec: https://eips.ethereum.org/EIPS/eip-4337. Reference impl: `eth-infinitism/account-abstraction`.
  Key surface: `validateUserOp` (no reverts leaking, respect the storage-access rules),
  paymaster `validatePaymasterUserOp`, the `EntryPoint` is trusted.
- **EIP-7702** (set-code for EOAs): an EOA delegates to contract code for a tx. Use for
  "upgrade an EOA to a smart account" UX. Spec: https://eips.ethereum.org/EIPS/eip-7702.
  Prague+. Watch storage collisions across delegated implementations — use ERC-7201.

## Yul / inline assembly / Huff (hot paths only)
- **Inline assembly** (`assembly ("memory-safe")`): reach for it only in measured hot
  paths — bit tricks, tight loops, calldata parsing. Ground truth: `solidity-0.8.36-language/assembly.rst`
  + `yul.rst` (opcodes incl. `clz`, `mcopy`, `tload`/`tstore`). Preserve the free-memory
  pointer; declare `memory-safe` only when it truly is; mind dirty-bit cleanup
  (`internals/variable_cleanup.rst`).
- **Standalone Yul** (`solc --strict-assembly`): whole objects in Yul; rare outside libraries.
- **Huff** (https://docs.huff.sh): hand-written EVM for maximum control (e.g. the tightest
  possible clones/routers). Only when Yul isn't low-level enough and the gas win is proven
  and tested against a Solidity reference (differential test).

## Upgradeability & storage safety
- **Patterns:** UUPS (default), Beacon (many instances), Diamond/ERC-2535 (many facets / size).
  Decision table in `decision-trees.md`.
- **Storage:** ERC-7201 namespaced layout via the `erc7201` builtin (0.8.35+) — see
  `solidity-0.8.36-language/contracts/custom-storage-layout.rst`. In the impl constructor
  call `_disableInitializers()`; guard `initialize()`.
- **Tooling:** `forge inspect <C> storageLayout` (diff across versions — see
  `scripts/storage-check.sh`); OpenZeppelin Upgrades plugin for layout-compat validation.
- **Rule:** never reorder/insert/resize existing storage slots across an upgrade.

**When proxy upgrades aren't the right tool** — for a breaking redesign (not a compatible
storage-preserving upgrade), three non-proxy migration patterns, roughly in order of
user-friction:
- **Parallel deployment:** old and new contracts coexist; users migrate at their own
  pace; the frontend routes by ID range or a per-user migration flag. Lowest risk,
  slowest full migration.
- **Wrapper/adapter:** the new contract's interface delegates calls it can satisfy to the
  old contract; new-only functions simply aren't available on old state. Good for a
  transition period without forcing every user to act.
- **Migration function on the new contract:** the new contract reads/pulls state from V1
  itself (e.g. `ownerOf` check → withdraw the V1 position → cancel it → recreate on V2)
  and is opt-in per user. Pair with a test asserting old (unmigrated) state keeps
  working correctly throughout, not just that migration succeeds — check `scripts/abi-diff.sh`
  against V1 to make the exact interface delta explicit before choosing a pattern.

## Cross-chain / messaging
- **Bridges & messaging:** LayerZero, Chainlink CCIP, Hyperlane, Wormhole, Axelar. Use when
  a contract must act on multiple chains. Treat the messaging layer as **untrusted input**:
  validate source chain + sender, enforce replay protection (nonces), and assume messages
  can arrive out of order or be re-delivered.
- **Deterministic multi-chain addresses:** CREATE2 (address depends on initcode) or CREATE3
  (address independent of initcode — same address across chains regardless of constructor
  args). See `decision-trees.md#which-deployment`.
- **Do not** assume `block.chainid`, gas semantics, or precompile availability are identical
  across chains — pin `evm_version` per chain and fork-test each target.

## When NOT to reach here
Most contracts need none of this. Default to a plain, immutable, well-tested Solidity
contract (the starter). Add an adjacent stack only when a concrete requirement forces it —
each one enlarges the trust surface and the audit scope.
