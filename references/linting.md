# Forge Lint (`forge lint`)

> **See also:** `scripts/verify.sh` runs `forge lint src -D warnings` as one stage of the
> full quality gate (fmt→build→lint→test→size). `scripts/security-scan.sh` runs the
> complementary static analyzers this page doesn't cover (Slither, Aderyn, 4naly3er) —
> `forge lint` and those tools catch different things; use both.

Forge ships a **native, Rust-based Solidity linter**. Unlike Slither / Aderyn (separate
passes over the AST), `forge lint` is built into the toolchain and **runs automatically
during `forge build`** — so lint feedback arrives on every compile, not only when you
remember to run a dedicated tool. It is fast (multi-threaded), configured in
`foundry.toml`, and suppressible inline. Treat it as the always-on first layer of the
static-analysis stack, with Slither / Mythril / Aderyn as the deeper, opt-in layers.

Per-rule detail (what each lint flags, why it matters, before/after fix) lives in the
vendored book under `references/foundry-book/pages/forge/linting/<rule-id>.mdx`. The index
of every rule is `references/foundry-book/pages/forge/linting.mdx`. Read the specific rule
page when you need the exact detection heuristic or a worked example.

## Commands

```bash
forge lint                                   # lint the project (respects [lint] config)
forge lint src/Executor.sol                  # lint specific paths (overrides `ignore`)
forge lint --severity high med               # only these severity buckets
forge lint --only-lint incorrect-shift       # run only named lint(s), overrides exclude_lints
forge lint --json                            # machine-readable output (CI / tooling)
forge lint --md                              # Markdown output
forge lint -D warnings                       # exit non-zero if any warnings found (CI gate)
forge lint --deny notes                      # exit non-zero on notes OR warnings

forge build --no-lint                        # build once without linting (alias --skip-lint)
```

`-D/--deny` replaces the deprecated `--deny-warnings`. Levels: `never`, `warnings`, `notes`.
Use `-D warnings` (or `notes`) in CI to make lint findings fail the pipeline.

## Configuration (`[lint]` in foundry.toml)

```toml
[lint]
lint_on_build = true                         # default; false disables lint during `forge build`
severity = ["high", "med", "low"]            # [] (default) = all buckets run; list = filter
exclude_lints = ["mixed-case-function", "asm-keccak256"]   # disable rules globally by ID
ignore = ["src/legacy/**", "test/**"]        # glob patterns to skip (comma-separated list)
mixed_case_exceptions = ["ERC", "URI"]       # substrings exempt from mixedCase checks
```

Env overrides mirror each key: `FOUNDRY_LINT_ON_BUILD`, `FOUNDRY_LINT_SEVERITY`,
`FOUNDRY_LINT_EXCLUDE_LINTS`, `FOUNDRY_LINT_IGNORE`, `FOUNDRY_LINT_MIXED_CASE_EXCEPTIONS`.

Severity values: `high`, `med`(=`medium`), `low`, `info`, `gas`, `code-size`(=`codesize`/`size`).
An **empty** `severity` list runs everything; to run only the warning-level buckets set it
explicitly to `["high","medium","low"]`.

## Inline suppression

Comment directives suppress lints for a line, the next line, the next item, or a block.
Format: `// forge-lint: <directive>(<lint-ids>)` — `<lint-ids>` is comma-separated, or `all`.

```solidity
uint256 Mixed_Case = 1; // forge-lint: disable-line(mixed-case-variable)

// forge-lint: disable-next-line(custom-errors)
revert("Use custom errors instead");

// forge-lint: disable-next-item(mixed-case-function)
function non_standard_name() public {}       // whole function exempt

// forge-lint: disable-start(asm-keccak256)
bytes32 h1 = keccak256(abi.encodePacked(a, b));
bytes32 h2 = keccak256(abi.encodePacked(c, d));
// forge-lint: disable-end(asm-keccak256)

// forge-lint: disable-next-line                 // disables ALL lints (or: disable-next-line(all))
```

Directives: `disable-line`, `disable-next-line`, `disable-next-item` (next contract/function/
struct/var regardless of length), `disable-start` / `disable-end` (block). Best practice:
name the specific lint (not `all`), add a comment explaining *why*, and use the tightest scope.

## Rule catalogue (IDs by severity)

Use these IDs with `--only-lint` / `exclude_lints`. Full description per rule in the vendored
book page of the same name.

**High** — `arbitrary-send-erc20`, `arbitrary-send-erc20-permit`, `arbitrary-send-eth`,
`controlled-delegatecall`, `encode-packed-collision`, `erc20-unchecked-transfer`,
`incorrect-exp`, `incorrect-shift`, `reentrancy-eth`, `rtlo`, `unchecked-call`,
`unprotected-initializer`.

**Medium** — `assert-state-change`, `boolean-cst`, `divide-before-multiply`,
`incorrect-erc20-interface`, `incorrect-erc721-interface`, `locked-ether`, `low-level-calls`,
`mapping-deletion`, `non-reentrant-not-first`, `reentrancy-no-eth`, `tautological-compare`,
`tx-origin`, `type-based-tautology`, `uninitialized-local`, `uninitialized-state`,
`unsafe-typecast`, `unused-return`, `weak-prng`.

**Low** — `block-timestamp`, `calls-loop`, `delegatecall-loop`, `incorrect-modifier`,
`missing-events-access-control`, `missing-events-arithmetic`, `missing-zero-check`,
`msg-value-loop`, `reentrancy-events`, `require-revert-in-loop`, `return-bomb`.

**Informational** — `boolean-equal`, `event-fields`, `inline-assembly`,
`interface-file-naming`, `interface-naming`, `missing-inheritance`, `mixed-case-function`,
`mixed-case-variable`, `multi-contract-file`, `named-struct-fields`, `pascal-case-struct`,
`pragma-inconsistent`, `redundant-base-constructor-call`, `screaming-snake-case-const`,
`screaming-snake-case-immutable`, `too-many-digits`, `unaliased-plain-import`,
`unsafe-cheatcode`, `unused-import`.

**Gas** — `asm-keccak256`, `cache-array-length`, `costly-loop`, `could-be-constant`,
`could-be-immutable`, `custom-errors`, `external-function`, `unused-state-variables`,
`var-read-using-this`, `write-after-write`.

**Code size** — `unwrapped-modifier-logic`.

## Notes for this project

- `inline-assembly` and `unsafe-cheatcode` fire on the hot-path Yul and on any test-only
  cheatcode that leaked into `src/`. The Executor's `assembly ("memory-safe")` blocks
  (e.g. the EIP-7939 CLZ helper) will each trip `inline-assembly` (informational) — suppress
  with a scoped `disable-start/end(inline-assembly)` and a comment, don't blanket-disable.
- `erc20-unchecked-transfer` / `unchecked-call` / `reentrancy-eth` overlap directly with the
  Executor swap-chain and flash-loan callback hardening — keep these **enabled** in CI.
- `custom-errors` (gas) aligns with the 0.8.36 `require(cond, CustomError(...))` pattern the
  project already prefers; leaving it on nudges any regression back.
- Wire into `just lint` alongside `forge fmt --check` and the Slither/Aderyn passes; add
  `forge lint -D warnings --severity high med` as the fail-fast gate before the heavier tools.

## Internals & authoring a custom lint rule

*(Harvested from hairyf's `blockchain-skills` Foundry skill — see `external-skills/hairyf-foundry/references/features-lint.md`. Useful only if you need a project-specific lint the built-ins don't cover.)*

`forge lint` is a **two-pass** linter built on the `solar` parser:

1. **Parse** Solidity → AST (via `solar`), then lower to **HIR** (typed, semantic).
2. **Early passes** (`EarlyLintPass`) run on the **AST** — syntax, naming, simple textual
   patterns, no type info. Cheap; use when the rule is decidable from syntax alone.
3. **Late passes** (`LateLintPass`) run on the **HIR** — type-aware, cross-reference, semantic
   checks. Use these to avoid false positives when the rule needs types.
4. Diagnostics are emitted through `LintContext`, optionally with a `Suggestion` carrying an
   `Applicability` (`MachineApplicable` for auto-fixes, `MaybeIncorrect` for advisory).

To add a rule (upstream `foundry` repo, `crates/lint/`): drop test Solidity in
`crates/lint/testdata/<Rule>.sol` (inspect shapes with `solar -Zdump=ast|hir`), declare it with
`declare_forge_lint!(ID, Severity, "kebab-id", "desc")`, register via
`register_lints!((PassStruct, early|late, (LINT_ID)))`, implement the pass, annotate expected
diagnostics with `//~WARN:` / `//~NOTE:`, then `cargo bless-lints` + `cargo test -p forge --test ui`.
Choose **early** for syntax-only rules, **late** when you need types. One pass struct can back
several lints. (For this project a custom late-pass rule could, e.g., flag any `s.router.call`
site in the Executor swap-chain that isn't preceded by an `_isWhitelistedRouter` check — a
semantic invariant no built-in covers.)
