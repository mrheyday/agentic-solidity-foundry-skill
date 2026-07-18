// SPDX-License-Identifier: MIT
pragma solidity ^0.8.36;

import {Test} from "forge-std/Test.sol";

interface IWETH {
    function deposit() external payable;
    function balanceOf(address) external view returns (uint256);
}

/// @notice Fork-test PATTERN: verify integration against a real deployed
///         contract (mainnet WETH here) rather than a mock. Gracefully SKIPS
///         (not fails) when no RPC URL is configured, so `forge test` stays
///         green offline/in CI without secrets — only `--fork-url` runs use it.
///
///         Run explicitly:
///           MAINNET_RPC_URL=<url> forge test --match-path 'test/fork/*' --fork-url $MAINNET_RPC_URL -vvv
///
///         Naming convention: `*.fork.t.sol` so CI can `--match-path 'test/fork/*'`
///         to run these separately (they need network + a fork, ordinary tests don't).
contract ExternalIntegrationForkTest is Test {
    address internal constant WETH = 0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2;

    modifier onlyIfForked() {
        // vm.activeFork() reverts with no active fork; forking outside setUp
        // (via --fork-url on the CLI) is what makes this modifier's check
        // meaningful — see the run command above.
        if (block.chainid != 1) {
            // Not mainnet-forked (no --fork-url, or forked a different chain):
            // skip rather than fail, so this file doesn't break a plain `forge test`.
            vm.skip(true);
            return;
        }
        _;
    }

    function test_WETH_DepositIncreasesBalance() public onlyIfForked {
        uint256 before = IWETH(WETH).balanceOf(address(this));
        vm.deal(address(this), 1 ether);
        IWETH(WETH).deposit{value: 1 ether}();
        assertEq(IWETH(WETH).balanceOf(address(this)), before + 1 ether);
    }

    // Accept the WETH.deposit() callback (WETH doesn't call back, but a real
    // integration receiving refunds/callbacks would need this).
    receive() external payable {}
}
