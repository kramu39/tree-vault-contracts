// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title PoPStructs
/// @notice Shared data structures used across the TreeVault Proof of Plant ecosystem.

library PoPStructs {
    /// @notice Current lifecycle status of a collection.
    enum CollectionStatus {
        Active,
        Archived
    }

    /// @notice Verification state for a growth NFT.
    enum VerificationStatus {
        Pending,
        Verified,
        Rejected
    }

    /// @notice Growth stage of the real-world plant.
    enum GrowthStage {
        Seed,
        Germinated,
        Seedling,
        Young,
        Growing,
        Mature,
        Fruiting
    }

    /// @notice Snapshot of the user's TreeVault progress when a growth NFT is minted.
    struct SavingSnapshot {
        uint256 totalSaved;
        uint8 treeLevel;
        uint8 streak;
        uint256 pendingRewards;
        uint256 snapshotTime;
    }

    /// @notice Parent NFT representing a real-world plant.
    struct Collection {
        uint256 id;

        address owner;

        string name;

        string species;

        string description;

        string coverImageURI;

        uint256 createdAt;

        uint32 totalGrowthEntries;

        CollectionStatus status;
    }

    /// @notice Child NFT representing one growth update.
    struct GrowthEntry {
        uint256 id;
        uint256 collectionId;

        string title;
        string description;
        string imageURI;

        uint256 timestamp;

        /// @notice Actual age of the plant in days since the collection was created.
        uint256 plantAgeDays;

        /// @notice Sequential upload number for this collection.
        uint32 uploadNumber;

        GrowthStage stage;

        VerificationStatus verification;

        SavingSnapshot snapshot;
    }
}
