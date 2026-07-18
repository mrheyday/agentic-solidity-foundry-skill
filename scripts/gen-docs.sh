#!/usr/bin/env bash
# Generate NatSpec documentation (`forge doc`) and flag public/external functions
# missing NatSpec — a docs site is only as good as its coverage.
# Usage: gen-docs.sh [project-dir] [out-dir]   (out-dir default: docs)
set -uo pipefail

DIR="${1:-.}"
OUT="${2:-docs}"
cd "$DIR" || { echo "no such dir: $DIR" >&2; exit 2; }
command -v forge >/dev/null || { echo "forge not found" >&2; exit 127; }

echo "== forge doc -o $OUT =="
forge doc -o "$OUT" && echo "  ✓ generated $OUT/ (a ready-to-use vocs site scaffold)"

echo
echo "== NatSpec completeness (heuristic — src/ only) =="
missing=0
while IFS= read -r file; do
  awk -v f="$file" '
    /^\s*(function|event|error)\s+[A-Za-z_]/ && $0 !~ /internal|private/ {
      # look back a few lines for a /// or /** doc comment immediately above
      if (prev !~ /\*\/|^\s*\/\/\// ) { print f":" NR": " $0; bad=1 }
    }
    { prev = $0 }
    END { exit bad }
  ' "$file" || missing=1
done < <(find src -name '*.sol' 2>/dev/null)

if [[ $missing -eq 1 ]]; then
  echo "  ⚠ some public/external functions/events/errors above may be missing NatSpec (heuristic — verify by reading; a doc comment on a PRECEDING line that isn't immediately adjacent will false-positive here)"
else
  echo "  ✓ no obvious NatSpec gaps found (heuristic check — not a substitute for review)"
fi
