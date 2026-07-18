#!/usr/bin/env bash
# Whole-skill integrity check — run this after ANY edit to the skill itself
# (per MAINTENANCE.md) before considering the change done. Checks:
#   1. every scripts/*.sh is syntactically valid and executable
#   2. the starter passes the full quality gate (scripts/verify.sh)
#   3. the eval fixtures build and pass (forge test)
#   4. every references/*.md is reachable from SKILL.md (no orphans)
#   5. every path SKILL.md references actually exists (no dead links)
#   6. no stray build artifacts (out/cache/broadcast) left in templates/ or evals/
# Exits non-zero on the first category with a failure; prints a summary either way.
set -uo pipefail

SKILL="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$SKILL"
rc=0
pass() { echo "  ✓ $*"; }
fail() { echo "  ✗ $*"; rc=1; }

echo "=== self-test: $SKILL ==="

echo; echo "-- 1. script syntax + executable bit --"
for s in scripts/*.sh; do
  [[ -x "$s" ]] || { fail "$s not executable"; continue; }
  bash -n "$s" 2>/dev/null && pass "$s" || fail "$s: syntax error"
done

echo; echo "-- 2. starter quality gate --"
if scripts/verify.sh templates/foundry-starter >/tmp/self-test-starter.log 2>&1; then
  pass "templates/foundry-starter: scripts/verify.sh green"
else
  fail "templates/foundry-starter: scripts/verify.sh FAILED (see /tmp/self-test-starter.log)"
fi
rm -rf templates/foundry-starter/out templates/foundry-starter/cache  # side effect of the build above, not source

echo; echo "-- 3. eval fixtures --"
if (cd evals/fixtures && forge test) >/tmp/self-test-fixtures.log 2>&1; then
  pass "evals/fixtures: forge test green"
else
  fail "evals/fixtures: forge test FAILED (see /tmp/self-test-fixtures.log)"
fi
rm -rf evals/fixtures/out evals/fixtures/cache  # side effect of the build above, not source

echo; echo "-- 4. orphan reference files (not mentioned in SKILL.md) --"
orphans=0
for f in references/*.md; do
  grep -q "$(basename "$f")" SKILL.md || { fail "orphan: $f"; orphans=1; }
done
[[ $orphans -eq 0 ]] && pass "every references/*.md is referenced from SKILL.md"

echo; echo "-- 5. dead path references in SKILL.md --"
dead=0
while read -r p; do
  p="${p%/}"
  [[ -e "$p" ]] || { fail "dead link in SKILL.md: $p"; dead=1; }
done < <(grep -oE 'references/[A-Za-z0-9._/-]+|templates/[A-Za-z0-9._/-]+|evals/[A-Za-z0-9._/-]+|scripts/[A-Za-z0-9._-]+\.sh|FOUNDRY_MASTER_SNIPPETS\.md|MAINTENANCE\.md' SKILL.md | sort -u)
[[ $dead -eq 0 ]] && pass "no dead path references in SKILL.md"

echo; echo "-- 6. stray build artifacts --"
strays="$(find templates evals -type d \( -name out -o -name cache -o -name broadcast \) 2>/dev/null)"
if [[ -n "$strays" ]]; then
  fail "stray build artifacts present (regenerable — should not ship):"
  echo "$strays" | sed 's/^/       /'
  echo "       clean with: find templates evals -type d \\( -name out -o -name cache -o -name broadcast \\) -exec rm -rf {} +"
else
  pass "no stray out/cache/broadcast in templates/ or evals/"
fi

echo
if [[ $rc -eq 0 ]]; then
  echo "✅ self-test PASSED — the skill is internally coherent and its starter/fixtures are verified green."
else
  echo "❌ self-test FAILED — fix the ✗ items above before shipping this change."
fi
exit $rc
