// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./TreeVault3.t.sol";

contract LockedSavingsTest is TreeVaultTest {
    /*//////////////////////////////////////////////////////////////
                        CREATE LOCKS
    //////////////////////////////////////////////////////////////*/

    function test_Create15DayLock() public {
        vm.prank(alice);

        vault.lockSavings(address(USDm), 50e18, 15 days);

        assertEq(vault.getLockedBalance(alice), 50e18);

        uint256[] memory ids = vault.getUserLockIds(alice);

        assertEq(ids.length, 1);

        TreeVault.LockedPosition memory position = vault.getLockedPosition(alice, ids[0]);

        assertEq(position.amount, 50e18);
        assertEq(position.claimed, false);
    }

    function test_Create30DayLock() public {
        vm.prank(alice);

        vault.lockSavings(address(USDm), 20e18, 30 days);

        assertEq(vault.getLockedBalance(alice), 20e18);
    }

    function test_CreateMultipleLocks() public {
        vm.startPrank(alice);

        vault.lockSavings(address(USDm), 10e18, 15 days);

        vault.lockSavings(address(EURm), 5e18, 30 days);

        vm.stopPrank();

        assertEq(vault.getLockedBalance(alice), 15e18);
    }

    /*//////////////////////////////////////////////////////////////
                    INVALID LOCKS
    //////////////////////////////////////////////////////////////*/

    function test_RevertInvalidDuration() public {
        vm.prank(alice);

        vm.expectRevert(TreeVault.TreeVault__InvalidLockDuration.selector);

        vault.lockSavings(address(USDm), 10e18, 10 days);
    }

    function test_RevertZeroAmount() public {
        vm.prank(alice);

        vm.expectRevert(TreeVault.TreeVault__DepositTooSmall.selector);
        vault.lockSavings(address(USDm), 0, 15 days);
    }

    function test_RevertUnsupportedStablecoin() public {
        ERC20Mock fake = new ERC20Mock();

        fake.mint(alice, 100e18);

        vm.startPrank(alice);

        fake.approve(address(vault), type(uint256).max);

        vm.expectRevert(TreeVault.TreeVault__UnsupportedStablecoin.selector);

        vault.lockSavings(address(fake), 10e18, 15 days);

        vm.stopPrank();
    }

    /*//////////////////////////////////////////////////////////////
                        CLAIM LOCKS
    //////////////////////////////////////////////////////////////*/

    function test_CannotClaimBeforeUnlock() public {
        vm.startPrank(alice);

        uint256 lockId = vault.lockSavings(address(USDm), 50e18, 15 days);

        vm.expectRevert(TreeVault.TreeVault__LockNotMatured.selector);

        vault.claimLockedSavings(lockId);

        vm.stopPrank();
    }

    function test_ClaimAfter15Days() public {
        vm.startPrank(alice);

        uint256 lockId = vault.lockSavings(address(USDm), 50e18, 15 days);

        vm.warp(block.timestamp + 16 days);

        vault.claimLockedSavings(lockId);

        vm.stopPrank();

        assertEq(vault.getLockedBalance(alice), 0);
    }

    function test_CannotClaimTwice() public {
        vm.startPrank(alice);

        uint256 lockId = vault.lockSavings(address(USDm), 10e18, 15 days);

        vm.warp(block.timestamp + 15 days + 1);

        vault.claimLockedSavings(lockId);

        vm.expectRevert(TreeVault.TreeVault__LockAlreadyClaimed.selector);

        vault.claimLockedSavings(lockId);

        vm.stopPrank();
    }

    /*//////////////////////////////////////////////////////////////
                        ACCOUNTING
    //////////////////////////////////////////////////////////////*/

    function test_LockedSavingsIncreaseTotalSaved() public {
        vm.prank(alice);

        vault.lockSavings(address(USDm), 50e18, 30 days);

        (uint256 totalSaved,,,,,) = vault.getUserData(alice);
        assertEq(totalSaved, 50e18);
    }

    function test_ClaimLockedSavingsUpdatesTotals() public {
        vm.startPrank(alice);

        uint256 lockId = vault.lockSavings(address(USDm), 50e18, 15 days);

        vm.warp(block.timestamp + 16 days);

        vault.claimLockedSavings(lockId);

        vm.stopPrank();

        (uint256 totalSaved,,,,,) = vault.getUserData(alice);

        assertEq(totalSaved, 0);

        assertEq(vault.getLockedBalance(alice), 0);
    }
}
