// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./TreeVault3.t.sol";

contract RewardsTest is TreeVaultTest {
    /*//////////////////////////////////////////////////////////////
                            REWARDS
    //////////////////////////////////////////////////////////////*/

    function test_RewardGeneratedOnDeposit() public {
        vm.prank(alice);

        vault.deposit(address(USDm), 10e18);

        (,,, uint256 pendingRewards,,) = vault.getUserData(alice);

        assertGt(pendingRewards, 0);
    }

    function test_NoRewardBelowMinimumRewardDeposit() public {
        vm.prank(alice);

        vault.deposit(address(USDm), 0.5e18);

        (,,, uint256 pendingRewards,,) = vault.getUserData(alice);

        assertEq(pendingRewards, 0);
    }

    function test_ClaimRewardsAfterUnlock() public {
        vm.startPrank(alice);

        vault.deposit(address(USDm), 10e18);

        (,,, uint256 reward,, uint256 unlockTime) = vault.getUserData(alice);

        vm.warp(unlockTime + 1);

        uint256 balanceBefore = celo.balanceOf(alice);

        vault.claimRewards();

        uint256 balanceAfter = celo.balanceOf(alice);

        assertEq(balanceAfter - balanceBefore, reward);

        vm.stopPrank();
    }

    function test_CannotClaimRewardsEarly() public {
        vm.startPrank(alice);

        vault.deposit(address(USDm), 10e18);

        vm.expectRevert(TreeVault.TreeVault__RewardsStillLocked.selector);

        vault.claimRewards();

        vm.stopPrank();
    }

    function test_CannotClaimWithoutRewards() public {
        vm.prank(alice);

        vm.expectRevert(TreeVault.TreeVault__NoPendingRewards.selector);

        vault.claimRewards();
    }

    /*//////////////////////////////////////////////////////////////
                            STREAKS
    //////////////////////////////////////////////////////////////*/

    function test_StreakStartsAtOne() public {
        vm.prank(alice);

        vault.deposit(address(USDm), 10e18);

        (,, uint8 streak,,,) = vault.getUserData(alice);

        assertEq(streak, 1);
    }

    function test_StreakIncreasesDaily() public {
        vm.startPrank(alice);

        vault.deposit(address(USDm), 10e18);

        vm.warp(block.timestamp + 1 days);

        vault.deposit(address(USDm), 10e18);

        (,, uint8 streak,,,) = vault.getUserData(alice);

        assertEq(streak, 2);

        vm.stopPrank();
    }

    function test_StreakResetsAfterThreeDays() public {
        vm.startPrank(alice);

        vault.deposit(address(USDm), 10e18);

        vm.warp(block.timestamp + 4 days);

        vault.deposit(address(USDm), 10e18);

        (,, uint8 streak,,,) = vault.getUserData(alice);

        assertEq(streak, 1);

        vm.stopPrank();
    }

    /*//////////////////////////////////////////////////////////////
                        TREE LEVELS
    //////////////////////////////////////////////////////////////*/

    function test_LevelOneReached() public {
        vm.prank(alice);

        vault.deposit(address(USDm), 5e18);

        (, uint8 level,,,,) = vault.getUserData(alice);

        assertEq(level, 1);
    }

    function test_LevelTwoReached() public {
        vm.prank(alice);

        vault.deposit(address(USDm), 20e18);

        (, uint8 level,,,,) = vault.getUserData(alice);

        assertEq(level, 2);
    }

    function test_LevelDropsAfterWithdrawal() public {
        vm.startPrank(alice);

        vault.deposit(address(USDm), 20e18);

        vault.withdraw(address(USDm), 18e18);

        (, uint8 level,,,,) = vault.getUserData(alice);

        assertEq(level, 0);

        vm.stopPrank();
    }

    /*//////////////////////////////////////////////////////////////
                        REWARD POOL
    //////////////////////////////////////////////////////////////*/

    function test_RewardPoolDecreasesAfterClaim() public {
        vm.startPrank(alice);

        vault.deposit(address(USDm), 10e18);

        (,,,,, uint256 unlockTime) = vault.getUserData(alice);

        uint256 beforeBalance = celo.balanceOf(address(vault));

        vm.warp(unlockTime + 1);

        vault.claimRewards();

        uint256 afterBalance = celo.balanceOf(address(vault));

        assertLt(afterBalance, beforeBalance);

        vm.stopPrank();
    }

    function test_RewardResetAfterClaim() public {
        vm.startPrank(alice);

        vault.deposit(address(USDm), 10e18);

        (,,,,, uint256 unlockTime) = vault.getUserData(alice);

        vm.warp(unlockTime + 1);

        vault.claimRewards();

        (,,, uint256 pendingRewards,,) = vault.getUserData(alice);

        assertEq(pendingRewards, 0);

        vm.stopPrank();
    }
}
