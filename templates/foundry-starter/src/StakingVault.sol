// SPDX-License-Identifier: MIT
pragma solidity ^0.8.36;

/// @title StakingVault
/// @notice Minimal, security-hardened ETH vault used as the skill's reference
///         starter: custom errors, checks-effects-interactions, a transient
///         reentrancy guard, and full unit/fuzz/invariant test coverage.
/// @dev Element order follows `references/contract-style.md`
///      (types → state → events → errors → modifiers → functions;
///       functions: constructor → receive → external → public → internal → private,
///       view/pure last).
contract StakingVault {
    // ─── State ───────────────────────────────────────────────────────────────
    /// @dev Transient (EIP-1153) reentrancy flag — auto-cleared each tx. Needs cancun+.
    bool private transient _locked;

    /// @notice Per-account deposited balance.
    mapping(address account => uint256 balance) public balanceOf;

    /// @notice Sum of all balances; MUST always equal this contract's ETH balance.
    uint256 public totalDeposited;

    // ─── Events ──────────────────────────────────────────────────────────────
    event Deposited(address indexed account, uint256 amount);
    event Withdrawn(address indexed account, uint256 amount);

    // ─── Errors ──────────────────────────────────────────────────────────────
    error ZeroAmount();
    error InsufficientBalance(uint256 available, uint256 requested);
    error TransferFailed();
    error Reentrancy();

    // ─── Modifiers ───────────────────────────────────────────────────────────
    modifier nonReentrant() {
        require(!_locked, Reentrancy());
        _locked = true;
        _;
        _locked = false;
    }

    // ─── Functions ───────────────────────────────────────────────────────────

    /// @notice Deposit ETH into the vault.
    function deposit() external payable {
        require(msg.value != 0, ZeroAmount());
        balanceOf[msg.sender] += msg.value;
        totalDeposited += msg.value;
        emit Deposited(msg.sender, msg.value);
    }

    /// @notice Withdraw `amount` of ETH. Reentrancy-guarded; checks-effects-interactions.
    /// @param amount Wei to withdraw; must be > 0 and <= caller balance.
    function withdraw(uint256 amount) external nonReentrant {
        // Checks
        uint256 bal = balanceOf[msg.sender];
        require(amount != 0, ZeroAmount());
        require(amount <= bal, InsufficientBalance(bal, amount));

        // Effects (state updated BEFORE the external call)
        balanceOf[msg.sender] = bal - amount;
        totalDeposited -= amount;
        emit Withdrawn(msg.sender, amount);

        // Interactions (last). Safe: state is updated above (CEI) and the
        // transient `nonReentrant` guard is active for the whole call, so the
        // reentrancy-eth/low-level-calls notes are false positives here. `.call`
        // is the recommended way to forward ETH (no 2300-gas stipend).
        // forge-lint: disable-next-line(reentrancy-eth, low-level-calls)
        (bool ok,) = msg.sender.call{value: amount}("");
        require(ok, TransferFailed());
    }
}
