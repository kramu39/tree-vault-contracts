// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../../src/pop/interfaces/ITreeVault.sol";

contract MockTreeVault is ITreeVault {
    function getUserData(address)
        external
        view
        override
        returns (
            uint256 totalSaved,
            uint8 treeLevel,
            uint8 streak,
            uint256 pendingFlexibleRewards,
            uint256 pendingLockedRewards,
            uint256 rewardUnlockTime
        )
    {
        return (100 ether, 5, 10, 20 ether, 5 ether, block.timestamp + 7 days);
    }
}
