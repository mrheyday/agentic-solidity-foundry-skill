# Decision trees — which to use when

Fast, opinionated defaults to kill guesswork. When a choice rests on a spec detail,
verify against `solidity-0.8.36-language/` or `foundry-book/`.

## Which test type?
```
Pure function / one call path?           → unit test (+ revert-path test per require)
Arithmetic / accounting / encoding?      → + fuzz (bound inputs, assert a property)
Stateful system with invariants?         → + invariant test (handler + invariant_*)
Integrates a deployed protocol/token?    → + fork test (--fork-url), pin block
Core money invariant, must be near-proof? → + Halmos symbolic / Echidna|Medusa property fuzz
```
Default for any non-trivial contract: **unit + fuzz + at least one invariant.**

## Which EVM version (`evm_version`)?
```
Need clz / EIP-7939?                      → osaka   (Fusaka)
Need transient storage / mcopy / blob?    → cancun+ (transient, MCOPY, BLOBHASH)
Chain on the newest fork you control?     → amsterdam (ONLY where activated)
Targeting an older/L2 chain?              → match the chain (prague/cancun/shanghai)
```
Always **pin it** in `foundry.toml`; never rely on the compiler default.

## Which reentrancy guard?
```
Single contract, cheap, composable?       → transient guard (bool transient, cancun+)
Pre-cancun target?                         → storage guard (OZ ReentrancyGuard)
Cross-function / read-only reentrancy risk?→ guard the views too / status enum
Best defense regardless?                   → checks-effects-interactions FIRST (guard is backup)
```

## Which proxy / upgradeability?
```
No upgrades needed?                        → immutable contract (safest)
Upgradeable, single logic?                 → UUPS (impl holds upgrade auth; _disableInitializers)
Upgradeable, many instances?               → Beacon
Many facets / >24KB?                        → Diamond (ERC-2535)
Storage for any of the above?              → ERC-7201 namespaced (erc7201 builtin)
Just cheap clones of fixed logic?          → Minimal proxy (ERC-1167) / CREATE2 clone
```

## Which math?
```
Full-precision a*b/c?                       → mulDiv (Solady/OZ) — never divide-then-multiply
Fixed-point (WAD/RAY)?                       → Solady FixedPointMathLib / PRBMath
Downcast uint256→uintN?                      → SafeCastLib (reverts on overflow)
Bit ops / log2 / bit-length?                 → Solady LibBit (clz on osaka)
Share/asset conversion (vault)?              → round DOWN on mint/deposit, UP on withdraw; seed initial shares
```

## Which token-approval flow?
```
Untrusted spender?                           → scope allowance to exact amount; reset to 0 first
Repeated pulls / better UX?                  → Permit2 (signature-based)
ERC-20 with permit?                          → EIP-2612 permit() (no separate approve tx)
```

## Which deployment?
```
One-off?                                     → forge create / forge script --broadcast
Deterministic address across chains?         → CREATE2 (salt) or CREATE3 (address independent of initcode)
Needs verification?                          → add --verify (Etherscan/Sourcify)
Privileged?                                  → deploy behind a multisig (Safe) + timelock
```

## Error handling
```
Revert with context?                         → custom error (revert Err(args))
Guard a precondition?                         → require(cond, Err(args))   (0.8.26+)
Recoverable external failure?                 → try/catch (external calls / new)
Never                                         → revert strings (gas), silent failure, empty catch
```
