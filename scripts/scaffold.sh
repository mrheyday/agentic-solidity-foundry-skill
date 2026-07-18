#!/usr/bin/env bash
# Scaffold a new Foundry project from the skill's verified starter template.
# Usage: scaffold.sh <target-dir>
set -euo pipefail

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STARTER="$SKILL_DIR/templates/foundry-starter"
DEST="${1:-}"

if [[ -z "$DEST" ]]; then
  echo "usage: scaffold.sh <target-dir>" >&2
  exit 2
fi
if [[ -e "$DEST" ]]; then
  echo "error: '$DEST' already exists" >&2
  exit 1
fi
[[ -d "$STARTER" ]] || { echo "error: starter not found at $STARTER" >&2; exit 1; }

cp -R "$STARTER" "$DEST"
rm -rf "$DEST/out" "$DEST/cache" "$DEST/broadcast"
echo "Scaffolded $DEST from the verified starter."
echo "Next:"
echo "  cd $DEST && forge build && forge test -vvv"
