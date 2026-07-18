#!/usr/bin/env bash
# Run available static analyzers over a Foundry project, then read
# references/security-patterns.md for each finding class. Missing tools are
# skipped with an install hint (detectors are recall aids, not truth — the
# manual pass in references/audit-mode.md is the real audit).
# Usage: security-scan.sh [project-dir]   (default: cwd)
set -uo pipefail

DIR="${1:-.}"
cd "$DIR" || { echo "no such dir: $DIR" >&2; exit 2; }
echo "== security scan: $(pwd) =="

run() { # name cmd... ; skip gracefully if the tool is absent
  local name="$1"; shift
  if command -v "$1" >/dev/null 2>&1; then
    echo; echo "--- $name ---"
    "$@" || echo "($name exited non-zero — review findings above)"
  else
    echo; echo "--- $name: NOT INSTALLED (skipped) ---"
    case "$name" in
      slither)  echo "  pip install slither-analyzer" ;;
      aderyn)   echo "  cargo install aderyn  (or: curl -L https://raw.githubusercontent.com/Cyfrin/aderyn/dev/cyfrinup/install | bash)" ;;
      4naly3er) echo "  npx @picodes/4naly3er  (or clone Picodes/4naly3er)" ;;
    esac
  fi
}

# forge's built-in linter always runs if forge is present
if command -v forge >/dev/null 2>&1; then
  echo; echo "--- forge lint ---"; forge lint || true
  echo; echo "--- forge build ---"; forge build || true
fi

run slither  slither . --exclude-dependencies
run aderyn    aderyn .
run 4naly3er  npx --yes @picodes/4naly3er .

echo
echo "== next: triage each finding against references/security-patterns.md,"
echo "   then do the manual + adversarial-PoC pass in references/audit-mode.md =="
