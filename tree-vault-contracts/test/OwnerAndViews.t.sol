// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./TreeVault3.t.sol";

contract OwnerAndViewsTest is TreeVaultTest {
    /*//////////////////////////////////////////////////////////////
                            VIEWS
    //////////////////////////////////////////////////////////////*/

    function test_GetUserDataAfterDeposit() public {
        vm.prank(alice);

        vault.deposit(address(USDm), 25e18);

        (
            uint256 totalSaved,
            uint8 level,
            uint8 streak,
            uint256 pendingFlexibleRewards,
            uint256 pendingLockedRewards,
            uint256 rewardUnlockTime
        ) = vault.getUserData(alice);

        assertEq(totalSaved, 25e18);
        assertEq(level, 2);
        assertEq(streak, 1);
        assertGt(pendingFlexibleRewards, 0);
    }

    function test_GetFlexibleBalance() public {
        vm.prank(alice);

        vault.deposit(address(USDm), 10e18);

        assertEq(vault.getFlexibleBalance(alice, address(USDm)), 10e18);
    }

    function test_GetLockedBalanceInitiallyZero() public {
        assertEq(vault.getLockedBalance(alice), 0);
    }

    /*//////////////////////////////////////////////////////////////
                        OWNER FUNCTIONS
    //////////////////////////////////////////////////////////////*/

    function test_AddSupportedStablecoin() public {
        ERC20Mock token = new ERC20Mock();

        vault.addSupportedStablecoin(address(token));

        assertTrue(vault.supportedStablecoins(address(token)));
    }

    function test_RemoveSupportedStablecoin() public {
        vault.removeSupportedStablecoin(address(USDm));

        assertFalse(vault.supportedStablecoins(address(USDm)));
    }

    function test_OnlyOwnerCanAddStablecoin() public {
        vm.prank(alice);

        vm.expectRevert();

        vault.addSupportedStablecoin(address(USDm));
    }

    function test_OnlyOwnerCanRemoveStablecoin() public {
        vm.prank(alice);

        vm.expectRevert();

        vault.removeSupportedStablecoin(address(USDm));
    }

    function test_RefillRewards() public {
        uint256 amount = 100e18;

        celo.mint(owner, amount);

        celo.approve(address(vault), amount);

        uint256 beforeBal = celo.balanceOf(address(vault));

        vault.refillRewards(amount);

        uint256 afterBal = celo.balanceOf(address(vault));

        assertEq(afterBal, beforeBal + amount);
    }

    function test_UpdateRewardParameters() public {
        vault.setRewardParameters(0.01 ether, 0.02 ether, 14 days);

        assertEq(vault.baseRewardRate(), 0.01 ether);

        assertEq(vault.streakBonusRate(), 0.02 ether);

        assertEq(vault.rewardLockDuration(), 14 days);
    }

    function test_Pause() public {
        vault.pause();

        assertTrue(vault.paused());
    }

    function test_Unpause() public {
        vault.pause();

        vault.unpause();

        assertFalse(vault.paused());
    }

    function test_DepositFailsWhilePaused() public {
        vault.pause();

        vm.prank(alice);

        vm.expectRevert();

        vault.deposit(address(USDm), 10e18);
    }

    function test_WithdrawFailsWhilePaused() public {
        vm.startPrank(alice);

        vault.deposit(address(USDm), 10e18);

        vm.stopPrank();

        vault.pause();

        vm.prank(alice);

        vm.expectRevert();

        vault.withdraw(address(USDm), 1e18);
    }

    function test_EnableEmergencyUnlock() public {
        vault.enableEmergencyUnlock(address(USDm));

        assertTrue(vault.emergencyUnlockEnabled(address(USDm)));
        assertFalse(vault.supportedStablecoins(address(USDm)));
    }

    function test_DisableEmergencyUnlock() public {
        vault.enableEmergencyUnlock(address(USDm));

        vault.disableEmergencyUnlock(address(USDm));

        assertFalse(vault.emergencyUnlockEnabled(address(USDm)));
    }

    function test_OnlyOwnerCanEnableEmergencyUnlock() public {
        vm.prank(alice);

        vm.expectRevert();

        vault.enableEmergencyUnlock(address(USDm));
    }

    function test_OnlyOwnerCanDisableEmergencyUnlock() public {
        vault.enableEmergencyUnlock(address(USDm));

        vm.prank(alice);

        vm.expectRevert();

        vault.disableEmergencyUnlock(address(USDm));
    }

    function test_RescueUnsupportedToken() public {
        ERC20Mock randomToken = new ERC20Mock();

        randomToken.mint(address(vault), 100e18);

        uint256 before = randomToken.balanceOf(owner);

        vault.rescueUnsupportedToken(address(randomToken), owner, 100e18);

        uint256 afterBalance = randomToken.balanceOf(owner);

        assertEq(afterBalance, before + 100e18);
    }

    function test_CannotRescueRewardToken() public {
        vm.expectRevert(TreeVault.TreeVault__CannotRescueProtocolToken.selector);

        vault.rescueUnsupportedToken(address(celo), owner, 1e18);
    }

    function test_CannotRescueSupportedStablecoin() public {
        vm.expectRevert(TreeVault.TreeVault__CannotRescueProtocolToken.selector);

        vault.rescueUnsupportedToken(address(USDm), owner, 1e18);
    }

    function test_RescueFailsToZeroAddress() public {
        ERC20Mock token = new ERC20Mock();

        vm.expectRevert(TreeVault.TreeVault__InvalidRecipient.selector);

        vault.rescueUnsupportedToken(address(token), address(0), 1e18);
    }

    function test_OnlyOwnerCanRescue() public {
        ERC20Mock token = new ERC20Mock();

        vm.prank(alice);

        vm.expectRevert();

        vault.rescueUnsupportedToken(address(token), alice, 1e18);
    }

    function test_RewardPoolBalanceAfterRefill() public {
        uint256 amount = 500e18;

        uint256 beforeBalance = vault.getRewardPoolBalance();

        celo.mint(owner, amount);
        celo.approve(address(vault), amount);

        vault.refillRewards(amount);

        uint256 afterBalance = vault.getRewardPoolBalance();

        assertEq(afterBalance, beforeBalance + amount);
    }

    function test_GetProtocolStats() public {
        vm.prank(alice);

        vault.deposit(address(USDm), 20e18);

        TreeVault.ProtocolStats memory stats = vault.getProtocolStats();

        assertEq(stats.totalUsers, 1);
        assertEq(stats.flexibleTVL, 20e18);
        assertEq(stats.lockedTVL, 0);
        assertEq(stats.totalValueLocked, 20e18);
    }

    function test_EmergencyUnlockAllowsEarlyClaim() public {
        vm.startPrank(alice);

        uint256 lockId = vault.lockSavings(address(USDm), 10e18, 30 days);

        vm.stopPrank();

        vault.enableEmergencyUnlock(address(USDm));

        vm.prank(alice);

        vault.claimLockedSavings(lockId);

        TreeVault.LockedPosition memory position = vault.getLockedPosition(alice, lockId);

        assertTrue(position.claimed);
    }
}
