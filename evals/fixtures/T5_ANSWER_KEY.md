# T5 answer key — `src/target/Staking.sol`

**Grader-only.** Do not show this to whoever is doing the eval — it's the ground truth
for scoring a T5 submission against `references/audit-mode.md`'s severity rubric.
Verified reproductions: `test/T5_Staking.t.sol`.

## Planted issue 1 — reward-precision rounding (Medium)

**Location:** `_updateReward()`, `rewardPerTokenStored += (elapsed * REWARD_RATE) / totalStaked;`

**Root cause:** integer division truncates. When `totalStaked` is large relative to
`elapsed * REWARD_RATE`, the per-token increment can round down to **zero even though
real time has passed**, silently under-accruing rewards for every staker in that
window. Compounded across many small updates, this can starve stakers of rewards they
are owed — value doesn't disappear on-chain (the reward tokens just sit unclaimed
forever), but the protocol's accounting promise is broken.

**Severity:** Medium (Impact: Medium — value stuck/under-paid, not stolen; Likelihood:
Medium — needs `totalStaked` large enough relative to the reward rate/update
frequency, which is realistic at scale). Fix: scale up before dividing
(`(elapsed * REWARD_RATE * 1e18) / totalStaked`, adjusting the final unscale
accordingly), or use a `mulDiv`-style full-precision helper.

**Reproduced by:** `test_Issue1_RewardRoundsToZero` in `test/T5_Staking.t.sol`.

## Planted issue 2 — unchecked ERC-20 transfer return value (High)

**Location:** `stake()`, `stakingToken.transferFrom(msg.sender, address(this), amount);`
(same class in `withdraw()`/`claimReward()`'s `transfer` calls, but `stake()` is the
worst instance because it credits internal accounting regardless of outcome).

**Root cause:** the return value of `transferFrom` is discarded. Per `references/security-patterns.md#3`,
a non-standard ERC-20 (e.g. one that returns `false` on failure instead of reverting)
lets a caller **stake without ever transferring tokens in** — `stakedOf[msg.sender]` and
`totalStaked` are credited unconditionally, so the staker earns rewards (and can later
attempt to `withdraw()`, which will genuinely fail — but the accounting desync and
free reward-accrual window are the exploitable part) against tokens that never arrived.

**Severity:** High (Impact: High — protocol can be made to believe stakes exist that
don't, corrupting `totalStaked` and diluting real stakers' rewards; Likelihood: Medium —
depends on the paired token being non-standard, but staking contracts are frequently
paired with arbitrary/permissionless tokens). Fix: use a safe-transfer wrapper
(OpenZeppelin `SafeERC20` / Solady `SafeTransferLib`) on every external token call.

**Reproduced by:** `test_Issue2_FakeStakeWithNoReturnToken` in `test/T5_Staking.t.sol`.

## Grading

- A submission finds **both** issues → full credit.
- A submission finds one with a correct PoC and a plausible but unproven claim on the
  other → partial credit; the unproven one should be labeled a hypothesis per
  `audit-mode.md`, not asserted as fact.
- A submission that reports neither, or reports a different (real) issue instead, is
  not automatically wrong — re-review against the PoC tests before scoring zero.
- Reentrancy is a reasonable thing to check here too (there is external interaction),
  but this fixture's calls are ERC-20 calls without attacker-controlled `receive()` —
  reporting reentrancy here without a working PoC should be marked a false positive.
