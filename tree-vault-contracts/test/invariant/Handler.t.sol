// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../TreeVault3.t.sol";

contract Handler is TreeVaultTest {
    address[] internal users;

    constructor() {
        users.push(alice);
        users.push(bob);
        users.push(charlie);
    }

    function deposit(uint256 userSeed, uint256 amount) external {
        address user = users[userSeed % users.length];

        amount = bound(amount, 1e18, 100e18);

        vm.startPrank(user);

        try vault.deposit(address(USDm), amount) {} catch {}

        vm.stopPrank();
    }

    function withdraw(uint256 userSeed, uint256 amount) external {
        address user = users[userSeed % users.length];

        uint256 bal = vault.getFlexibleBalance(user, address(USDm));

        if (bal == 0) return;

        amount = bound(amount, 1, bal);

        vm.startPrank(user);

        try vault.withdraw(address(USDm), amount) {} catch {}

        vm.stopPrank();
    }

    function lock(uint256 userSeed, uint256 amount) external {
        address user = users[userSeed % users.length];

        amount = bound(amount, 1e18, 50e18);

        vm.startPrank(user);

        try vault.lockSavings(address(USDm), amount, 30 days) {} catch {}

        vm.stopPrank();
    }

    function claimRewards(uint256 userSeed) external {
        address user = users[userSeed % users.length];

        vm.startPrank(user);

        try vault.claimRewards() {} catch {}

        vm.stopPrank();
    }
}
