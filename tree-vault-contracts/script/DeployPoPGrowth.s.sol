// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script,console2} from "forge-std/Script.sol";

import {PoPGrowthNFT} from "../src/pop/PoPGrowthNFT.sol";

import {HelperConfigPoP}
from "./HelperConfigPoP.s.sol";


contract DeployPoPGrowth is Script {

    function run()
        external
        returns(PoPGrowthNFT growth)
    {

        HelperConfigPoP helper =
            new HelperConfigPoP();

        HelperConfigPoP.PoPConfig
            memory config =
                helper.getCeloMainnetConfig();


        address collectionAddress =
            vm.envAddress(
                "POP_COLLECTION"
            );


        vm.startBroadcast();


        growth = new PoPGrowthNFT(

            collectionAddress,
            config.treeVault,
            config.owner

        );


        vm.stopBroadcast();


        console2.log("---------------------");
        console2.log("PoP Growth Deployed");
        console2.log("---------------------");

        console2.log(
            address(growth)
        );

    }
}