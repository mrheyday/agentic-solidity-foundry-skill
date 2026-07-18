#!/usr/bin/env bash
# The one-command quality gate — an agent's "definition of done" for a Foundry
# project. Runs the full pipeline and EXITS NON-ZERO on the first failure, so it
# can gate CI, pre-commit, or an autonomous agent loop. Read the failing stage's
# output; don't claim done until this is green.
#
# Usage: verify.sh [project-dir]
#   FOUNDRY_PROFILE=ci verify.sh        # heavy fuzz/invariant
#   COVERAGE_MIN=90    verify.sh        # enforce line coverage >= N%  (slower)
#   RUN_SLITHER=1      verify.sh        # also run static analysis (if installed)
#   LINT_PATHS="src"   verify.sh        # what to lint (default: src)
set -uo pipefail

DIR="${1:-.}"
cd "$DIR" || { echo "no such dir: $DIR" >&2; exit 2; }
command -v forge >/dev/null || { echo "forge not found (install Foundry)" >&2; exit 127; }

LINT_PATHS="${LINT_PATHS:-src}"
SIZE_LIMIT=24576   # EIP-170 runtime bytecode limit
rc=0
stage() { printf '\n=== %s ===\n' "$*"; }
step()  { local name="$1"; shift; stage "$name"; if "$@"; then echo "  ✓ $name"; else echo "  ✗ $name FAILED"; rc=1; fi; }

step "fmt --check"      forge fmt --check
step "build"            forge build
step "lint (${LINT_PATHS})" forge lint $LINT_PATHS
step "test"             forge test -vvv

# Contract-size gate: runtime <= EIP-170 (24576), initcode <= EIP-3860 (49152).
# `forge build --sizes` columns: | Contract | Runtime | Initcode | RuntimeMargin | InitcodeMargin |
stage "size check (runtime<=${SIZE_LIMIT}, initcode<=49152)"
if forge build --sizes 2>/dev/null | awk -F'|' '
    NF>=6 && $3 ~ /[0-9]/ {
        rt=$3; ic=$4; gsub(/[, ]/,"",rt); gsub(/[, ]/,"",ic); name=$2; gsub(/ /,"",name);
        if (rt+0 > 24576) { printf "  ✗ %s runtime %d > 24576\n", name, rt+0; bad=1 }
        if (ic+0 > 49152) { printf "  ✗ %s initcode %d > 49152\n", name, ic+0; bad=1 }
    } END { exit bad }'; then echo "  ✓ all contracts within size limits"; else echo "  ✗ a contract exceeds a size limit"; rc=1; fi

# Optional coverage gate.
if [[ -n "${COVERAGE_MIN:-}" ]]; then
    stage "coverage >= ${COVERAGE_MIN}%"
    cov="$(forge coverage --report summary 2>/dev/null | awk '/^\| *Total/ {gsub(/%/,""); print $4; exit}')"
    if [[ -n "$cov" ]] && awk -v c="$cov" -v m="$COVERAGE_MIN" 'BEGIN{exit !(c+0 >= m+0)}'; then
        echo "  ✓ coverage ${cov}% >= ${COVERAGE_MIN}%"
    else
        echo "  ✗ coverage ${cov:-unknown}% < ${COVERAGE_MIN}%"; rc=1
    fi
fi

# Optional static analysis (recall aid — triage vs references/security-patterns.md).
if [[ "${RUN_SLITHER:-0}" == "1" ]] && command -v slither >/dev/null 2>&1; then
    stage "slither"; slither . --exclude-dependencies || { echo "  ⚠ slither findings — triage them"; }
fi

stage "RESULT"
if [[ $rc -eq 0 ]]; then echo "  ✅ ALL GATES PASSED"; else echo "  ❌ ONE OR MORE GATES FAILED"; fi
exit $rc
