// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script,console2}
from "forge-std/Script.sol";

import {PoPCollectionNFT}
from "../src/pop/PoPCollectionNFT.sol";


contract SetGrowthContract
    is Script
{

    function run() external {

        address collectionAddress =
            vm.envAddress(
                "POP_COLLECTION"
            );

        address growthAddress =
            vm.envAddress(
                "POP_GROWTH"
            );


        vm.startBroadcast();


        PoPCollectionNFT(
            collectionAddress
        ).setGrowthContract(
            growthAddress
        );


        vm.stopBroadcast();


        console2.log("----------------");
        console2.log("LINKED SUCCESS");
        console2.log("----------------");

        console2.log(
            "Collection:"
        );

        console2.log(
            collectionAddress
        );

        console2.log(
            "Growth:"
        );

        console2.log(
            growthAddress
        );

    }

}