// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script,console2} from "forge-std/Script.sol";
import {PoPCollectionNFT} from "../src/pop/PoPCollectionNFT.sol";

contract DeployPoPCollection is Script {

    function run()
        external
        returns(PoPCollectionNFT collection)
    {

        vm.startBroadcast();

        collection = new PoPCollectionNFT();

        vm.stopBroadcast();

        console2.log("--------------------------");
        console2.log("PoP Collection Deployed");
        console2.log("--------------------------");
        console2.log(
            address(collection)
        );
    }
}