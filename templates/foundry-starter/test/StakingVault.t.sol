// SPDX-License-Identifier: MIT
pragma solidity ^0.8.36;

import {Test} from "forge-std/Test.sol";
import {StakingVault} from "../src/StakingVault.sol";

/// Attacker that tries to re-enter withdraw() during the ETH callback.
contract Reenterer {
    StakingVault public vault;
    bool public reentered;

    constructor(StakingVault v) {
        vault = v;
    }

    function attack() external payable {
        vault.deposit{value: msg.value}();
        vault.withdraw(msg.value);
    }

    receive() external payable {
        // Attempt re-entry; the guard must make this revert, bubbling up.
        if (address(vault).balance >= msg.value) {
            reentered = true;
            vault.withdraw(msg.value);
        }
    }
}

contract StakingVaultTest is Test {
    StakingVault internal vault;
    address internal alice;
    address internal bob;

    event Deposited(address indexed account, uint256 amount);
    event Withdrawn(address indexed account, uint256 amount);

    function setUp() public {
        vault = new StakingVault();
        alice = makeAddr("alice");
        bob = makeAddr("bob");
        vm.deal(alice, 100 ether);
        vm.deal(bob, 100 ether);
    }

    // ─── Unit ──────────────────────────────────────────────────────────────

    function test_Deposit_CreditsBalanceAndEmits() public {
        vm.expectEmit(true, false, false, true);
        emit Deposited(alice, 1 ether);
        vm.prank(alice);
        vault.deposit{value: 1 ether}();

        assertEq(vault.balanceOf(alice), 1 ether);
        assertEq(vault.totalDeposited(), 1 ether);
        assertEq(address(vault).balance, 1 ether);
    }

    function test_Withdraw_ReturnsEth() public {
        vm.prank(alice);
        vault.deposit{value: 3 ether}();

        uint256 before = alice.balance;
        vm.prank(alice);
        vault.withdraw(2 ether);

        assertEq(alice.balance, before + 2 ether);
        assertEq(vault.balanceOf(alice), 1 ether);
        assertEq(vault.totalDeposited(), 1 ether);
    }

    function test_RevertWhen_DepositZero() public {
        vm.prank(alice);
        vm.expectRevert(StakingVault.ZeroAmount.selector);
        vault.deposit{value: 0}();
    }

    function test_RevertWhen_WithdrawExceedsBalance() public {
        vm.prank(alice);
        vault.deposit{value: 1 ether}();

        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(StakingVault.InsufficientBalance.selector, 1 ether, 2 ether));
        vault.withdraw(2 ether);
    }

    function test_RevertWhen_Reentrancy() public {
        // Seed other users' liquidity so the vault still holds ETH during the
        // callback — otherwise there is nothing to re-enter for and the guard
        // is never exercised.
        vm.prank(alice);
        vault.deposit{value: 5 ether}();

        Reenterer attacker = new Reenterer(vault);
        vm.deal(address(attacker), 1 ether);
        // During the ETH callback the attacker re-enters withdraw(); the transient
        // guard reverts, the callback reverts, and the whole attack reverts.
        vm.expectRevert();
        attacker.attack{value: 1 ether}();
        assertFalse(vault.balanceOf(address(attacker)) > 0);
    }

    // ─── Fuzz ──────────────────────────────────────────────────────────────

    function testFuzz_DepositThenFullWithdraw_NetsToZero(uint96 amount) public {
        amount = uint96(bound(amount, 1, 100 ether));
        vm.startPrank(alice);
        vault.deposit{value: amount}();
        assertEq(vault.balanceOf(alice), amount);
        vault.withdraw(amount);
        vm.stopPrank();

        assertEq(vault.balanceOf(alice), 0);
        assertEq(vault.totalDeposited(), 0);
        assertEq(address(vault).balance, 0);
    }

    function testFuzz_AccountingIsIsolatedPerUser(uint96 a, uint96 b) public {
        a = uint96(bound(a, 1, 100 ether));
        b = uint96(bound(b, 1, 100 ether));
        vm.prank(alice);
        vault.deposit{value: a}();
        vm.prank(bob);
        vault.deposit{value: b}();

        assertEq(vault.balanceOf(alice), a);
        assertEq(vault.balanceOf(bob), b);
        assertEq(vault.totalDeposited(), uint256(a) + b);
    }
}
