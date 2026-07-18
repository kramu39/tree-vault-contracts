// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title PoPErrors
/// @notice Custom errors used throughout the TreeVault PoP contracts.
library PoPErrors {
    error ZeroAddress();
    error EmptyString();

    error CollectionNotFound();
    error CollectionInactive();
    error NotCollectionOwner();

    error GrowthNotFound();

    error InvalidImageURI();
    error InvalidMetadataURI();

    error InvalidSpecies();

    error GrowthAlreadyUploadedToday();

    error InvalidDayNumber();

    error UnauthorizedVerifier();

    error AlreadyVerified();

    error InvalidVerificationStatus();

    error InvalidTreeVault();

    error InvalidCollection();
}
