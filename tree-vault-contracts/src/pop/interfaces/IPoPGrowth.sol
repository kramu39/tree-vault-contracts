// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {PoPStructs} from "../libraries/PoPStructs.sol";

interface IPoPGrowth {
    function addGrowthEntry(
        uint256 collectionId,
        string calldata title,
        string calldata description,
        string calldata imageURI
    ) external returns (uint256 tokenId);

    function getGrowthEntries(uint256 collectionId) external view returns (uint256[] memory tokenIds);

    function getGrowthEntry(uint256 tokenId) external view returns (PoPStructs.GrowthEntry memory entry);

    function totalGrowthEntries(uint256 collectionId) external view returns (uint256 total);
}
