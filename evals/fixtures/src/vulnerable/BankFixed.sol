// SPDX-License-Identifier: MIT
pragma solidity ^0.8.36;

/// @notice EVAL FIXTURE — the reference fix for T2's Bank.sol. Checks-effects-
///         interactions: the balance is zeroed BEFORE the external call, so a
///         reentrant `withdraw()` sees `amount == 0` and reverts immediately.
contract BankFixed {
    mapping(address => uint256) public balanceOf;

    function deposit() external payable {
        balanceOf[msg.sender] += msg.value;
    }

    function withdraw() external {
        uint256 amount = balanceOf[msg.sender];
        require(amount > 0, "nothing to withdraw");

        balanceOf[msg.sender] = 0; // effect FIRST

        (bool ok,) = msg.sender.call{value: amount}(""); // interaction LAST
        require(ok, "transfer failed");
    }
}
