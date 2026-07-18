// SPDX-License-Identifier: MIT
pragma solidity ^0.8.36;

import {Test} from "forge-std/Test.sol";
import {Staking, IERC20} from "../src/target/Staking.sol";

/// A minimal ERC-20 mock, with a switch to simulate a non-standard token that
/// returns `false` on failed transfers instead of reverting (used to prove
/// planted issue 2).
contract MockToken is IERC20 {
    mapping(address => uint256) public balanceOf;
    bool public transfersDisabled;

    function mint(address to, uint256 amount) external {
        balanceOf[to] += amount;
    }

    function setTransfersDisabled(bool v) external {
        transfersDisabled = v;
    }

    function transfer(address, uint256) external view returns (bool) {
        return !transfersDisabled;
    }

    /// Non-standard: returns false instead of reverting when "disabled",
    /// and crucially never moves any balance in that case.
    function transferFrom(address, address, uint256) external view returns (bool) {
        return !transfersDisabled;
    }
}

/// Proves the two issues documented in T5_ANSWER_KEY.md are real, reproducible
/// bugs in src/target/Staking.sol — the grading oracle for a T5 submission.
contract T5_StakingTest is Test {
    MockToken internal stakeToken;
    MockToken internal rewardToken;
    Staking internal staking;

    function setUp() public {
        stakeToken = new MockToken();
        rewardToken = new MockToken();
        staking = new Staking(stakeToken, rewardToken);
    }

    /// Issue 1: with a large totalStaked relative to the reward rate, the
    /// per-token reward increment truncates to zero even though real time
    /// elapsed — stakers accrue nothing for that window.
    function test_Issue1_RewardRoundsToZero() public {
        address alice = makeAddr("alice");
        stakeToken.mint(alice, 1_000_000_000e18);
        vm.startPrank(alice);
        staking.stake(1_000_000_000e18); // large totalStaked
        vm.stopPrank();

        // A short, realistic time window: REWARD_RATE(1e15) * 1 / 1e9-scale stake
        // truncates to 0 in integer division.
        vm.warp(block.timestamp + 1);
        uint256 before = staking.rewardPerTokenStored();

        vm.prank(alice);
        staking.withdraw(0); // triggers _updateReward() with amount=0 (no-op withdraw)

        assertEq(staking.rewardPerTokenStored(), before, "expected the reward accrual to round to zero (the bug)");
    }

    /// Issue 2: a token that returns `false` (not a revert) on a failed
    /// transferFrom lets a user "stake" with zero tokens actually moved.
    function test_Issue2_FakeStakeWithNoReturnToken() public {
        stakeToken.setTransfersDisabled(true); // transferFrom now returns false, moves nothing

        address bob = makeAddr("bob");
        uint256 bankBalanceBefore = stakeToken.balanceOf(address(staking));

        vm.prank(bob);
        staking.stake(1000e18); // does NOT revert despite transferFrom "failing"

        assertEq(stakeToken.balanceOf(address(staking)), bankBalanceBefore, "no tokens actually moved into the contract");
        assertEq(staking.stakedOf(bob), 1000e18, "but the contract credited the stake anyway (the bug)");
        assertEq(staking.totalStaked(), 1000e18);
    }
}
