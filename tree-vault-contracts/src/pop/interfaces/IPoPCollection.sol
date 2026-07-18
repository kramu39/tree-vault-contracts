// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../libraries/PoPStructs.sol";

interface IPoPCollection {
    function exists(uint256 collectionId) external view returns (bool);

    function incrementGrowthCount(uint256 collectionId) external;

    function updateCoverImage(uint256 collectionId, string calldata imageURI) external;

    function getCollection(uint256 collectionId) external view returns (PoPStructs.Collection memory collection);

    function isCollectionOwner(uint256 collectionId, address user) external view returns (bool);
}
