// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract HelperConfigPoP {
    struct PoPConfig {
        address treeVault;
        address owner;
    }

    function getCeloMainnetConfig()
        external
        pure
        returns (PoPConfig memory config)
    {
        config = PoPConfig({
            treeVault: 0xBF9eA5ee08DB15F85f0b69abe32C0569a088094c,
            owner: 0x8cBb135D04C2D976f014e4F32D9f0F9d18AEbc5c
        });
    }
}