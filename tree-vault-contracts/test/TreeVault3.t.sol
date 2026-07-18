// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";

import {TreeVault} from "../src/TreeVault3.sol";

import {ERC20Mock} from "@openzeppelin/contracts/mocks/token/ERC20Mock.sol";

contract MockUSDC is ERC20Mock {
    constructor() ERC20Mock() {}

    function decimals() public pure override returns (uint8) {
        return 6;
    }
}

contract TreeVaultTest is Test {
    /*//////////////////////////////////////////////////////////////
                                USERS
    //////////////////////////////////////////////////////////////*/

    address internal owner = address(this);

    address internal alice = makeAddr("alice");
    address internal bob = makeAddr("bob");
    address internal charlie = makeAddr("charlie");

    /*//////////////////////////////////////////////////////////////
                            TOKENS
    //////////////////////////////////////////////////////////////*/

    ERC20Mock internal celo;

    ERC20Mock internal USDm;
    ERC20Mock internal EURm;
    ERC20Mock internal KESm;
    ERC20Mock internal XOFm;

    MockUSDC internal USDC;
    MockUSDC internal USDT;

    /*//////////////////////////////////////////////////////////////
                                VAULT
    //////////////////////////////////////////////////////////////*/

    TreeVault internal vault;

    /*//////////////////////////////////////////////////////////////
                            CONSTANTS
    //////////////////////////////////////////////////////////////*/

    uint256 internal constant STARTING_BALANCE = 1_000_000e18;

    uint256 internal constant REWARD_POOL = 100_000e18;

    /*//////////////////////////////////////////////////////////////
                                SETUP
    //////////////////////////////////////////////////////////////*/

    function setUp() public virtual {
        //----------------------------------------------------------
        // Reward token
        //----------------------------------------------------------

        celo = new ERC20Mock();

        //----------------------------------------------------------
        // Stablecoins
        //----------------------------------------------------------

        USDm = new ERC20Mock();
        EURm = new ERC20Mock();
        KESm = new ERC20Mock();
        XOFm = new ERC20Mock();

        USDC = new MockUSDC();
        USDT = new MockUSDC();

        //----------------------------------------------------------
        // Deploy vault
        //----------------------------------------------------------

        vault = new TreeVault(address(celo));

        //----------------------------------------------------------
        // Configure supported tokens
        //----------------------------------------------------------

        vault.addSupportedStablecoin(address(USDm));
        vault.addSupportedStablecoin(address(EURm));
        vault.addSupportedStablecoin(address(KESm));
        vault.addSupportedStablecoin(address(XOFm));
        vault.addSupportedStablecoin(address(USDC));
        vault.addSupportedStablecoin(address(USDT));

        //----------------------------------------------------------
        // Mint reward pool
        //----------------------------------------------------------

        celo.mint(owner, REWARD_POOL);

        celo.approve(address(vault), type(uint256).max);

        vault.refillRewards(REWARD_POOL);

        //----------------------------------------------------------
        // Mint user balances
        //----------------------------------------------------------

        _mintAndApprove(alice);
        _mintAndApprove(bob);
        _mintAndApprove(charlie);
    }

    /*//////////////////////////////////////////////////////////////
                        INTERNAL HELPERS
    //////////////////////////////////////////////////////////////*/

    function _mintAndApprove(address user) internal {
        USDm.mint(user, STARTING_BALANCE);
        EURm.mint(user, STARTING_BALANCE);
        KESm.mint(user, STARTING_BALANCE);
        XOFm.mint(user, STARTING_BALANCE);

        USDC.mint(user, STARTING_BALANCE);
        USDT.mint(user, STARTING_BALANCE);

        vm.startPrank(user);

        USDm.approve(address(vault), type(uint256).max);
        EURm.approve(address(vault), type(uint256).max);
        KESm.approve(address(vault), type(uint256).max);
        XOFm.approve(address(vault), type(uint256).max);

        USDC.approve(address(vault), type(uint256).max);
        USDT.approve(address(vault), type(uint256).max);

        vm.stopPrank();
    }

    function _depositUSDm(address user, uint256 amount) internal {
        vm.prank(user);

        vault.deposit(address(USDm), amount);
    }

    function _depositUSDC(address user, uint256 amount) internal {
        vm.prank(user);

        vault.deposit(address(USDC), amount);
    }

    function _lockUSDm(address user, uint256 amount, uint256 duration) internal {
        vm.prank(user);

        vault.lockSavings(address(USDm), amount, duration);
    }

    function _warpDays(uint256 daysForward) internal {
        vm.warp(block.timestamp + (daysForward * 1 days));
    }
}
