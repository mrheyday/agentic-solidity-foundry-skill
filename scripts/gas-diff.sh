#!/usr/bin/env bash
# Show the gas impact of your uncommitted changes: snapshot the working tree,
# stash it, snapshot the baseline, restore, and diff. Run inside a Foundry
# project. Requires a clean-ish git tree for the stash step.
# Usage: gas-diff.sh [project-dir]
set -euo pipefail

DIR="${1:-.}"
cd "$DIR"
command -v forge >/dev/null || { echo "forge not found" >&2; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "== snapshotting current (changed) tree =="
forge snapshot --snap "$TMP/after.snap" >/dev/null

if git rev-parse --git-dir >/dev/null 2>&1 && ! git diff --quiet; then
  STASH="gas-diff-$$"
  git stash push -u -m "$STASH" >/dev/null
  SHA="$(git stash list --format='%H %gs' | grep "$STASH" | head -1 | cut -d' ' -f1)"
  echo "== snapshotting baseline (HEAD) =="
  forge snapshot --snap "$TMP/before.snap" >/dev/null
  git stash apply "$SHA" >/dev/null
  git stash drop "$(git stash list | grep "$STASH" | head -1 | cut -d: -f1)" >/dev/null 2>&1 || true
  echo; echo "== gas diff (baseline -> changed) =="
  forge snapshot --diff "$TMP/before.snap" || true
else
  echo "(no uncommitted changes / not a git repo — showing absolute snapshot)"
  cat "$TMP/after.snap"
fi
