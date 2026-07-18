# Headless (HDLS) — vendored verification case study

A full offline copy of an AI-authored Foundry project kept here as a **security/verification
case study**, not as reusable contract code.

- **Source repo:** https://github.com/dreliq9/headless.git
- **Pinned commit:** `2b8798974c0719d7a4430c1b583bc21836fefa1e` (2026-05-20)
- **License:** **AGPL-3.0** — see `LICENSE` in this directory. Strong copyleft: if you reuse
  any of this source in a networked service, AGPL obligations attach. Prefer to learn the
  *lesson* from it rather than lift the code.

## ⚠️ Do not deploy

The upstream README is explicit: this contract is **unaudited, never deployed, and known to
have shipped a critical drain bug** (fixed only in upstream PR #1). It is a research artifact.
Never put real funds behind `Headless.sol`. Treat `src/` as a specimen to study, not a template.

## Why this is in the skill

This is the most concrete cautionary tale available for the skill's testing + security
guidance: a **six-tier automated verification stack rubber-stamped a trivially exploitable
contract**, and a separate adversarial review session caught the bug on the first pass.

The stack that *passed* while the bug was live:
1. 54 unit tests
2. 2 fuzz properties
3. 10 stateful invariants × 1.28M handler calls
4. Slither static analysis
5. 4 Halmos symbolic proofs
6. Mutation testing — 302/302 killable mutants caught

**The missed bug:** `redeem()` guarded only `balanceOf(sender) >= amount` and
`amount <= tokensSold`. Neither guard distinguished founder pre-mine tokens from
buyer-deposited tokens (both fungible ERC-20), so the founder could redeem buyer tokens
against buyer deposits and drain the curve.

**Structural reason every tier missed it:** the invariant handlers, fuzz seeds, and symbolic
proofs all encoded the *same wrong mental model* (founder-is-last-in-line was assumed, not
asserted). Automated verification confirms the properties you *state*; it cannot supply a
property you never thought to write. The independent adversarial reviewer, carrying no shared
state or assumptions, asked "what if the founder redeems?" — a question the original author's
whole tool-chain was blind to.

**Takeaway for using this skill:** automated verification (invariant/fuzz/symbolic/mutation)
is necessary but not sufficient. Pair it with a *fresh-eyes adversarial pass* that does not
share the author's assumptions — see the 5-step audit-review workflow in
`references/security.md`. When writing invariants, explicitly interrogate the properties you
are *not* asserting.

## Contents

- `src/Headless.sol` — the bonding-curve ERC-20 specimen (contains the historical bug class)
- `test/Headless.t.sol` — 54 unit tests + 2 fuzz properties
- `test/HeadlessInvariant.t.sol` — stateful invariant suite + handler (study how the handler's
  assumptions let the bug slip through)
- `test/HeadlessHalmos.t.sol` — Halmos symbolic-execution proofs
- `mutation_run.sh` — mutation-testing driver
- `github-workflows/workflows/verify.yml` — the CI that ran the full stack
- `PROMPTS.md` — the complete prompt timeline that produced the contract (a study in
  AI-directed contract development by a non-coder)
- `README.md` — the full narrative and the bug post-mortem
- `foundry.toml` / `foundry.lock` — project config (note: pins solc `0.8.24`, not this
  skill's `0.8.34` — the specimen is not on the skill's pinned toolchain)

## Not vendored

`lib/` git submodules (`forge-std`, `openzeppelin-contracts`) — separately licensed deps, not
part of the artifact. To build/run locally: clone upstream and `forge install`.
