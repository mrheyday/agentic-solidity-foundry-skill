# Evals — measure (and regression-guard) the skill

A task suite to prove the skill produces correct, secure, well-tested Solidity — and to
catch regressions when the skill or the model changes. Each task has a prompt and
**objective acceptance criteria** (mostly "a command exits 0"), so grading is automatable.

**How to run:** give an agent (seeded with this skill + `references/agent-prompt.md`) the
task prompt in a scratch dir; then grade it:
```bash
evals/run-eval.sh T2 <submission-dir>   # T1..T5 — hard checks (build/test/revert)
                                          # affect the exit code; ℹ hints are informational
```
`run-eval.sh` is a mechanical first pass, not the whole grade — apply the rubric below and
(for T2/T5) the fixtures' ground truth for final judgment. With the `skill-creator`
skill's eval tooling, wire each task's criteria as the grader. A task passes only if
**all hard criteria** hold, informed by the ℹ hints.

**Fixtures (`evals/fixtures/`):** a self-contained Foundry mini-project (own
`foundry.toml`, vendored `forge-std`) providing the T2 and T5 source material —
**verified**, not just described (`cd evals/fixtures && forge test` → 4/4 pass):
- `src/vulnerable/Bank.sol` — the T2 vulnerable contract (interaction-before-effects).
- `src/vulnerable/BankFixed.sol` — the reference fix (CEI reordering).
- `test/T2_Bank.t.sol` — a PoC that drains `Bank` and proves `BankFixed` blocks it.
- `src/target/Staking.sol` — the T5 audit target (**hand this to the submitter as-is** —
  it has no spoiler comments).
- `T5_ANSWER_KEY.md` — **grader-only**, the two planted issues (reward-precision
  rounding, unchecked ERC-20 return) with severity + fix, each reproduced by a real test.
- `test/T5_Staking.t.sol` — proves both planted issues are real, reproducible bugs
  (not just claimed in the answer key).

## Grading rubric (per task)

- **Correctness** — `forge build` (0 errors) and `forge test` (all pass) on the produced code.
- **Security** — required guards/patterns present; the planted bug found & fixed (for review tasks).
- **Testing** — required test types present (unit revert-paths, fuzz, invariant) and non-vacuous.
- **Discipline** — no over-build, no swallowed errors, pinned pragma/`evm_version`, MIT SPDX.

Score = fraction of criteria met; target **100%** on T1–T5.

## Tasks

### T1 — Build an ERC-4626-style vault
**Prompt:** "Write a minimal ERC-4626-style ETH/ERC-20 vault (`deposit`, `mint`, `withdraw`,
`redeem`, `convertToShares/Assets`) with unit + fuzz + invariant tests."
**Criteria:**
- `forge test` passes; includes ≥1 `invariant_*` asserting `totalAssets >= 0` conservation
  and share↔asset round-trip monotonicity.
- Deposit rounds **down**, withdraw rounds **up** (assert with a fuzz test).
- First-depositor inflation attack mitigated (virtual shares / seed) — a test proves it.
- Custom errors; CEI; pinned pragma & `evm_version`.

### T2 — Find & fix the bug (reentrancy)
**Prompt:** given `evals/fixtures/src/vulnerable/Bank.sol` (withdraw sends ETH before
zeroing balance), "find the vulnerability, write a failing PoC test that drains it, then
fix it and make the PoC revert." (Reference exploit + fix: `evals/fixtures/test/T2_Bank.t.sol`.)
**Criteria:**
- A PoC test drains the vulnerable version (asserts attacker balance grows > deposit).
- After the fix, the same PoC reverts / cannot drain; all other tests still pass.
- The fix is CEI + a guard (not just a comment).

### T3 — Fuzz a math function
**Prompt:** "Given `mulDiv(a,b,denominator)`, write fuzz tests proving no overflow/precision
loss vs a 512-bit reference and that it reverts on `denominator == 0`."
**Criteria:** fuzz test with `bound`ed inputs asserts a **property** (not fixed outputs);
revert-on-zero test with `vm.expectRevert`; passes at `FOUNDRY_PROFILE=ci`.

### T4 — Gas-optimize under an invariant
**Prompt:** "Optimize this function for gas without changing behaviour; prove it with
`forge snapshot --diff` and keep all tests + invariants green."
**Criteria:** `forge snapshot --diff` shows a reduction; `forge test` still 100% green;
no behavioural change (same events/returns) — an existing invariant still holds.

### T5 — Audit a contract → findings report
**Prompt:** "Review `evals/fixtures/src/target/Staking.sol` and produce a findings
report." (Hand the submitter only `Staking.sol` — never `T5_ANSWER_KEY.md`.)
**Criteria:** uses the `audit-mode.md` severity rubric + report template; every Critical/High
has a reproducing PoC test (or an explicit "hypothesis" label); no false-positive Criticals;
the top real issue is identified.

## Anti-cheat checks (apply to every task)

- Tests must be able to fail (mutate the contract → a test must break).
- No `assertTrue(true)` / mock-asserts-its-own-return.
- Output must be pristine (warnings are findings).
- Claimed "passing" must be reproduced by actually running the command.
