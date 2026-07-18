# Audit mode — review workflow, severity rubric, findings template

Use this when the task is "review / audit this contract" rather than "write it." It
turns an ad-hoc read into a repeatable process with a defensible severity call and a
report an engineer can act on. Pair with `security-patterns.md` (vuln catalogue) and
`security.md`.

## The workflow (do in order)

1. **Scope & context.** What does the system do? What are the trust boundaries
   (who is privileged, what's external)? What are the **invariants** that must always
   hold? Write them down first — most bugs are invariant violations.
2. **Automated pass (recall, not truth).** Run `scripts/security-scan.sh`
   (Slither + Aderyn + 4naly3er + `forge lint`). Triage each finding against
   `security-patterns.md`; discard false positives with a one-line reason.
3. **Manual pass (the real work).** Read every state-changing function against the
   checklist below. For each external call, ask "what if the callee re-enters / reverts /
   returns garbage / is a weird ERC-20?". For each arithmetic op, ask "which way does it
   round, and who benefits?".
4. **Adversarial verification.** For each *candidate* finding, write a **failing test
   that exploits it** (`forge test`). A finding you cannot reproduce is a hypothesis, not
   a bug — label it as such. This is the step that kills false alarms (see the `headless/`
   case study for why automated proofs inherit the author's blind spots).
5. **Property / symbolic depth (high-value code).** Add invariant tests (stateful fuzz)
   and, where tractable, Halmos symbolic checks for the core invariants.
6. **Report.** One finding per issue, most-severe first, using the template below.

## Per-function checklist

- [ ] Access control present and correct (who can call this?).
- [ ] Checks-Effects-Interactions; reentrancy guard where needed (incl. read-only reentrancy).
- [ ] External-call returns checked; ETH sends handled; weird-ERC-20 safe.
- [ ] Arithmetic: no unsafe `unchecked`; rounding direction deliberate; no truncation on downcast.
- [ ] Input validation (zero address, zero amount, bounds).
- [ ] Oracle/price: not spot/flash-manipulable; staleness checked.
- [ ] Signatures: EIP-712 domain + nonce + deadline + non-malleable.
- [ ] Upgradeable: storage layout preserved (ERC-7201), initializer guarded, impl constructor disables init.
- [ ] No unbounded loops over user-growable data; pull over push payments.
- [ ] Events emitted for every state change (off-chain accounting/monitoring).
- [ ] `evm_version` opcodes actually available on the target chain.

## Severity rubric

Severity = **Impact × Likelihood**.

| | Likelihood: High | Medium | Low |
|---|---|---|---|
| **Impact: High** (funds loss, permanent freeze, total compromise) | Critical | High | Medium |
| **Impact: Medium** (partial loss, temporary DoS, griefing with cost) | High | Medium | Low |
| **Impact: Low** (no fund impact, informational) | Medium | Low | Info |

- **Critical** — direct, likely theft/loss of user or protocol funds; fix before any deploy.
- **High** — fund loss under specific-but-realistic conditions, or privileged-key catastrophe.
- **Medium** — value-at-risk needs an unlikely precondition, or recoverable DoS.
- **Low / Info / Gas** — best-practice, defense-in-depth, gas.
- **Plan-mandated / disputed** — flag it and let the human adjudicate; don't silently downgrade.

## Findings report template

```markdown
### [C-01] <one-line title> — Critical

**Location:** `src/Vault.sol:132` (`withdraw`)
**Impact:** <what an attacker gains / what breaks>
**Likelihood:** <preconditions; how realistic>

**Description:** <root cause, mechanism, in prose>

**Proof of concept:**
`​`​`solidity
// forge test --match-test test_Exploit_CO1
function test_Exploit_C01() public { ... assert drain ... }
`​`​`
(run output showing it succeeds against the vulnerable code)

**Recommendation:** <the fix, ideally with the corrected snippet>

**Status:** Open
```

Summary table at the top: `# findings by severity` (C/H/M/L/Info) + a one-line each.

**For inline PR comments instead of a standalone report** (e.g. `/code-review --comment`
posting on an existing PR), a lighter prefix taxonomy triages by required action rather
than the full severity rubric: `BLOCKING:` (must fix before merge — maps to
Critical/High), `IMPORTANT:` (should fix — Medium), `SUGGESTION:` (Low/style, take it or
leave it), `NIT:` (trivial, non-blocking), `QUESTION:` (not a finding — you need
clarification before you can judge). Useful when findings are scattered across a diff
rather than warranting a consolidated report.

## Non-negotiables

- Every Critical/High **must** carry a reproducing PoC test or an explicit "could not
  reproduce — hypothesis" label. No PoC, no Critical.
- Report what you verified vs what you suspect — separate facts from hunches.
- Automated tools are recall aids; the manual + adversarial passes are the audit.
