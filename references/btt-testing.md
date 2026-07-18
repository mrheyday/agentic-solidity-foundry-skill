# BTT (Branching Tree Technique) testing

A structured way to design and name tests, used by production protocols (e.g. Sablier)
and tooled by [`bulloak`](https://github.com/alexfertel/bulloak) (`cargo install bulloak`
or see its releases). Complements — doesn't replace — the unit/fuzz/invariant guidance in
`testing.md`: BTT is about *designing the test tree before writing code*, so branches
aren't missed and test names stay self-documenting.

## The idea

For each function under test, write a plain-text `.tree` file enumerating every branch
of behavior (guard reverts first, then business-logic paths), then generate the `.t.sol`
skeleton **from the tree** so the test file's structure is provably in sync with the
spec.

```text
Withdraw.tree
├── when the caller is not the position owner
│  └── it should revert
├── when the amount is zero
│  └── it should revert
├── when the amount exceeds the position balance
│  └── it should revert
└── when the withdrawal is valid
   ├── it should decrease the position balance
   ├── it should transfer the tokens to the caller
   └── it should emit a {Withdrawn} event
```

**Ordering:** guard-condition reverts (access control, null/zero checks, delegatecall
guards) come first, business-logic branches after — mirrors the Checks-Effects-
Interactions order in `contract-style.md`.

## Tooling

```bash
# Generate the .t.sol skeleton from a .tree spec (won't overwrite an existing file
# unless -w; --skip-modifiers if you don't want when/given auto-converted to modifiers)
bulloak scaffold -wf --skip-modifiers --format-descriptions test/Withdraw.tree

# Verify the .t.sol is still in sync with the .tree spec (run this in CI)
bulloak check --skip-modifiers test/Withdraw.tree
```

**Formatting rules bulloak is strict about:**
- No trailing periods on `it` branch lines — `--format-descriptions` adds the correct
  formatting when scaffolding; hand-written trees should match.
- Indent each child `├──`/`└──` to align under the parent's content, not a fixed
  4-space tab — misalignment breaks the parser.
- A generated test function must never carry a modifier with the same name as the
  function itself (redundant — `bulloak check` flags this).

## Directory convention

```
test/
  integration/
    concrete/
      withdraw/            # kebab-case of the function name
        Withdraw.tree
        Withdraw.t.sol      # root contract: Withdraw_Integration_Concrete_Test
```

Root test-contract naming: `{FunctionName}_{Integration|Unit}_{Concrete|Fuzz}_Test` —
gives every test file a name that states exactly what it's testing and how, without
opening it.

## When to reach for this vs. plain unit tests

- **Use BTT** for any function with more than ~3 branches (multiple guards + multiple
  outcomes) — the tree forces you to enumerate every path before writing assertions,
  and `bulloak check` catches drift when the function changes later.
- **Plain `test_X`/`test_RevertWhen_X`** (as in `testing.md` and the starter) is fine for
  simple functions with one or two branches — BTT's overhead isn't worth it there.
- Fuzz and invariant tests sit outside the tree (they're property-based, not branch-based)
  — keep using `testFuzz_*`/`invariant_*` for those regardless of whether the contract
  also has a BTT concrete-test suite.

## See also
`testing.md` (unit/fuzz/invariant fundamentals), `contract-style.md` (CEI ordering that
BTT's guard-first branch ordering mirrors), `templates/foundry-starter/` (uses plain
naming — a good BTT candidate if you extend it with a function that has many branches).
