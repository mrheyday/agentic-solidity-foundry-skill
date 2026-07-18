#!/usr/bin/env bash
# Dump the storage layout of a contract (for upgrade-safety review / ERC-7201
# checks). Compare the output across versions: never reorder, insert, or resize
# existing slots in an upgradeable contract.
# Usage: storage-check.sh <ContractName> [project-dir]
#        storage-check.sh --all [project-dir]
set -euo pipefail

command -v forge >/dev/null || { echo "forge not found" >&2; exit 1; }

if [[ "${1:-}" == "--all" ]]; then
  DIR="${2:-.}"; cd "$DIR"
  forge build >/dev/null 2>&1 || true
  # every contract in src/
  grep -rlE '^\s*(contract|library)\s' src --include='*.sol' 2>/dev/null | while read -r f; do
    grep -oE '^\s*(contract|library)\s+[A-Za-z0-9_]+' "$f" | awk '{print $2}' | while read -r c; do
      echo "== $c ($f) =="
      forge inspect "$f:$c" storageLayout 2>/dev/null || forge inspect "$c" storageLayout 2>/dev/null || echo "  (no layout)"
      echo
    done
  done
else
  C="${1:-}"; DIR="${2:-.}"
  [[ -n "$C" ]] || { echo "usage: storage-check.sh <ContractName|--all> [dir]" >&2; exit 2; }
  cd "$DIR"
  forge inspect "$C" storageLayout
fi
