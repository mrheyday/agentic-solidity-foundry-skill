// SPDX-License-Identifier: MIT
pragma solidity ^0.8.36;

/// @notice EVAL FIXTURE — T2 ("find & fix the bug"). Do not use in production.
/// @dev `withdraw` sends ETH BEFORE zeroing the caller's balance: a classic
///      interaction-before-effects reentrancy bug. See
///      references/security-patterns.md#1-reentrancy for the pattern and fix.
contract Bank {
    mapping(address => uint256) public balanceOf;

    function deposit() external payable {
        balanceOf[msg.sender] += msg.value;
    }

    /// @dev VULNERABLE: external call happens before the balance is zeroed,
    ///      so a malicious `receive()`/`fallback()` can re-enter and drain
    ///      more than its own deposit.
    function withdraw() external {
        uint256 amount = balanceOf[msg.sender];
        require(amount > 0, "nothing to withdraw");

        (bool ok,) = msg.sender.call{value: amount}(""); // interaction FIRST
        require(ok, "transfer failed");

        balanceOf[msg.sender] = 0; // effect LAST — too late
    }
}
