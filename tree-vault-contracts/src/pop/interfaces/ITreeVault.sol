// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title ITreeVault
/// @notice Interface used by the Proof of Plant contracts to read user saving data.
interface ITreeVault {
    function getUserData(address account)
        external
        view
        returns (
            uint256 totalSaved,
            uint8 treeLevel,
            uint8 streak,
            uint256 pendingFlexibleRewards,
            uint256 pendingLockedRewards,
            uint256 rewardUnlockTime
        );
}
