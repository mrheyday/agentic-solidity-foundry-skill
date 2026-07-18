#!/usr/bin/env bash
# Bootstrap a full Foundry test pipeline in a project: foundry.toml (0.8.36/osaka,
# ci profile), test/{unit,fuzz,invariant,fork} dirs, a local pipeline runner, a
# storage-layout diff helper, a shared scripts/common.sh, and a GitHub Actions
# workflow. Idempotent — safe to re-run.
#
# Run from your Foundry PROJECT ROOT's scripts/ dir (copy this file into
# <project>/scripts/ first, or `scripts/scaffold.sh` a new project). Do NOT run it
# inside this skill directory — it writes into REPO_ROOT (the parent of this script).
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")"/.. && pwd)"

# Bootstrap the shared helper BEFORE sourcing it (fresh repos have no common.sh yet).
mkdir -p "${REPO_ROOT}/scripts"
if [[ ! -f "${REPO_ROOT}/scripts/common.sh" ]]; then
    cat > "${REPO_ROOT}/scripts/common.sh" <<'EOF_COMMON'
#!/usr/bin/env bash
set -euo pipefail

fail() {
    printf 'error: %s\n' "$*" >&2
    exit 1
}

note() {
    printf '## %s\n' "$*"
}
EOF_COMMON
    chmod +x "${REPO_ROOT}/scripts/common.sh"
fi

# shellcheck source=scripts/common.sh
source "${REPO_ROOT}/scripts/common.sh"

cd "$REPO_ROOT"

mkdir -p .github/workflows
mkdir -p scripts
mkdir -p test/unit
mkdir -p test/fuzz
mkdir -p test/invariant
mkdir -p test/fork

## Ensure foundry.toml exists
if [[ ! -f foundry.toml ]]; then
    cat > foundry.toml <<'EOF_FOUNDRY'
[profile.default]
src = "src"
test = "test"
script = "script"
out = "out"
libs = ["lib"]

solc = "0.8.36"
evm_version = "osaka"
optimizer = true
optimizer_runs = 200
verbosity = 2

fuzz.runs = 256

invariant.runs = 256
invariant.depth = 50

[profile.ci]
fuzz.runs = 10000
invariant.runs = 1000
EOF_FOUNDRY
fi

## Write local pipeline runner
cat > scripts/run-foundry-pipeline.sh <<'EOF_PIPELINE'
#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")"/.. && pwd)"
# shellcheck source=scripts/common.sh
source "${REPO_ROOT}/scripts/common.sh"

cd "$REPO_ROOT"

note "Formatting check"
forge fmt --check

note "Build"
forge build

note "Unit, fuzz, invariant tests"
forge test -vvv

note "Lint"
forge lint -D warnings

if [[ -n "${ARBITRUM_RPC_URL:-}" ]]; then
    note "Fork smoke tests"
    forge test --fork-url "$ARBITRUM_RPC_URL" --match-path "test/fork/*" -vvv
else
    note "Skipping fork tests because ARBITRUM_RPC_URL is not set"
fi
EOF_PIPELINE
chmod +x scripts/run-foundry-pipeline.sh

## Write storage layout helper
cat > scripts/storage-check.sh <<'EOF_STORAGE'
#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")"/.. && pwd)"
# shellcheck source=scripts/common.sh
source "${REPO_ROOT}/scripts/common.sh"

cd "$REPO_ROOT"

if [[ $# -lt 2 ]]; then
    fail "usage: $0 <old-contract> <new-contract>"
fi

old_contract="$1"
new_contract="$2"

forge inspect "$old_contract" storageLayout > "/tmp/${old_contract}.layout.json"
forge inspect "$new_contract" storageLayout > "/tmp/${new_contract}.layout.json"

note "Old layout: /tmp/${old_contract}.layout.json"
note "New layout: /tmp/${new_contract}.layout.json"
EOF_STORAGE
chmod +x scripts/storage-check.sh

## Write GitHub Actions workflow
cat > .github/workflows/foundry.yml <<'EOF_WORKFLOW'
name: Foundry

on:
  push:
    branches: [main]
  pull_request:

env:
  FOUNDRY_PROFILE: ci

jobs:
  test:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout
        uses: actions/checkout@v4
        with:
          submodules: recursive

      - name: Install Foundry
        uses: foundry-rs/foundry-toolchain@v1

      - name: Show Foundry version
        run: forge --version

      - name: Format check
        run: forge fmt --check

      - name: Build
        run: forge build

      - name: Test
        run: forge test -vvv

      - name: Lint
        run: forge lint -D warnings

      - name: Fork smoke tests
        if: ${{ secrets.ARBITRUM_RPC_URL != '' }}
        env:
          ARBITRUM_RPC_URL: ${{ secrets.ARBITRUM_RPC_URL }}
        run: forge test --fork-url "$ARBITRUM_RPC_URL" --match-path "test/fork/*" -vvv
EOF_WORKFLOW

## Write sample test placeholders if missing
for d in unit fuzz invariant fork; do
    [[ -f "test/$d/.gitkeep" ]] || : > "test/$d/.gitkeep"
done

## Validate shell scripts with shellcheck when available
if command -v shellcheck >/dev/null 2>&1; then
    note "Running shellcheck"
    shellcheck scripts/common.sh
    shellcheck scripts/run-foundry-pipeline.sh
    shellcheck scripts/storage-check.sh
else
    note "shellcheck not found, skipping shell validation"
fi

note "Foundry test pipeline setup complete"
note "Run locally with: scripts/run-foundry-pipeline.sh"
note "GitHub Actions workflow written to: .github/workflows/foundry.yml"
