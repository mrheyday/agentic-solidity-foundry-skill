// SPDX-License-Identifier: MIT
pragma solidity ^0.8.36;

import {Script, console} from "forge-std/Script.sol";
import {StakingVault} from "../src/StakingVault.sol";

/// @notice Deploy script. Dry-run: `forge script script/Deploy.s.sol --rpc-url <rpc>`
///         Broadcast: add `--broadcast --verify` and set PRIVATE_KEY.
contract Deploy is Script {
    function run() external returns (StakingVault vault) {
        uint256 pk = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(pk);
        vault = new StakingVault();
        vm.stopBroadcast();
        console.log("StakingVault deployed at:", address(vault));
    }
}
