// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console2} from "forge-std/Script.sol";
import {TreeVault} from "../src/TreeVault3.sol";
import {HelperConfig} from "./HelperConfig.s.sol";

contract DeployTreeVault is Script {
    function run() external returns (TreeVault vault) {
        HelperConfig helper = new HelperConfig();

        HelperConfig.NetworkConfig memory config = helper.getCeloMainnetConfig();

        vm.startBroadcast();

        vault = new TreeVault(config.celo);

        vm.stopBroadcast();

        console2.log("--------------------------------");
        console2.log("TreeVault deployed");
        console2.log("--------------------------------");
        console2.log("Contract:", address(vault));
        console2.log("Reward Token:", config.celo);
    }
}
