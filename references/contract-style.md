# Contract building style — order of layout (what comes first, what last)

Canonical element ordering from the Solidity 0.8.36 **Style Guide**
(`references/solidity-0.8.36-language/style-guide.rst` → *Order of Layout*,
*Order of Functions*) and *Structure of a Contract*
(`references/solidity-0.8.36-language/structure-of-a-contract.rst`). Follow this
order top-to-bottom; `forge fmt` handles spacing but **not** ordering, so this is
on you.

## 1. File layout (top of file → bottom)

1. **SPDX license** identifier — must be the very first line (`// SPDX-License-Identifier: MIT`).
2. **Pragma** statements (`pragma solidity ^0.8.36;`).
3. **Import** statements.
4. **Events** (file-level, if any).
5. **Errors** (file-level, if any).
6. **Interfaces**.
7. **Libraries**.
8. **Contracts**.

### Imports (best practice)

- **Always use named imports:** `import {Symbol} from "path";` — never bare
  `import "path";` (it pulls every top-level symbol into scope, hurts readability, and
  invites name clashes). Import interfaces over full contracts to cut compile deps.
- **Alias on collision:** `import {IERC20 as IERC20Token} from "...";`.
- **Group & order** (consistency > any fixed rule): remapped/external deps first, then
  local relative imports. `forge fmt` with `sort_imports = true` sorts within a group.
- **Path resolution:** non-relative paths (`solady/…`, `@openzeppelin/…`) resolve via
  **remappings** (`foundry.toml` / `remappings.txt`; inspect with `forge remappings`);
  relative paths (`./X.sol`, `../lib/Y.sol`) are for same-project files. See
  `solidity-0.8.36-language/path-resolution.rst`.
- **No unused imports** — `forge lint` flags them; remove. **No circular imports.**

```solidity
// ✅ named, grouped: external (remapped) then local
import {IERC20} from "@openzeppelin/token/ERC20/IERC20.sol";
import {SafeTransferLib} from "solady/utils/SafeTransferLib.sol";
import {IVault} from "./interfaces/IVault.sol";

// ❌ avoid: pulls everything, no provenance
import "solady/utils/SafeTransferLib.sol";
```

## 2. Inside a contract / library / interface (first → last)

1. **Type declarations** — `struct`, `enum`, `type` (user-defined value types), `using … for`.
2. **State variables** — `constant`/`immutable` first is conventional, then storage.
3. **Events**.
4. **Errors**.
5. **Modifiers**.
6. **Functions**.

> The style guide notes it can be clearer to declare a type right next to the
> event or state variable that uses it — a pragmatic exception to (1).

## 3. Function order (first → last)

1. `constructor`
2. `receive()` external payable (if present)
3. `fallback()` external (if present)
4. **external**
5. **public**
6. **internal**
7. **private**

**Within each visibility group, put `view` and `pure` functions last** (state-mutating first, then view, then pure).

## 4. Function modifier/keyword order (left → right on the signature)

`function f(...) [visibility] [mutability] [virtual] [override] [customModifiers] returns (...)`

1. Visibility (`external`/`public`/`internal`/`private`)
2. Mutability (`view`/`pure`/`payable`)
3. `virtual`
4. `override`
5. Custom modifiers (`onlyOwner`, `nonReentrant`, …)

```solidity
function balance(uint256 from) public view override returns (uint256) { ... }
function increment(uint256 x) public pure onlyOwner returns (uint256) { ... }
```

## 5. Canonical template (all rules applied)

```solidity
// SPDX-License-Identifier: MIT                    // (file) 1. license — first line
pragma solidity ^0.8.36;                           // (file) 2. pragma

import {IERC20} from "@openzeppelin/token/ERC20/IERC20.sol";   // (file) 3. imports
import {SafeTransferLib} from "solady/utils/SafeTransferLib.sol";

interface IVault {                                 // (file) 6. interfaces
    function deposit(uint256 amount) external returns (uint256 shares);
}

library ShareMath {                                // (file) 7. libraries
    function toShares(uint256 assets, uint256 total, uint256 supply)
        internal
        pure
        returns (uint256)
    {
        return supply == 0 ? assets : (assets * supply) / total;
    }
}

contract Vault is IVault {                          // (file) 8. contracts
    using SafeTransferLib for address;             // (contract) 1. type decls / using-for

    struct Position {                              //            type declarations
        uint128 assets;
        uint128 shares;
    }
    enum State {Open, Paused, Closed}

    address public immutable asset;                // (contract) 2. state variables
    uint256 public totalShares;
    State public state;
    mapping(address account => Position) public positions;

    event Deposit(address indexed account, uint256 assets, uint256 shares); // 3. events

    error ZeroAmount();                            // (contract) 4. errors
    error NotOpen();

    modifier whenOpen() {                          // (contract) 5. modifiers
        require(state == State.Open, NotOpen());
        _;
    }

    // ---- 6. functions ----

    constructor(address asset_) {                  //            constructor
        asset = asset_;
    }

    receive() external payable {}                  //            receive

    fallback() external {}                         //            fallback

    // external (state-mutating)
    function deposit(uint256 amount) external whenOpen returns (uint256 shares) {
        require(amount != 0, ZeroAmount());
        asset.safeTransferFrom(msg.sender, address(this), amount);
        shares = ShareMath.toShares(amount, _totalAssets(), totalShares);
        totalShares += shares;
        positions[msg.sender].assets += uint128(amount);
        positions[msg.sender].shares += uint128(shares);
        emit Deposit(msg.sender, amount, shares);
    }

    // external view (view/pure last within the group)
    function balanceOf(address account) external view returns (uint256) {
        return positions[account].shares;
    }

    // internal
    function _totalAssets() internal view returns (uint256) {
        return IERC20(asset).balanceOf(address(this));
    }

    // private (view/pure last)
    function _isOpen() private view returns (bool) {
        return state == State.Open;
    }
}
```

## 6. ERC-7201 namespaced storage (upgradeable / diamond)

When a contract uses a namespaced storage layout, keep the struct + its base-slot
constant together at the top of the *state variables* section, and compute the
slot with the **`erc7201` builtin** (0.8.35+) rather than by hand:

```solidity
/// @custom:storage-location erc7201:example.vault.main
struct VaultStorage {
    uint256 totalShares;
    mapping(address => uint256) shares;
}

// base slot — compile-time; replaces keccak256(abi.encode(uint256(keccak256("...")) - 1)) & ~bytes32(uint256(0xff))
bytes32 private constant _VAULT_STORAGE = erc7201("example.vault.main");

function _s() private pure returns (VaultStorage storage $) {
    bytes32 slot = _VAULT_STORAGE;
    assembly ("memory-safe") { $.slot := slot }
}
```

## 7. Full documentation cross-reference (every doc page)

Authoritative pages in `references/solidity-0.8.36-language/`. Read the relevant
one when building each part of a contract; links are relative to this file.

### Orientation & file structure
- [`introduction-to-smart-contracts.rst`](solidity-0.8.36-language/introduction-to-smart-contracts.rst) — account/contract/transaction model, blockchain basics.
- [`structure-of-a-contract.rst`](solidity-0.8.36-language/structure-of-a-contract.rst) — what a contract file contains (the canonical element list this guide orders).
- [`layout-of-source-files.rst`](solidity-0.8.36-language/layout-of-source-files.rst) — SPDX, `pragma`, imports, comments, file layout.
- [`path-resolution.rst`](solidity-0.8.36-language/path-resolution.rst) — import path/remapping resolution (maps to `foundry.toml` remappings).
- [`style-guide.rst`](solidity-0.8.36-language/style-guide.rst) — **Order of Layout / Order of Functions / modifier order** (the source of §1–§4) + naming, whitespace.

### 1. Type declarations
- [`types.rst`](solidity-0.8.36-language/types.rst) — overview of the type system.
- [`types/value-types.rst`](solidity-0.8.36-language/types/value-types.rst) — `bool/int/uint/address/bytesN/enum`, user-defined value types, `type`.
- [`types/reference-types.rst`](solidity-0.8.36-language/types/reference-types.rst) — `struct`, arrays, `bytes`/`string`, data location (`storage`/`memory`/`calldata`).
- [`types/mapping-types.rst`](solidity-0.8.36-language/types/mapping-types.rst) — `mapping`, named key/value params, nested mappings.
- [`types/operators.rst`](solidity-0.8.36-language/types/operators.rst) — operator semantics, checked vs `unchecked`.
- [`types/conversion.rst`](solidity-0.8.36-language/types/conversion.rst) — implicit/explicit conversions, truncation rules.
- [`types/operator-precedence-table.rst`](solidity-0.8.36-language/types/operator-precedence-table.rst) — precedence.
- [`contracts/using-for.rst`](solidity-0.8.36-language/contracts/using-for.rst) — `using L for T` library attachment (put with type decls).

### 2. State variables & storage layout
- [`contracts/visibility-and-getters.rst`](solidity-0.8.36-language/contracts/visibility-and-getters.rst) — `public/internal/private` vars, auto-generated getters.
- [`contracts/constant-state-variables.rst`](solidity-0.8.36-language/contracts/constant-state-variables.rst) — `constant` / `immutable`.
- [`contracts/transient-storage.rst`](solidity-0.8.36-language/contracts/transient-storage.rst) — `transient` (EIP-1153), cheap reentrancy guards.
- [`contracts/custom-storage-layout.rst`](solidity-0.8.36-language/contracts/custom-storage-layout.rst) — `layout at`, ERC-7201 namespaced storage, `@custom:storage-location`.
- [`internals/layout_in_storage.rst`](solidity-0.8.36-language/internals/layout_in_storage.rst) — slot packing rules (for `vm.store`/`vm.load`, gas).
- [`internals/layout_in_memory.rst`](solidity-0.8.36-language/internals/layout_in_memory.rst) — memory layout, free memory pointer, scratch space.
- [`internals/layout_in_calldata.rst`](solidity-0.8.36-language/internals/layout_in_calldata.rst) — calldata encoding of arguments.

### 3. Events & 4. Errors
- [`contracts/events.rst`](solidity-0.8.36-language/contracts/events.rst) — `event`, `indexed`, anonymous events, `emit`.
- [`contracts/errors.rst`](solidity-0.8.36-language/contracts/errors.rst) — custom `error`, `revert Err(...)`, `require(cond, Err(...))` (0.8.26+).
- [`abi-spec.rst`](solidity-0.8.36-language/abi-spec.rst) — event/error selectors & ABI encoding of topics/data.

**Designing events for indexers (The Graph, Ponder, etc.):** a non-anonymous event
reserves `topic0` for its own selector, leaving **3** indexed params max — index
IDs/addresses (things you'll filter/join on), never amounts/timestamps/bools (those go
unindexed in the data payload, cheaper and rarely filtered on). Never pass a `struct` in
an event — ABI-decoding a struct off a log is painful for consumers; flatten its fields
into the event's own parameter list instead. Emit both the raw delta *and* any value the
indexer would otherwise need an RPC callback to compute (e.g. emit `remainingBalance`
alongside `withdrawnAmount`, not just the latter) — a well-designed event lets an indexer
stay purely event-driven.

### 5. Modifiers & 6. Functions
- [`contracts/function-modifiers.rst`](solidity-0.8.36-language/contracts/function-modifiers.rst) — `modifier`, `_`, ordering, arguments.
- [`contracts/functions.rst`](solidity-0.8.36-language/contracts/functions.rst) — function types, `view/pure/payable`, `returns`, function overloading, free functions, `receive`/`fallback`.
- [`contracts/creating-contracts.rst`](solidity-0.8.36-language/contracts/creating-contracts.rst) — `constructor`, `new`, `create2`/salted deployment.
- [`control-structures.rst`](solidity-0.8.36-language/control-structures.rst) — calls, `try/catch`, `unchecked`, return/error propagation, control flow.
- [`units-and-global-variables.rst`](solidity-0.8.36-language/units-and-global-variables.rst) — `block.*`, `msg.*`, `tx.*`, `abi.*`, `type(...)`, math/crypto builtins, ether/time units, **`erc7201`** builtin.

### Inheritance & composition
- [`contracts.rst`](solidity-0.8.36-language/contracts.rst) — the umbrella contracts page.
- [`contracts/inheritance.rst`](solidity-0.8.36-language/contracts/inheritance.rst) — `is`, `virtual`/`override`, C3 linearization, `super`, constructor args.
- [`contracts/abstract-contracts.rst`](solidity-0.8.36-language/contracts/abstract-contracts.rst) — `abstract`, unimplemented functions.
- [`contracts/interfaces.rst`](solidity-0.8.36-language/contracts/interfaces.rst) — `interface` rules, `type(I).interfaceId`.
- [`contracts/libraries.rst`](solidity-0.8.36-language/contracts/libraries.rst) — `library`, internal vs external (linked) libraries, `using-for`.

### Assembly / low-level
- [`assembly.rst`](solidity-0.8.36-language/assembly.rst) — inline `assembly ("memory-safe")`, accessing Solidity variables, memory safety.
- [`yul.rst`](solidity-0.8.36-language/yul.rst) — Yul language & opcodes (`clz`, `mcopy`, `tload`/`tstore`), object format, optimizer.
- [`internals/variable_cleanup.rst`](solidity-0.8.36-language/internals/variable_cleanup.rst) — dirty-bit cleanup semantics (matters for assembly correctness).

### Documentation & interface surface
- [`natspec-format.rst`](solidity-0.8.36-language/natspec-format.rst) — `@title/@author/@notice/@dev/@param/@return/@inheritdoc/@custom:*` (0.8.36 disallows `@return` on events).
- [`abi-spec.rst`](solidity-0.8.36-language/abi-spec.rst) — full ABI encoding/decoding, selectors, packed encoding.

### Security & patterns
- [`security-considerations.rst`](solidity-0.8.36-language/security-considerations.rst) — reentrancy, `tx.origin`, low-level calls, force-fed ether, delegatecall pitfalls.
- [`common-patterns.rst`](solidity-0.8.36-language/common-patterns.rst) — withdrawal pattern, access restriction, state machine.
- [`solidity-by-example.rst`](solidity-0.8.36-language/solidity-by-example.rst) + [`examples/`](solidity-0.8.36-language/examples/) — worked, fully-annotated contracts: [voting](solidity-0.8.36-language/examples/voting.rst), [blind-auction](solidity-0.8.36-language/examples/blind-auction.rst), [safe-remote](solidity-0.8.36-language/examples/safe-remote.rst), [micropayment](solidity-0.8.36-language/examples/micropayment.rst), [modular](solidity-0.8.36-language/examples/modular.rst).
- [`cheatsheet.rst`](solidity-0.8.36-language/cheatsheet.rst) — global-variable/operator quick reference.

### Compiler, optimizer, metadata, output
- [`using-the-compiler.rst`](solidity-0.8.36-language/using-the-compiler.rst) — `solc` CLI, standard-JSON, **EVM-version selection** (`amsterdam`/`osaka`/`prague`/`cancun`), experimental mode.
- [`internals/optimizer.rst`](solidity-0.8.36-language/internals/optimizer.rst) — optimizer + `via_ir`/Yul pipeline, `optimizer_runs`.
- [`metadata.rst`](solidity-0.8.36-language/metadata.rst) — contract metadata (CBOR/JSON), experimental-mode field.
- [`analysing-compilation-output.rst`](solidity-0.8.36-language/analysing-compilation-output.rst) — reading artifacts.
- [`internals/source_mappings.rst`](solidity-0.8.36-language/internals/source_mappings.rst) — source-map format (debuggers/traces).

### Correctness, versions, grammar
- [`bugs.rst`](solidity-0.8.36-language/bugs.rst) + [`bugs.json`](solidity-0.8.36-language/bugs.json) + [`bugs_by_version.json`](solidity-0.8.36-language/bugs_by_version.json) — **known-bug list**; check before high-value deploys (`solc --list-bugs`).
- [`080-breaking-changes.rst`](solidity-0.8.36-language/080-breaking-changes.rst) (+ [`070`](solidity-0.8.36-language/070-breaking-changes.rst)/[`060`](solidity-0.8.36-language/060-breaking-changes.rst)/[`050`](solidity-0.8.36-language/050-breaking-changes.rst)) — per-major breaking changes.
- [`ir-breaking-changes.rst`](solidity-0.8.36-language/ir-breaking-changes.rst) — legacy vs `via_ir` codegen differences.
- [`smtchecker.rst`](solidity-0.8.36-language/smtchecker.rst) — SMTChecker formal verification.
- [`grammar.rst`](solidity-0.8.36-language/grammar.rst) + [`SolidityParser.g4`](solidity-0.8.36-language/grammar/SolidityParser.g4) / [`SolidityLexer.g4`](solidity-0.8.36-language/grammar/SolidityLexer.g4) — the ANTLR grammar (ground truth for syntax).

### Meta / non-technical
[`index.rst`](solidity-0.8.36-language/index.rst), [`installing-solidity.rst`](solidity-0.8.36-language/installing-solidity.rst), [`resources.rst`](solidity-0.8.36-language/resources.rst), [`language-influences.rst`](solidity-0.8.36-language/language-influences.rst), [`style-guide.rst`](solidity-0.8.36-language/style-guide.rst) (naming/whitespace half), [`contributing.rst`](solidity-0.8.36-language/contributing.rst), [`brand-guide.rst`](solidity-0.8.36-language/brand-guide.rst), [`credits-and-attribution.rst`](solidity-0.8.36-language/credits-and-attribution.rst).

### External standards — EIPs / ERCs (https://eips.ethereum.org)

The **canonical standards registry: https://eips.ethereum.org** (browse `/EIPS/eip-N`).
The Solidity docs above give language semantics; the EIP/ERC is the normative spec for
the *interface and behaviour* you implement. Standards this skill's guides/libraries touch:

- **Token / interface standards** — [ERC-20](https://eips.ethereum.org/EIPS/eip-20), [ERC-721](https://eips.ethereum.org/EIPS/eip-721), [ERC-1155](https://eips.ethereum.org/EIPS/eip-1155), [ERC-165](https://eips.ethereum.org/EIPS/eip-165) (interface detection), [ERC-4626](https://eips.ethereum.org/EIPS/eip-4626) (vaults), [ERC-2612](https://eips.ethereum.org/EIPS/eip-2612)/[ERC-2098](https://eips.ethereum.org/EIPS/eip-2098) (permit/signatures).
- **Storage & proxies** — [ERC-7201](https://eips.ethereum.org/EIPS/eip-7201) (namespaced storage; the `erc7201` builtin), [ERC-1967](https://eips.ethereum.org/EIPS/eip-1967) (proxy slots), [ERC-2535](https://eips.ethereum.org/EIPS/eip-2535) (Diamonds), [EIP-1153](https://eips.ethereum.org/EIPS/eip-1153) (transient storage).
- **EVM / opcodes** — [EIP-7939](https://eips.ethereum.org/EIPS/eip-7939) (`clz`), [EIP-5656](https://eips.ethereum.org/EIPS/eip-5656) (`mcopy`), [EIP-2930](https://eips.ethereum.org/EIPS/eip-2930) (access lists), [EIP-4788](https://eips.ethereum.org/EIPS/eip-4788) (beacon root), [EIP-4844](https://eips.ethereum.org/EIPS/eip-4844) (blobs), [EIP-2935](https://eips.ethereum.org/EIPS/eip-2935) (historical block hashes), [RIP-7212](https://eips.ethereum.org/EIPS/eip-7212) (P256 precompile).
- **Signing / meta-tx** — [EIP-712](https://eips.ethereum.org/EIPS/eip-712) (typed data), [ERC-4337](https://eips.ethereum.org/EIPS/eip-4337) (account abstraction), [ERC-8117](https://eips.ethereum.org/EIPS/eip-8117) (compact anti-poisoning address display).

> Foundry tooling (build/test/deploy/lint of contracts written this way):
> `references/foundry-book/INDEX.md` and the sibling `references/*.md`
> (`testing.md`, `patterns.md`, `security.md`, `gas-optimization.md`, `deployment.md`, `linting.md`, `configuration.md`).

## Checklist

- [ ] SPDX first, then pragma, then imports.
- [ ] Interfaces → libraries → contracts (file level).
- [ ] Inside a contract: types → state vars → events → errors → modifiers → functions.
- [ ] Functions: constructor → receive → fallback → external → public → internal → private.
- [ ] `view`/`pure` last within each visibility group.
- [ ] Signature keywords: visibility → mutability → virtual → override → custom modifiers.
- [ ] `forge fmt` for spacing; `forge lint` for the rest.
