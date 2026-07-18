# Deployment security — signing, secrets, and privileged operations

`deployment.md` covers the mechanics of `forge script`/`forge create`/verification.
This is the security layer around them: how the deploying key is held, how secrets
reach CI, and how privileged post-deploy operations are governed. Read before any
mainnet deployment or any change to who can call an `onlyOwner` function.

## Never put a plaintext private key in a repo or shell history

```bash
# ❌ never
forge script script/Deploy.s.sol --private-key 0xabc123...

# ✅ .env (gitignored) + vm.envUint, or better: a hardware wallet / keystore
forge script script/Deploy.s.sol --rpc-url $RPC --broadcast
```
- `.env` MUST be in `.gitignore` (the starter's `.gitignore` already excludes it). This
  skill's own root ships a `.env.example` (placeholders only, never real values) listing
  every env var its scripts/starter reference — copy it to `.env` and fill in what you
  actually need.
- Never `cat`/`echo` a key in a command that lands in shell history or CI logs.
- If a key is ever committed or logged, treat it as burned — rotate immediately (move
  funds/ownership off it); do not just delete the commit (history + forks retain it).

## Hardware wallets (preferred for anything with real value)

```bash
# Ledger (-l / --ledger)
forge script script/Deploy.s.sol --rpc-url $RPC --ledger --broadcast
cast send $CONTRACT "setOwner(address)" $NEW_OWNER --ledger --rpc-url $RPC

# Trezor (-t / --trezor)
forge script script/Deploy.s.sol --rpc-url $RPC --trezor --broadcast
```
The device shows the transaction for physical confirmation — the private key never
touches the machine running `forge`. Default choice for any deploy that matters.
Multiple accounts on one device: see `--mnemonic-index`/`--mnemonic-derivation-path`
in `foundry-book/pages/reference/cast/mktx.mdx` (verify the exact combination with
`--ledger`/`--trezor` against `cast <subcommand> --help` before relying on it).

## Keystores (encrypted local key, no hardware device)

```bash
cast wallet import deployer --interactive     # prompts for the private key + a password, encrypts to disk
forge script script/Deploy.s.sol --rpc-url $RPC --account deployer --broadcast   # prompts for the password
cast wallet list                                # see stored accounts
```
Better than a raw `.env` key: the key is encrypted at rest and the password is
prompted interactively (not stored in shell history or CI env).

## CI: secrets, never keys, for automated deploys

- Store `PRIVATE_KEY`/RPC URLs/`ETHERSCAN_API_KEY` as **GitHub Actions secrets**
  (`${{ secrets.NAME }}`), never as repo variables or plaintext in the workflow.
- Prefer **not** giving CI a deploying key at all for privileged/mainnet operations —
  have CI produce the tx/calldata for a human (or a multisig) to review and sign instead
  (`forge script ... ` dry-run output, or a Safe transaction builder JSON).
- If CI must deploy (e.g. to a testnet on every merge), scope that key to a
  low-privilege deployer that immediately hands ownership to a multisig — never keep
  long-term admin rights on a CI-held key.
- Rotate any key CI has ever held if the workflow file, a log, or an artifact could have
  leaked it.

## Privileged operations: multisig + timelock, not an EOA

For anything an attacker (or a single compromised key) gaining control of would be
catastrophic — `owner`, upgrade authority, pausing, fee changes:

- **Multisig (Safe):** require N-of-M signers for privileged calls. Deploy behind
  a Safe from day one rather than migrating ownership later under pressure.
- **Timelock:** queue privileged calls with a delay (`TimelockController` / OZ Governor)
  so users can react (exit, flag) before a change executes. Combine with the multisig:
  the multisig proposes into the timelock; the timelock executes after the delay.
- **Never** leave `owner` as a single EOA past initial testnet bring-up. Transfer
  ownership to the multisig/timelock as one of the first post-deploy actions, and add a
  test/script assertion that it happened (`assertEq(vault.owner(), address(timelock))`).
- Emergency pause: a fast-path (single trusted signer or a short-delay path) for genuine
  incidents, separate from routine admin changes which should go through the full
  multisig+timelock flow.

## Post-deploy checklist

- [ ] Contract verified on the explorer(s) actually used by your users (`--verify`;
      consider Sourcify/Blockscout too, not just Etherscan — see `deployment.md`).
- [ ] Ownership/admin transferred off the deployer EOA to the multisig/timelock.
- [ ] The deployer key is no longer needed for anything privileged going forward.
- [ ] Deployment addresses + tx hashes recorded (commit `broadcast/` artifacts or a
      deployments manifest — not the key material).
- [ ] Monitoring/alerting wired for privileged events (ownership changes, pauses,
      large transfers) — see `automation.md` for CI/monitoring pointers.
- [ ] Storage layout diffed against the previous version if this is an upgrade
      (`scripts/storage-check.sh`).
- [ ] ABI diffed against the previous version if downstream integrators depend on it
      (`scripts/abi-diff.sh`).

## See also
`references/deployment.md` (mechanics), `references/security-patterns.md`
(access-control/signature patterns), `references/audit-mode.md` (pre-deploy review),
`references/adjacent-stacks.md` (upgradeable storage safety).
