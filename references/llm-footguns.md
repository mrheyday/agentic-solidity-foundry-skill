# LLM footguns — the Solidity/Foundry mistakes agents make (and the fix)

Coding agents fail at Solidity in *predictable* ways. Read this before writing or
reviewing; each is a real, recurring failure with the correction. When unsure, verify
against `solidity-0.8.36-language/` and `foundry-book/` rather than pattern-matching
from memory.

## Language / semantics

- **Hallucinated cheatcodes / functions.** Inventing `vm.<x>` or stdlib helpers that
  don't exist. → Check `foundry-book/pages/reference/` and `forge-std-api.md`; if you
  can't cite it, it doesn't exist.
- **Hallucinated opcodes / EVM features on the wrong fork.** Using `clz`, `mcopy`,
  `tstore` without setting the matching `evm_version` (`clz`→osaka, `mcopy`/transient→cancun+,
  `amsterdam` only where activated). → Pin `evm_version` and confirm the target chain supports it.
- **Wrong/floating pragma.** `pragma solidity ^0.8.0;` on code using 0.8.26+ features
  (`require(cond, Err())`), or `>=0.7.0`. → Pin to `^0.8.36` (or the project's version);
  match the feature to its introduction version (`solidity-modern.md` table).
- **`abi.encodePacked` hash collisions.** Two dynamic args packed together
  (`abi.encodePacked(a, b)`) produce ambiguous preimages. → Use `abi.encode` for hashing
  multiple dynamic values.
- **Assuming checked math everywhere, then wrapping a hot loop in `unchecked` with
  user input.** → `unchecked` only for provably-bounded values, with a comment.
- **`public` when `external` + `calldata` is cheaper**, or `memory` where `calldata`
  works for read-only args. → Default read-only array/bytes args to `calldata`.
- **Forgetting storage vs memory reference semantics** (`Struct storage s = ...` mutates;
  `memory` copies). → Be explicit; mutating a `memory` copy silently does nothing.

## Security (the expensive ones)

- **Interaction-before-effects** despite "knowing" CEI. → State writes BEFORE every
  external call; add a guard. Re-read `security-patterns.md#1`.
- **Trusting `IERC20.transfer` return / assuming amount received.** → Safe-transfer lib;
  credit the balance delta for fee-on-transfer tokens.
- **Ignoring an external-call return** (`target.call(data);`). → `(bool ok,) = ...; require(ok, Err());`
- **Spot price / `getReserves` for valuation.** → Oracle with staleness check or TWAP.
- **ECDSA verify without domain/nonce/deadline** (replayable). → EIP-712 + nonce + deadline.
- **Missing initializer guard on upgradeable impls.** → `_disableInitializers()` in the
  impl constructor; ERC-7201 storage.

## Testing (where agents fake success)

- **Tests that can't fail** — asserting a mock returns what the mock was told to return,
  or `assertTrue(true)`. → Assert real state transitions against the contract under test.
- **No revert-path tests.** Every `require`/`revert` needs a `vm.expectRevert(Err.selector)`
  test. Match the *selector* (and args with `abi.encodeWithSelector`), not a string.
- **`expectRevert` swallowing the wrong revert** (guard fires before the intended check).
  → Assert the specific selector; verify which check trips.
- **Fuzz that asserts fixed outputs** instead of properties. → `bound` inputs, assert
  invariants (conservation, monotonicity), not exact numbers.
- **No invariant tests for stateful systems.** → Add a handler + `invariant_*` (see the
  starter). Solvency/accounting invariants catch what unit tests miss.
- **Claiming green without running.** → Always run `forge build && forge test` and show
  the output. Warnings in the output are findings, not noise.

## Foundry / tooling

- **Guessing a flag/config key.** → `foundry-book/pages/reference/` and `configuration.md`
  are authoritative; don't invent `foundry.toml` keys.
- **`spawn_blocking` vs async, or missing remappings** after adding a dep. → `forge remappings`;
  add the dep + remapping together.
- **Committing `out/`, `cache/`, `broadcast/`, or `.env`.** → `.gitignore` them.
- **Deploying/broadcasting without being asked**, or logging a private key. → Never
  `--broadcast` unprompted; never print/commit keys.

## Meta

- **Restructuring beyond the task** ("while I'm here…"). → Minimal change; match existing style.
- **Over-optimizing prematurely** (assembly for cold paths, unreadable micro-gas tricks).
  → Correctness and clarity first; optimize measured hot paths (`gas-cookbook.md`).
- **Confidently wrong on numbers/gas.** → Measure (`forge test --gas-report`, `forge snapshot`),
  don't assert gas costs from memory.
