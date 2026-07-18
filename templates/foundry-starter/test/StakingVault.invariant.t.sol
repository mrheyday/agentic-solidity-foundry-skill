// SPDX-License-Identifier: MIT
pragma solidity ^0.8.36;

import {Test} from "forge-std/Test.sol";
import {StakingVault} from "../src/StakingVault.sol";

/// Handler: bounded, revert-tolerant actions over a small set of actors. The
/// fuzzer drives these; the invariants are asserted after each call.
contract Handler is Test {
    StakingVault public vault;
    address[] public actors;
    uint256 public ghostDeposited; // sum of net deposits the handler intended

    constructor(StakingVault v) {
        vault = v;
        for (uint256 i; i < 4; ++i) {
            address a = makeAddr(string(abi.encodePacked("actor", i)));
            actors.push(a);
            vm.deal(a, 1000 ether);
        }
    }

    function _actor(uint256 seed) internal view returns (address) {
        return actors[seed % actors.length];
    }

    function deposit(uint256 actorSeed, uint256 amount) external {
        address a = _actor(actorSeed);
        amount = bound(amount, 1, a.balance);
        vm.prank(a);
        vault.deposit{value: amount}();
        ghostDeposited += amount;
    }

    function withdraw(uint256 actorSeed, uint256 amount) external {
        address a = _actor(actorSeed);
        uint256 bal = vault.balanceOf(a);
        if (bal == 0) return;
        amount = bound(amount, 1, bal);
        vm.prank(a);
        vault.withdraw(amount);
        ghostDeposited -= amount;
    }
}

contract StakingVaultInvariantTest is Test {
    StakingVault internal vault;
    Handler internal handler;

    function setUp() public {
        vault = new StakingVault();
        handler = new Handler(vault);
        targetContract(address(handler));
    }

    /// The vault is always solvent: tracked total == actual ETH held.
    function invariant_Solvency() public view {
        assertEq(vault.totalDeposited(), address(vault).balance);
    }

    /// The contract's own accounting matches the handler's independent ghost sum.
    function invariant_GhostMatchesAccounting() public view {
        assertEq(vault.totalDeposited(), handler.ghostDeposited());
    }
}
