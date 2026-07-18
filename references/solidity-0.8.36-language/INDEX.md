# Solidity 0.8.36 Language Reference (authoritative)

The official Solidity **0.8.36** documentation (released 2026-07-09), vendored so the
skill can cite ground-truth language semantics instead of relying on memory. These are
the upstream Sphinx `.rst` sources — read the relevant page to verify a construct, check
ABI/encoding rules, confirm assembly/Yul behaviour, or audit code against the compiler's
own guidance for the pinned `0.8.36` toolchain.

> **Building a contract?** See `../contract-style.md` for the canonical element order
> (what comes first/last), a full template snippet, and a cross-reference from every
> contract element to the page below.

| File | When to read it |
|------|-----------------|
| `introduction-to-smart-contracts.rst` | Orientation: contract/account/transaction model. |
| `structure-of-a-contract.rst` | What a contract file contains (state vars, functions, events, errors, modifiers). |
| `layout-of-source-files.rst` | SPDX, pragmas, imports, layout. |
| `contracts.rst` + `contracts/*.rst` | Visibility/getters, function modifiers, events, `errors`, inheritance, abstract/interfaces, `libraries`, `using-for`, `creating-contracts`, `constant-state-variables`, `transient-storage`, `custom-storage-layout`. |
| `types.rst` + `types/*.rst` | Value/reference types, `value-types`, `reference-types`, `mapping-types`, `operators`, `conversion`, `operator-precedence-table`. |
| `units-and-global-variables.rst` | `block.*`, `msg.*`, `tx.*`, ABI/`type()`/math/crypto globals, ether/time units. |
| `control-structures.rst` | `unchecked`, try/catch, function calls, error handling, control flow. |
| `assembly.rst` | Inline `assembly ("memory-safe")` rules, memory model, accessing variables. |
| `yul.rst` | Yul language: opcodes (incl. `clz`, `tload`/`tstore`, `mcopy`), object format, optimizer notes. |
| `abi-spec.rst` | Contract ABI encoding/decoding, selectors, events, errors, packed encoding. |
| `natspec-format.rst` | `@title/@author/@notice/@dev/@param/@return/@inheritdoc` (note: 0.8.36 disallows `@return` on events). |
| `security-considerations.rst` | Reentrancy, low-level calls, tx.origin, force-fed ether, delegatecall pitfalls. |
| `bugs.rst` + `bugs.json` + `bugs_by_version.json` | Compiler known-bug list + how to check your version (`solc --list-bugs`). Always consult before high-value deploys. |
| `internals/optimizer.rst` | Optimizer + `via_ir`/Yul pipeline, `optimizer_runs` tradeoffs. |
| `internals/layout_in_storage.rst` / `layout_in_memory.rst` / `layout_in_calldata.rst` | Storage/memory/calldata layout — for `vm.store`/`vm.load`, packing, `erc7201` namespaces. |
| `internals/variable_cleanup.rst` / `source_mappings.rst` | Dirty-bits cleanup semantics; source-map format. |
| `metadata.rst` | Contract metadata (CBOR/JSON), now records experimental-mode state. |
| `common-patterns.rst` | Withdrawal pattern, access restriction, state machine. |
| `style-guide.rst` | Layout, naming, ordering conventions. |
| `080-breaking-changes.rst` (+ `050/060/070`) | Per-major breaking-change references (checked arithmetic, data locations, custom errors, fallback/receive). |
| `path-resolution.rst` | How imports/remappings resolve — relevant to `foundry.toml` remappings. |
| `using-the-compiler.rst` | `solc` CLI, standard-JSON input/output, EVM-version selection, experimental mode. |
| `smtchecker.rst` | SMTChecker formal-verification model checker. |
| `analysing-compilation-output.rst` | Reading compiler output artifacts. |
| `solidity-by-example.rst` + `examples/*.rst` | Worked, fully-annotated example contracts: `examples/voting.rst`, `examples/blind-auction.rst`, `examples/safe-remote.rst`, `examples/micropayment.rst`, `examples/modular.rst`. |
| `cheatsheet.rst` | Global-variable / operator quick reference. |
| `grammar/SolidityParser.g4` / `SolidityLexer.g4` | The ANTLR grammar. |
| `index.rst` | Upstream docs landing page. |

## What changed since 0.8.34 (why this bump matters)

**0.8.36 (2026-07-09)**
- **EVM: adds the `"Amsterdam"` target** (newer than Osaka). Set `evm_version` per your chain; Osaka/Prague/Cancun remain valid for chains not yet on the newest fork.
- Removed the experimental **EOF** backend; SSA CFG codegen can now spill to memory (fewer stack-too-deep).
- `--optimize-runs` accepts values up to `UINT64_MAX`.
- Bugfixes: `linearizedBaseContracts` reversal in the storage-layout warning (affected analysis/codegen by inheritance order); Yul optimizer recursive-cycle detection; `erc7201` builtin ICE; **NatSpec now disallows `@return` on events**.

**0.8.35 (2026-04-29)**
- **New builtin `erc7201`** — computes the base slot of a storage namespace via the [ERC-7201] formula (namespaced/custom storage layout).
- Warns about identifiers reserved for future promotion to keywords: `at`, `error`, `layout`, `leave`, `super`, `transient`, `this` (Solidity) and `basefee`, `blobbasefee`, `blobhash`, `clz`, `leave`, `memoryguard`, `mcopy`, `prevrandao`, `tload`, `tstore` (Yul) — avoid these as identifier names.
- Experimental mode gated behind `--experimental` / `settings.experimental`; SSA CFG codegen introduced; `@future` experimental EVM version.

**Note on EVM versions:** the compiler's default target is shown by `solc --evm-version`. As of 0.8.36 the available targets include `amsterdam` (newest), `osaka`/`fusaka`, `prague`, `cancun`, and older. Transient storage (`TSTORE`/`TLOAD`) needs `cancun`+; `clz` (EIP-7939) and `mcopy` need `osaka`+/`cancun`+ respectively. Pick the target your deployment chain supports.
