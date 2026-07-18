#!/usr/bin/env bash
# Package this skill for distribution.
#   bundle.sh                       -> foundry-solidity-skill.tar.gz  (plain archive)
#   bundle.sh --self-extract [out]  -> a self-extracting installer .sh (tar.gz + base64)
#
# Install a plain archive:   tar xzf foundry-solidity-skill.tar.gz -C <target-skill-dir>
# Install a self-extractor:  bash install-foundry-solidity.sh [<target-skill-dir>]
#
# Excludes regenerable/VCS cruft. Additive on extract (tar overwrites same-named files —
# that's how you update a skill; back up first if you have local edits).
set -euo pipefail

SKILL_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILL_NAME="$(basename "$SKILL_ROOT")"
EXCLUDES=(--exclude='.git' --exclude='out' --exclude='cache' --exclude='broadcast'
          --exclude='node_modules' --exclude='*.tar.gz' --exclude='install-*.sh'
          --exclude='lib/*/.git')

make_tgz() { # -> path of a temp tar.gz
  local tgz; tgz="$(mktemp)"
  tar czf "$tgz" "${EXCLUDES[@]}" -C "$(dirname "$SKILL_ROOT")" "$SKILL_NAME"
  echo "$tgz"
}

if [[ "${1:-}" == "--self-extract" ]]; then
  OUT="${2:-install-${SKILL_NAME}.sh}"
  TGZ="$(make_tgz)"; trap 'rm -f "$TGZ"' EXIT
  {
    printf '#!/usr/bin/env bash\nset -euo pipefail\n'
    printf 'TARGET="${1:-$HOME/.claude/skills}"\n'
    printf 'mkdir -p "$TARGET"\n'
    printf 'echo "Extracting %s -> $TARGET/%s"\n' "$SKILL_NAME" "$SKILL_NAME"
    printf 'base64 -d <<'"'"'PAYLOAD_EOF'"'"' | tar xzf - -C "$TARGET"\n'
    base64 < "$TGZ"
    printf 'PAYLOAD_EOF\n'
    printf 'echo "Installed %s to $TARGET/%s"\n' "$SKILL_NAME" "$SKILL_NAME"
  } > "$OUT"
  chmod +x "$OUT"
  echo "Wrote self-extracting installer: $OUT ($(du -h "$OUT" | cut -f1))"
  echo "Install with:  bash $OUT [<target-skills-dir>]"
else
  OUT="${1:-${SKILL_NAME}-skill.tar.gz}"
  TGZ="$(make_tgz)"
  mv "$TGZ" "$OUT"
  echo "Wrote archive: $OUT ($(du -h "$OUT" | cut -f1))"
  echo "Install with:  tar xzf $OUT -C <target-skills-dir>"
fi
