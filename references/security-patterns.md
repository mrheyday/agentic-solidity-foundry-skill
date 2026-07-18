# Security patterns — vulnerability → detection → fix

Curated before/after pairs for the highest-frequency smart-contract bugs. For each:
what it is, how to spot it, and the fix. Pair with `security.md` (defensive patterns,
weird-ERC20, audit workflow) and `audit-mode.md` (review process + report template).

---

## 1. Reentrancy
**Spot:** state written *after* an external call / ETH send; missing guard.
```solidity
// ❌ interaction before effects — classic drain
function withdraw() external {
    uint256 bal = balanceOf[msg.sender];
    (bool ok,) = msg.sender.call{value: bal}("");   // callback re-enters here
    require(ok);
    balanceOf[msg.sender] = 0;                       // too late
}
// ✅ checks-effects-interactions + guard
function withdraw() external nonReentrant {
    uint256 bal = balanceOf[msg.sender];
    balanceOf[msg.sender] = 0;                       // effects first
    (bool ok,) = msg.sender.call{value: bal}("");    // interaction last
    require(ok, TransferFailed());
}
```
Also guard **read-only reentrancy** (view functions used by other protocols mid-callback).

## 2. Unchecked external-call return
**Spot:** `.call`/`.send`/transfer whose success is ignored.
```solidity
to.call{value: amount}("");            // ❌ ignores failure — funds "sent" but stuck
(bool ok,) = to.call{value: amount}(""); require(ok, TransferFailed());  // ✅
```

## 3. Non-standard ERC-20 (no-return / fee-on-transfer / rebasing)
**Spot:** `IERC20.transfer(...)` return trusted; amount assumed received.
```solidity
token.transferFrom(user, address(this), amt);   // ❌ USDT returns nothing → reverts or silently no-op
// ✅ use a safe wrapper (Solady/OZ SafeERC20)
using SafeTransferLib for address;
token.safeTransferFrom(user, address(this), amt);
// ✅ fee-on-transfer: credit the DELTA actually received
uint256 before = IERC20(token).balanceOf(address(this));
token.safeTransferFrom(user, address(this), amt);
uint256 received = IERC20(token).balanceOf(address(this)) - before;
```

## 4. Price-oracle manipulation (spot price / flash-loanable)
**Spot:** `getReserves()`/`slot0` spot price used for valuation.
```solidity
uint256 price = reserve1 * 1e18 / reserve0;   // ❌ one-block manipulable via flash loan
// ✅ Chainlink feed (check staleness + answer) or a TWAP
(, int256 answer,, uint256 updatedAt,) = feed.latestRoundData();
require(answer > 0 && block.timestamp - updatedAt < MAX_AGE, StaleOracle());
```

## 5. Rounding / precision (in attacker's favor)
**Spot:** division before multiplication; rounding direction not deliberate; ERC-4626 inflation.
```solidity
shares = assets / pricePerShare;            // ❌ truncation; first-depositor inflation attack
shares = assets.mulDiv(totalSupply, totalAssets);   // ✅ full-precision; round DOWN on deposit, UP on withdraw
// ✅ seed initial shares / virtual offset to block the inflation attack
```

## 6. Approval race / infinite approval
**Spot:** `approve(spender, X)` changed without zeroing; unlimited allowance to untrusted target.
```solidity
token.approve(spender, newAmount);          // ❌ front-runnable race (ERC-20 known issue)
// ✅ prefer Permit2 / increase-decrease, or set to 0 then to value; scope allowances tightly.
```

## 7. Signature replay
**Spot:** ECDSA verify without nonce, deadline, chainId, or contract address in the digest.
```solidity
bytes32 h = keccak256(abi.encode(to, amount));   // ❌ replayable across txs/chains/contracts
// ✅ EIP-712 domain (name,version,chainId,verifyingContract) + per-signer nonce + deadline
bytes32 digest = _hashTypedDataV4(keccak256(abi.encode(TYPEHASH, to, amount, nonces[signer]++, deadline)));
require(block.timestamp <= deadline, Expired());
require(ECDSA.recover(digest, sig) == signer, BadSig());
// ✅ also reject malleable sigs (s in lower half) — OZ/Solady ECDSA handle this.
```

## 8. `delegatecall` / proxy storage collision
**Spot:** implementation storage layout differs from proxy; unstructured slots overlap.
```solidity
// ✅ ERC-7201 namespaced storage (erc7201 builtin, 0.8.35+) — collision-resistant base slot
bytes32 constant SLOT = erc7201("myapp.vault");
// ✅ guard the implementation's initializer; disable initializers in the impl constructor.
```

## 9. `tx.origin` authentication
```solidity
require(tx.origin == owner);   // ❌ phishable via an intermediate contract
require(msg.sender == owner, NotOwner());   // ✅
```

## 10. Unbounded loop / gas-griefing DoS
**Spot:** loop over a user-growable array; push-payments to many recipients.
```solidity
for (uint256 i; i < recipients.length; ++i) recipients[i].call{value: amt}("");  // ❌ one revert bricks all
// ✅ pull-payment: record owed[recipient] += amt; each withdraws itself.
```

## 11. Missing access control / default visibility
**Spot:** privileged state-changer without a modifier; `initialize()` callable by anyone.
```solidity
function setOwner(address o) external { owner = o; }        // ❌ anyone
function setOwner(address o) external onlyOwner { owner = o; }  // ✅
```

## 12. Integer truncation on downcast
```solidity
uint128 x = uint128(bigUint256);            // ❌ silent truncation
x = SafeCastLib.toUint128(bigUint256);      // ✅ reverts on overflow
```

## 13. `block.timestamp` / `blockhash` as randomness
```solidity
uint256 r = uint256(keccak256(abi.encode(block.timestamp)));   // ❌ miner/validator-influenced
// ✅ use a VRF (Chainlink VRF) or commit-reveal.
```

## 14. `unchecked` on attacker-controlled values
```solidity
unchecked { balance -= amount; }   // ❌ underflow wraps to huge number
require(amount <= balance, Insufficient()); unchecked { balance -= amount; }   // ✅ bounded first
```

---

### Fast triage grep (with the scripts)
Run `scripts/security-scan.sh` (Slither + Aderyn + 4naly3er + `forge lint`) then read
this file for each class it flags. Detectors are recall-limited — the human review in
`audit-mode.md` is the net.
