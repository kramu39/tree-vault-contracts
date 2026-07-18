// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./TreeVault3.t.sol";

contract TreeVaultFuzzTest is TreeVaultTest {
    /*//////////////////////////////////////////////////////////////
                            DEPOSITS
    //////////////////////////////////////////////////////////////*/

    function testFuzz_DepositUSDm(uint96 amount) public {
        amount = uint96(bound(amount, 1e18, 10_000e18));

        vm.prank(alice);
        vault.deposit(address(USDm), amount);

        assertEq(vault.getFlexibleBalance(alice, address(USDm)), amount);

        (uint256 totalSaved,,,,,) = vault.getUserData(alice);

        assertEq(totalSaved, amount);
    }

    function testFuzz_DepositUSDC(uint96 amount) public {
        amount = uint96(bound(amount, 1e6, 10_000e6));

        vm.prank(alice);
        vault.deposit(address(USDC), amount);

        assertEq(vault.getFlexibleBalance(alice, address(USDC)), amount);

        (uint256 totalSaved,,,,,) = vault.getUserData(alice);

        assertEq(totalSaved, uint256(amount) * 1e12);
    }

    /*//////////////////////////////////////////////////////////////
                        WITHDRAWALS
    //////////////////////////////////////////////////////////////*/

    function testFuzz_PartialWithdraw(uint96 depositAmount, uint96 withdrawAmount) public {
        depositAmount = uint96(bound(depositAmount, 2e18, 10_000e18));
        withdrawAmount = uint96(bound(withdrawAmount, 1e18, depositAmount));

        vm.startPrank(alice);

        vault.deposit(address(USDm), depositAmount);
        vault.withdraw(address(USDm), withdrawAmount);

        vm.stopPrank();

        uint256 expected = uint256(depositAmount) - uint256(withdrawAmount);

        assertEq(vault.getFlexibleBalance(alice, address(USDm)), expected);
    }

    /*//////////////////////////////////////////////////////////////
                        MULTIPLE TOKENS
    //////////////////////////////////////////////////////////////*/

    function testFuzz_MultiStablecoinDeposits(uint96 usdm, uint96 eurm) public {
        usdm = uint96(bound(usdm, 1e18, 5000e18));
        eurm = uint96(bound(eurm, 1e18, 5000e18));

        vm.startPrank(alice);

        vault.deposit(address(USDm), usdm);
        vault.deposit(address(EURm), eurm);

        vm.stopPrank();

        assertEq(vault.getFlexibleBalance(alice, address(USDm)), usdm);

        assertEq(vault.getFlexibleBalance(alice, address(EURm)), eurm);

        (uint256 totalSaved,,,,,) = vault.getUserData(alice);

        assertEq(totalSaved, uint256(usdm) + uint256(eurm));
    }

    /*//////////////////////////////////////////////////////////////
                        LOCKED SAVINGS
    //////////////////////////////////////////////////////////////*/

    function testFuzz_CreateLock(uint96 amount) public {
        amount = uint96(bound(amount, 1e18, 1000e18));

        vm.prank(alice);

        vault.lockSavings(address(USDm), amount, 30 days);

        assertEq(vault.getLockedBalance(alice), amount);
    }

    /*//////////////////////////////////////////////////////////////
                        TREE LEVELS
    //////////////////////////////////////////////////////////////*/

    function testFuzz_TreeLevelNeverExceedsMax(uint96 amount) public {
        amount = uint96(bound(amount, 1e18, 1_000_000e18));

        vm.prank(alice);

        vault.deposit(address(USDm), amount);

        (, uint8 level,,,,) = vault.getUserData(alice);

        assertLe(level, 6);
    }

    /*//////////////////////////////////////////////////////////////
                        REWARDS
    //////////////////////////////////////////////////////////////*/

    function testFuzz_RewardsGenerated(uint96 amount) public {
        amount = uint96(bound(amount, 1e18, 1000e18));

        vm.prank(alice);

        vault.deposit(address(USDm), amount);

        (,,, uint256 pendingRewards,,) = vault.getUserData(alice);

        assertGt(pendingRewards, 0);
    }

    /*//////////////////////////////////////////////////////////////
                        MULTI USER
    //////////////////////////////////////////////////////////////*/

    function testFuzz_MultipleUsers(uint96 aliceAmount, uint96 bobAmount) public {
        aliceAmount = uint96(bound(aliceAmount, 1e18, 1000e18));
        bobAmount = uint96(bound(bobAmount, 1e18, 1000e18));

        vm.prank(alice);
        vault.deposit(address(USDm), aliceAmount);

        vm.prank(bob);
        vault.deposit(address(USDm), bobAmount);

        assertEq(vault.getFlexibleBalance(alice, address(USDm)), aliceAmount);

        assertEq(vault.getFlexibleBalance(bob, address(USDm)), bobAmount);
    }
}
