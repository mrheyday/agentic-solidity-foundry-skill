# Weird ERC-20 Tokens (bundled reference)

> **Source:** https://github.com/d-xo/weird-erc20 (canonical list of non-standard ERC-20 behaviours).
> The upstream README was not fetchable at bundling time (repo moved/archived); this is a local,
> attributed summary of the catalogue. See also the "Non-Standard (Weird) Token Integration" section
> in `../security.md` for the defensive patterns and Foundry mock-testing guidance.

Any contract that moves *arbitrary* ERC-20s must not assume the token follows the happy path. The
canonical "weird-erc20" catalogue documents behaviours that have caused real losses. Defend against:

| Behaviour | What breaks | Defence |
|-----------|-------------|---------|
| **Fee-on-transfer / deflationary** | `amountReceived < amountSent` | Measure `balanceAfter - balanceBefore`; never trust the input amount. |
| **Rebasing / elastic supply** | Balances change between calls (stETH, AMPL) | Don't cache balances across external calls; re-read. |
| **Missing return value** | `transfer`/`approve` return no `bool` (USDT, BNB) | Use Solady `SafeTransferLib` / OZ `SafeERC20`; never `require(token.transfer(...))`. |
| **Return `false` instead of revert** | Silent transfer failure | SafeTransferLib treats `false` as failure. |
| **Reentrant transfer hooks** | ERC-777/1363/1155 callbacks re-enter on transfer | CEI ordering + reentrancy guard, even for "just a transfer". |
| **Approval race (non-zero→non-zero)** | `approve` reverts unless reset to 0 first (USDT) | Reset to 0 then set, or `safeIncreaseAllowance`. |
| **Blocklist / pausable** | Transfers revert for reasons outside your control (USDC) | Handle the revert; don't let one token brick a batch. |
| **Low / high / variable decimals** | Precision/scaling bugs | Read `decimals()`; never hardcode 18. |
| **Double / multiple entry points** | One token at two addresses (TUSD) | Account for it in address allowlists. |
| **Flash-mintable** | Supply can spike within a tx | Don't rely on `totalSupply` as a trust signal. |
| **Revert on zero-value transfer** | `transfer(to, 0)` reverts | Guard zero-amount paths. |
| **Upgradeable** | Token logic can change post-integration | Treat external tokens as untrusted; re-validate assumptions. |

**Foundry testing:** keep hostile mock tokens in `test/` (a fee-on-transfer mock, a missing-return
mock, a reentrant-hook mock, a blocklist mock) and run the integration against them — proving safety
against adversarial tokens, not just a vanilla `MockERC20`.
