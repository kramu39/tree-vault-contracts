// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./TreeVault3.t.sol";

contract FlexibleSavingsTest is TreeVaultTest {
    /*//////////////////////////////////////////////////////////////
                            DEPOSITS
    //////////////////////////////////////////////////////////////*/

    function test_DepositUSDm() public {
        vm.prank(alice);

        vault.deposit(address(USDm), 10e18);

        assertEq(vault.getFlexibleBalance(alice, address(USDm)), 10e18);

        (uint256 totalSaved,,,,,) = vault.getUserData(alice);

        assertEq(totalSaved, 10e18);
    }

    function test_DepositUSDC_NormalizesCorrectly() public {
        vm.prank(alice);

        vault.deposit(address(USDC), 10e6);

        assertEq(vault.getFlexibleBalance(alice, address(USDC)), 10e6);

        (uint256 totalSaved,,,,,) = vault.getUserData(alice);

        // normalized internally to 18 decimals
        assertEq(totalSaved, 10e18);
    }

    function test_MultipleDepositsAccumulate() public {
        vm.startPrank(alice);

        vault.deposit(address(USDm), 5e18);
        vault.deposit(address(USDm), 8e18);

        vm.stopPrank();

        assertEq(vault.getFlexibleBalance(alice, address(USDm)), 13e18);

        (uint256 totalSaved,,,,,) = vault.getUserData(alice);

        assertEq(totalSaved, 13e18);
    }

    function test_DepositDifferentStablecoins() public {
        vm.startPrank(alice);

        vault.deposit(address(USDm), 10e18);
        vault.deposit(address(EURm), 5e18);

        vm.stopPrank();

        assertEq(vault.getFlexibleBalance(alice, address(USDm)), 10e18);

        assertEq(vault.getFlexibleBalance(alice, address(EURm)), 5e18);

        (uint256 totalSaved,,,,,) = vault.getUserData(alice);

        assertEq(totalSaved, 15e18);
    }

    /*//////////////////////////////////////////////////////////////
                            WITHDRAWALS
    //////////////////////////////////////////////////////////////*/

    function test_PartialWithdraw() public {
        vm.startPrank(alice);

        vault.deposit(address(USDm), 10e18);

        vault.withdraw(address(USDm), 4e18);

        vm.stopPrank();

        assertEq(vault.getFlexibleBalance(alice, address(USDm)), 6e18);

        (uint256 totalSaved,,,,,) = vault.getUserData(alice);

        assertEq(totalSaved, 6e18);
    }

    function test_FullWithdraw() public {
        vm.startPrank(alice);

        vault.deposit(address(USDm), 10e18);

        vault.withdraw(address(USDm), 10e18);

        vm.stopPrank();

        assertEq(vault.getFlexibleBalance(alice, address(USDm)), 0);

        (uint256 totalSaved,,,,,) = vault.getUserData(alice);

        assertEq(totalSaved, 0);
    }

    function test_WithdrawDoesNotAffectOtherStablecoins() public {
        vm.startPrank(alice);

        vault.deposit(address(USDm), 10e18);
        vault.deposit(address(EURm), 8e18);

        vault.withdraw(address(USDm), 3e18);

        vm.stopPrank();

        assertEq(vault.getFlexibleBalance(alice, address(USDm)), 7e18);

        assertEq(vault.getFlexibleBalance(alice, address(EURm)), 8e18);
    }

    /*//////////////////////////////////////////////////////////////
                        REVERT TESTS
    //////////////////////////////////////////////////////////////*/

    function test_RevertDepositBelowMinimum() public {
        vm.prank(alice);

        vm.expectRevert(TreeVault.TreeVault__DepositTooSmall.selector);

        vault.deposit(address(USDm), 1);
    }

    function test_RevertWithdrawZero() public {
        vm.prank(alice);

        vm.expectRevert(TreeVault.TreeVault__AmountMustBeGreaterThanZero.selector);

        vault.withdraw(address(USDm), 0);
    }

    function test_RevertWithdrawTooMuch() public {
        vm.startPrank(alice);

        vault.deposit(address(USDm), 10e18);

        vm.expectRevert(TreeVault.TreeVault__InsufficientBalance.selector);

        vault.withdraw(address(USDm), 11e18);

        vm.stopPrank();
    }

    function test_RevertWithdrawWrongStablecoin() public {
        vm.startPrank(alice);

        vault.deposit(address(USDm), 10e18);

        vm.expectRevert(TreeVault.TreeVault__InsufficientBalance.selector);

        vault.withdraw(address(USDC), 1e6);

        vm.stopPrank();
    }

    function test_RevertUnsupportedStablecoin() public {
        ERC20Mock fake = new ERC20Mock();

        fake.mint(alice, 100e18);

        vm.startPrank(alice);

        fake.approve(address(vault), type(uint256).max);

        vm.expectRevert(TreeVault.TreeVault__UnsupportedStablecoin.selector);

        vault.deposit(address(fake), 10e18);

        vm.stopPrank();
    }
}
