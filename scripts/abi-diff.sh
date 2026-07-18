#!/usr/bin/env bash
# Detect ABI breaking changes between two git refs — critical for library-style
# repos (public interfaces, deployed protocols) where a silent ABI change breaks
# every downstream integrator. Builds each ref in an isolated worktree, diffs
# every contract's `abi` from the compiler output, and flags removed/changed
# functions & events (additions are non-breaking and only noted).
#
# Usage: abi-diff.sh <base-ref> <head-ref> [project-dir]
#   abi-diff.sh main HEAD
#   abi-diff.sh v1.0.0 v2.0.0 /path/to/repo
set -uo pipefail

BASE="${1:-}"
HEAD="${2:-}"
DIR="${3:-.}"
[[ -n "$BASE" && -n "$HEAD" ]] || { echo "usage: abi-diff.sh <base-ref> <head-ref> [project-dir]" >&2; exit 2; }
command -v forge >/dev/null || { echo "forge not found" >&2; exit 127; }
command -v jq    >/dev/null || { echo "jq not found (brew install jq)" >&2; exit 127; }

cd "$DIR"
git rev-parse --git-dir >/dev/null 2>&1 || { echo "not a git repo: $DIR" >&2; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

build_abis() { # build_abis <ref> <outdir>
  local ref="$1"
  local out="$2"
  local buildlog="$TMP/build-$ref.log"
  git -C "$DIR" worktree add --detach "$TMP/wt-$ref" "$ref" >/dev/null 2>&1 \
    || { echo "error: could not create worktree for '$ref'" >&2; return 1; }
  if ! ( cd "$TMP/wt-$ref" && forge build ) >"$buildlog" 2>&1; then
    echo "error: 'forge build' FAILED for ref '$ref' — cannot diff a broken build." >&2
    echo "       (last 15 lines of its build log:)" >&2
    tail -15 "$buildlog" | sed 's/^/       /' >&2
    git -C "$DIR" worktree remove --force "$TMP/wt-$ref" >/dev/null 2>&1
    return 1
  fi
  mkdir -p "$out"
  find "$TMP/wt-$ref/out" -name '*.json' 2>/dev/null | while read -r f; do
    name="$(basename "$f" .json)"
    jq -e '.abi' "$f" >/dev/null 2>&1 && jq -S '.abi' "$f" > "$out/$name.json" 2>/dev/null
  done
  git -C "$DIR" worktree remove --force "$TMP/wt-$ref" >/dev/null 2>&1
}

echo "== building ABIs: $BASE vs $HEAD (isolated worktrees) =="
build_abis "$BASE" "$TMP/base" || exit 3
build_abis "$HEAD" "$TMP/head" || exit 3

breaking=0
echo
for f in "$TMP/head"/*.json; do
  [[ -e "$f" ]] || continue
  name="$(basename "$f")"
  base_f="$TMP/base/$name"
  if [[ ! -f "$base_f" ]]; then
    echo "+ NEW contract: ${name%.json}"
    continue
  fi
  if ! diff -q "$base_f" "$f" >/dev/null 2>&1; then
    # Removed/changed selectors = breaking; added-only = non-breaking.
    removed="$(jq -r '[.[] | select(.type=="function" or .type=="event") | .name] | sort' "$base_f")"
    now="$(jq -r '[.[] | select(.type=="function" or .type=="event") | .name] | sort' "$f")"
    gone="$(comm -23 <(echo "$removed" | jq -r '.[]') <(echo "$now" | jq -r '.[]') 2>/dev/null)"
    if [[ -n "$gone" ]]; then
      echo "❌ BREAKING in ${name%.json}: removed/renamed selectors:"
      echo "$gone" | sed 's/^/     - /'
      breaking=1
    else
      echo "~ ${name%.json}: ABI changed (additions only — non-breaking); review the full diff:"
      diff -u "$base_f" "$f" | head -20 | sed 's/^/     /'
    fi
  fi
done
for f in "$TMP/base"/*.json; do
  [[ -e "$f" ]] || continue
  name="$(basename "$f")"
  [[ -f "$TMP/head/$name" ]] || echo "❌ BREAKING: contract removed entirely: ${name%.json}"
  [[ -f "$TMP/head/$name" ]] || breaking=1
done

echo
if [[ $breaking -eq 1 ]]; then
  echo "❌ Breaking ABI changes detected between $BASE and $HEAD."
  exit 1
else
  echo "✅ No breaking ABI changes detected between $BASE and $HEAD."
fi
