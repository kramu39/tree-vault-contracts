// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title PoPEvents
/// @notice Events emitted across the TreeVault PoP ecosystem.
library PoPEvents {
    event CollectionCreated(uint256 indexed collectionId, address indexed owner, string name, string species);

    event CollectionUpdated(uint256 indexed collectionId);

    event CollectionArchived(uint256 indexed collectionId);

    event CollectionReactivated(uint256 indexed collectionId);

    event GrowthAdded(uint256 indexed collectionId, uint256 indexed growthId, uint256 dayNumber);

    event CoverImageUpdated(uint256 indexed collectionId, string imageURI);

    event GrowthVerified(uint256 indexed growthId);

    event GrowthRejected(uint256 indexed growthId);
}
