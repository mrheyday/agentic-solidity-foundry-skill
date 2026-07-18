// SPDX-License-Identifier: MIT
pragma solidity ^0.8.36;

interface IERC20 {
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

/// @notice EVAL FIXTURE — T5 ("audit this contract"). Do not use in production.
/// @dev A simple staking contract that accrues rewards over time.
contract Staking {
    IERC20 public immutable stakingToken;
    IERC20 public immutable rewardToken;

    uint256 public totalStaked;
    mapping(address => uint256) public stakedOf;
    mapping(address => uint256) public rewardDebt;
    uint256 public rewardPerTokenStored;
    uint256 public constant REWARD_RATE = 1e15; // reward units per second per token, scaled 1e18

    uint256 public lastUpdateTime;

    constructor(IERC20 _stakingToken, IERC20 _rewardToken) {
        stakingToken = _stakingToken;
        rewardToken = _rewardToken;
        lastUpdateTime = block.timestamp;
    }

    function _updateReward() internal {
        if (totalStaked > 0) {
            uint256 elapsed = block.timestamp - lastUpdateTime;
            rewardPerTokenStored += (elapsed * REWARD_RATE) / totalStaked;
        }
        lastUpdateTime = block.timestamp;
    }

    /// @notice Stake `amount` of `stakingToken`.
    function stake(uint256 amount) external {
        require(amount > 0, "zero amount");
        _updateReward();

        stakingToken.transferFrom(msg.sender, address(this), amount);

        stakedOf[msg.sender] += amount;
        totalStaked += amount;
        rewardDebt[msg.sender] = stakedOf[msg.sender] * rewardPerTokenStored;
    }

    /// @notice Withdraw `amount` of previously staked tokens.
    function withdraw(uint256 amount) external {
        require(amount <= stakedOf[msg.sender], "exceeds stake");
        _updateReward();

        stakedOf[msg.sender] -= amount;
        totalStaked -= amount;
        rewardDebt[msg.sender] = stakedOf[msg.sender] * rewardPerTokenStored;

        stakingToken.transfer(msg.sender, amount);
    }

    /// @notice Claim accrued reward tokens.
    function claimReward() external {
        _updateReward();
        uint256 owed = stakedOf[msg.sender] * rewardPerTokenStored - rewardDebt[msg.sender];
        rewardDebt[msg.sender] = stakedOf[msg.sender] * rewardPerTokenStored;
        if (owed > 0) {
            rewardToken.transfer(msg.sender, owed);
        }
    }
}
