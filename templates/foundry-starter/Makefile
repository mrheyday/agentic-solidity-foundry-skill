# Standard automation targets — shared vocabulary for humans, CI, and agents.
.PHONY: build test fmt lint cov gas snap sizes scan verify clean install ci

build:   ; forge build
test:    ; forge test -vvv
fmt:     ; forge fmt
lint:    ; forge lint src -D warnings
cov:     ; forge coverage --report summary
gas:     ; forge test --gas-report
snap:    ; forge snapshot
sizes:   ; forge build --sizes
install: ; forge install foundry-rs/forge-std

# Static analysis (skips tools that aren't installed).
scan:
	@command -v slither >/dev/null && slither . --exclude-dependencies || echo "slither not installed"
	@command -v aderyn  >/dev/null && aderyn . || echo "aderyn not installed"

# The gate: everything must pass. Mirrors the skill's scripts/verify.sh.
verify:
	forge fmt --check
	forge build
	forge lint src -D warnings
	forge test -vvv
	forge build --sizes
	@echo "✅ verify passed"

# CI profile (heavy fuzz/invariant).
ci: ; FOUNDRY_PROFILE=ci $(MAKE) verify

clean: ; forge clean && rm -rf cache
