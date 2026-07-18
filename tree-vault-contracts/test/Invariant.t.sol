// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/StdInvariant.sol";

import "./TreeVault3.t.sol";
import "./invariant/Handler.t.sol";

contract TreeVaultInvariantTest is StdInvariant, TreeVaultTest {
    Handler internal handler;

    function setUp() public override {
        super.setUp();

        handler = new Handler();

        targetContract(address(handler));
    }

    //////////////////////////////////////////////////////////////
    // INVARIANTS
    //////////////////////////////////////////////////////////////

    function invariant_TotalSavedMatchesBalances() public {
        address[3] memory accounts = [alice, bob, charlie];

        for (uint256 i; i < accounts.length; ++i) {
            (uint256 totalSaved,,,,, uint256 totalLocked) = vault.getUserData(accounts[i]);

            uint256 flexible = vault.getFlexibleBalance(accounts[i], address(USDm));

            assertEq(totalSaved, flexible + totalLocked);
        }
    }

    function invariant_NoNegativeFlexibleBalances() public {
        address[3] memory accounts = [alice, bob, charlie];

        for (uint256 i; i < accounts.length; ++i) {
            uint256 bal = vault.getFlexibleBalance(accounts[i], address(USDm));

            assertGe(bal, 0);
        }
    }

    function invariant_NoNegativeLockedBalances() public {
        address[3] memory accounts = [alice, bob, charlie];

        for (uint256 i; i < accounts.length; ++i) {
            uint256 bal = vault.getLockedBalance(accounts[i]);

            assertGe(bal, 0);
        }
    }

    function invariant_TreeLevelNeverAboveSix() public {
        address[3] memory accounts = [alice, bob, charlie];

        for (uint256 i; i < accounts.length; ++i) {
            (, uint8 level,,,,) = vault.getUserData(accounts[i]);

            assertLe(level, 6);
        }
    }

    function invariant_RewardRatesRemainValid() public {
        assertGt(vault.baseRewardRate(), 0);

        assertGt(vault.streakBonusRate(), 0);
    }

    function invariant_SupportedStablecoinStillSupported() public {
        assertTrue(vault.supportedStablecoins(address(USDm)));
    }
}
