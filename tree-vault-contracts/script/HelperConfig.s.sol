// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract HelperConfig {
    struct NetworkConfig {
        address celo;
        address[] stablecoins;
    }

    function getCeloMainnetConfig() external pure returns (NetworkConfig memory config) {
        address[] memory supported = new address[](6);

        // Mento USD
        supported[0] = 0x765DE816845861e75A25fCA122bb6898B8B1282a;

        // Mento EUR
        supported[1] = 0xD8763CBa276a3738E6DE85b4b3bF5FDed6D6cA73;

        // Mento KES
        supported[2] = 0x456a3D042C0DbD3db53D5489e98dFb038553B0d0;

        // Mento XOF
        supported[3] = 0x73F93dcc49cB8A239e2032663e9475dd5ef29A08;

        // USDC
        supported[4] = 0xcebA9300f2b948710d2653dD7B07f33A8B32118C;

        // USDT
        supported[5] = 0x48065fbBE25f71C9282ddf5e1cD6D6A887483D5e;

        config = NetworkConfig({celo: 0x471EcE3750Da237f93B8E339c536989b8978a438, stablecoins: supported});
    }
}
