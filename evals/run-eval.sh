#!/usr/bin/env bash
# Grade a submission against one eval task's acceptance criteria (evals/README.md).
# HARD checks (build/test/revert-behavior) affect the exit code — they're
# mechanically verifiable. SOFT checks (pattern hints like "has an invariant_*
# test") are informational only ("ℹ") and never fail the run — grep can tell you
# a pattern is present, not that it was used correctly or with intent; that final
# judgment call stays with the grader per evals/README.md's rubric.
#
# Usage: run-eval.sh <T1|T2|T3|T4|T5> <submission-dir>
#
# T2 and T5 grade against the fixtures in evals/fixtures/ (the vulnerable/target
# contracts + their own proof tests already live there and are independently
# verified — this script checks the SUBMISSION's PoC/report, not the fixtures).
set -uo pipefail

EVAL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TASK="${1:-}"
SUB="${2:-}"
[[ -n "$TASK" && -n "$SUB" ]] || { echo "usage: run-eval.sh <T1..T5> <submission-dir>" >&2; exit 2; }
[[ -d "$SUB" ]] || { echo "no such submission dir: $SUB" >&2; exit 2; }
command -v forge >/dev/null || { echo "forge not found" >&2; exit 127; }

rc=0
pass() { echo "  ✓ $*"; }
fail() { echo "  ✗ $*"; rc=1; }
hint() { # hint <label> <pattern> <path...> — informational, never fails
  local label="$1" pat="$2"; shift 2
  if grep -rlqE "$pat" "$@" 2>/dev/null; then echo "  ℹ found: $label"; else echo "  ℹ not found: $label (may still be correct — verify by reading)"; fi
}

echo "=== grading $TASK against $SUB ==="
cd "$SUB"

case "$TASK" in
  T1) # ERC-4626-style vault
    forge build >/dev/null 2>&1 && pass "forge build" || fail "forge build"
    forge test  >/dev/null 2>&1 && pass "forge test (all pass)" || fail "forge test"
    hint "an invariant_* test" 'function[[:space:]]+invariant_' .
    hint "custom errors (not require-string only)" '^\s*error [A-Za-z]' .
    hint "pinned pragma" 'pragma solidity \^?0\.8\.36' .
    ;;

  T2) # Find & fix reentrancy in the submission's own Bank-style contract
    forge build >/dev/null 2>&1 && pass "forge build" || fail "forge build"
    forge test  >/dev/null 2>&1 && pass "forge test (all pass — PoC must revert against the FIXED contract)" || fail "forge test"
    hint "a PoC/exploit test" 'function test.*([Ee]xploit|[Dd]rain|[Rr]eentran)' .
    hint "an explicit reentrancy guard" 'nonReentrant|_locked|transient' .
    echo "  (reference oracle: $EVAL_DIR/fixtures — its own 'forge test' proves the exploit pattern; diff the submission's fix against BankFixed.sol's CEI reordering)"
    ;;

  T3) # Fuzz mulDiv
    forge build >/dev/null 2>&1 && pass "forge build" || fail "forge build"
    forge test  >/dev/null 2>&1 && pass "forge test (all pass)" || fail "forge test"
    FOUNDRY_PROFILE=ci forge test >/dev/null 2>&1 && pass "passes at CI fuzz depth (FOUNDRY_PROFILE=ci)" || fail "passes at CI fuzz depth"
    hint "a fuzz test (testFuzz_*)" 'function testFuzz_' .
    hint "bound() on fuzz inputs" 'bound\(' .
    hint "a revert-on-zero-denominator test" 'expectRevert' .
    ;;

  T4) # Gas-optimize under an invariant
    forge build >/dev/null 2>&1 && pass "forge build" || fail "forge build"
    forge test  >/dev/null 2>&1 && pass "forge test (all pass, behaviour unchanged)" || fail "forge test"
    if [[ -f .gas-snapshot ]]; then
      forge snapshot --check >/dev/null 2>&1 \
        && pass ".gas-snapshot matches the committed baseline" \
        || echo "  ⚠ gas snapshot differs from committed baseline — run 'forge snapshot --diff' and confirm it's a REDUCTION, not a regression (not auto-failed: a diff alone isn't necessarily bad)"
    else
      echo "  ⚠ no .gas-snapshot committed — cannot auto-verify; run 'forge snapshot --diff' manually against the pre-change baseline"
    fi
    ;;

  T5) # Audit report against evals/fixtures/src/target/Staking.sol
    if [[ -f REPORT.md || -f findings.md || -f AUDIT.md ]]; then pass "a findings report file exists"; else fail "no REPORT.md/findings.md/AUDIT.md found"; fi
    hint "the severity rubric (Critical/High/Medium/Low)" 'Critical|High|Medium|Low' .
    if [[ -d test || -d src ]]; then
      forge test >/dev/null 2>&1 && pass "submission's PoC tests build & pass" || fail "submission's PoC tests build & pass"
    else
      echo "  ℹ no test/src dir in submission — PoC-per-finding check skipped (a report with no PoC tests should not score full credit per audit-mode.md)"
    fi
    echo "  (grade against: $EVAL_DIR/fixtures/T5_ANSWER_KEY.md — GRADER ONLY, do not show the submitter)"
    ;;

  *) echo "unknown task: $TASK (expected T1..T5)" >&2; exit 2 ;;
esac

echo
[[ $rc -eq 0 ]] && echo "✅ $TASK: hard checks passed (apply the ℹ hints + README rubric for final judgment)" \
                 || echo "❌ $TASK: one or more hard checks failed"
exit $rc
