# Gas cookbook — measure first, then optimize

Companion to `gas-optimization.md`. The rule: **never assert a gas number from memory —
measure it.** This is the workflow + a cookbook of techniques with representative
measured deltas (yours will differ by context — reproduce with the tools below).

## Measure-first workflow

```bash
forge test --gas-report              # per-function gas (mean/median/min/max)
forge snapshot                       # write .gas-snapshot for the whole suite
forge snapshot --diff                # diff current run vs committed snapshot
forge snapshot --check               # CI gate: fail if gas regressed
forge build --sizes                  # runtime bytecode size vs the 24_576-byte limit
scripts/gas-diff.sh                  # snapshot before/after a change (this skill)
```
Optimize only what a hot path + the report shows is expensive. Correctness and clarity
first; micro-gas tricks on cold paths are net-negative (they cost review time and bugs).

## Cookbook (representative deltas — reproduce with `--gas-report`)

| Technique | Why | Typical saving |
|---|---|---|
| **Custom errors** over revert strings | no string in bytecode/return | ~50–2000+ / revert & deploy |
| **`calldata`** over `memory` for read-only args | skips the memory copy | ~scales with arg size |
| **Cache storage in a local** (one SLOAD, reuse) | warm/cold SLOAD is 100/2100 | 100–2000 / avoided reload |
| **Pack storage** (fit `<32B` fields into one slot) | fewer cold SSTORE/SLOAD | 20000 / avoided new slot |
| **`immutable`/`constant`** over storage reads | inlined (3/0 gas vs 100+) | ~100 / read |
| **`unchecked { ++i; }`** in bounded loops | skips overflow check | ~30–80 / iteration |
| **Short-circuit cheap checks first** | avoid the expensive branch | avoids the costly op |
| **Transient storage** for tx-scoped flags (guards) | TSTORE/TLOAD = 100 vs 20000/2900 | large vs storage guard |
| **`mulDiv`/assembly for hot math** | fewer ops, full precision | context-dependent |
| **Minimal proxy (ERC-1167) clones** | tiny deploy per instance | ~big on deploy cost |
| **Bitmap for many booleans** | 1 slot for 256 flags | 20000 / avoided slot |
| **`public`/`external` library functions** for size-constrained contracts | `internal` calls get inlined into every caller's bytecode; `public`/`external` are called via `DELEGATECALL` instead — trades a little gas for meaningfully smaller contract size | helps hit the 24576-byte EIP-170 limit |
| **Transient storage beyond guards**: pack caller+id into one slot to pass callback context to a hook without a storage write; a "flash-loan-active" slot that must be zero at call end | TSTORE/TLOAD = 100 vs a real storage write | avoids a full SSTORE round-trip for tx-scoped state |

### Compact calldata (selector-less dispatch, L2-focused)

For L2s where calldata dominates cost, going beyond `calldata`-vs-`memory`: replace the
4-byte function selector with a 1-byte discriminator, pack addresses as exactly 20 bytes
(not ABI-padded to 32), and decode via a custom `fallback()` dispatcher with fixed
offsets. This is a genuine trust-boundary change, not just a gas trick — treat a compact
decoder that gains privileged authority as **its own audit scope**. Non-negotiable safety
rules: bounds-check every read before `calldataload`; reject trailing garbage unless the
format explicitly allows extensions; narrow addresses through `uint160` only after
validating field width; keep the standard ABI entry points for anything that needs
external composability (DEXes, wallets) — compact dispatch is for your own hot-path
callers only, not a public interface.

## Reference gas costs (post-Cancun; verify per fork)

| Op | Gas |
|---|---|
| SLOAD warm / cold | 100 / 2100 |
| SSTORE zero→nonzero | 20000 |
| SSTORE nonzero→nonzero | 2900 |
| SSTORE nonzero→zero | ~2900 + up to 4800 refund |
| TLOAD / TSTORE | 100 / 100 |
| memory / calldata word | 3 |
| CALL (base, + value stipend) | 2600+ |
| keccak256 (per word) | 6 + 30 base |

Storage dominates: **avoiding one cold SSTORE (20k) beats dozens of micro-optimizations.**
Attack storage layout and redundant writes before anything clever.

## Guardrails

- Commit `.gas-snapshot`; gate CI with `forge snapshot --check` so regressions are visible.
- A gas change that alters behaviour is a bug, not an optimization — the test suite must
  stay green and the invariants must still hold after every gas edit.
- Don't trade auditability for a few gas on a cold path. The audit costs more than the gas.
