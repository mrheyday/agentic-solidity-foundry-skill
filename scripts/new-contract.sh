#!/usr/bin/env bash
# Scaffold ONE new contract + matching test file into an EXISTING project
# (unlike scaffold.sh, which copies the whole starter). Follows the element
# order from references/contract-style.md. Idempotent-safe: refuses to
# overwrite an existing file.
#
# Usage: new-contract.sh <ContractName> [project-dir]
set -euo pipefail

NAME="${1:-}"
DIR="${2:-.}"
[[ -n "$NAME" ]] || { echo "usage: new-contract.sh <ContractName> [project-dir]" >&2; exit 2; }
[[ "$NAME" =~ ^[A-Z][A-Za-z0-9]*$ ]] || { echo "error: '$NAME' should be PascalCase (e.g. MyToken)" >&2; exit 2; }

SRC_DIR="$DIR/src"
TEST_DIR="$DIR/test"
SRC_FILE="$SRC_DIR/$NAME.sol"
TEST_FILE="$TEST_DIR/$NAME.t.sol"

[[ -f "$SRC_FILE" ]]  && { echo "error: $SRC_FILE already exists" >&2; exit 1; }
[[ -f "$TEST_FILE" ]] && { echo "error: $TEST_FILE already exists" >&2; exit 1; }

mkdir -p "$SRC_DIR" "$TEST_DIR"

cat > "$SRC_FILE" <<EOF
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.36;

/// @title $NAME
/// @notice TODO: one-line description.
/// @dev Element order per references/contract-style.md: types -> state -> events
///      -> errors -> modifiers -> functions (constructor -> receive -> fallback ->
///      external -> public -> internal -> private; view/pure last in each group).
contract $NAME {
    // ─── State ───────────────────────────────────────────────────────────────

    // ─── Events ──────────────────────────────────────────────────────────────

    // ─── Errors ──────────────────────────────────────────────────────────────

    // ─── Modifiers ───────────────────────────────────────────────────────────

    // ─── Functions ───────────────────────────────────────────────────────────

    constructor() {}
}
EOF

cat > "$TEST_FILE" <<EOF
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.36;

import {Test} from "forge-std/Test.sol";
import {$NAME} from "../src/$NAME.sol";

contract ${NAME}Test is Test {
    $NAME internal target;

    function setUp() public {
        target = new $NAME();
    }

    function test_Placeholder() public view {
        // TODO: replace with real unit tests (happy path + every revert path).
        assertTrue(address(target) != address(0));
    }

    // TODO: add fuzz tests for any arithmetic/accounting (testFuzz_*, bound() inputs).
    // TODO: add an invariant test if this contract is stateful (see
    //       templates/foundry-starter/test/StakingVault.invariant.t.sol for the pattern).
}
EOF

echo "Created:"
echo "  $SRC_FILE"
echo "  $TEST_FILE"
echo "Next: fill in the TODOs, then run scripts/verify.sh (or 'forge build && forge test')."
