// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console2} from "forge-std/Script.sol";
import {TreeVault} from "../src/TreeVault3.sol";
import {HelperConfig} from "./HelperConfig.s.sol";

contract ConfigureTreeVault is Script {
    function run() external {
        address vaultAddress = vm.envAddress("TREE_VAULT");

        TreeVault vault = TreeVault(vaultAddress);

        HelperConfig helper = new HelperConfig();

        HelperConfig.NetworkConfig memory config = helper.getCeloMainnetConfig();

        vm.startBroadcast();

        for (uint256 i; i < config.stablecoins.length; ++i) {
            vault.addSupportedStablecoin(config.stablecoins[i]);

            console2.log("Added:", config.stablecoins[i]);
        }

        vm.stopBroadcast();
    }
}
