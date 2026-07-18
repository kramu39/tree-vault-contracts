// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";

import {PoPCollectionNFT} from "../../../src/pop/PoPCollectionNFT.sol";

contract DeploymentTest is Test {
    /*//////////////////////////////////////////////////////////////
                                STORAGE
    //////////////////////////////////////////////////////////////*/

    PoPCollectionNFT internal collection;

    /*//////////////////////////////////////////////////////////////
                                SETUP
    //////////////////////////////////////////////////////////////*/

    function setUp() public {
        collection = new PoPCollectionNFT();
    }

    /*//////////////////////////////////////////////////////////////
                            DEPLOYMENT TESTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Ensures the contract deploys successfully.
    function test_ContractDeploysSuccessfully() public view {
        assertTrue(address(collection) != address(0));
    }

    /// @notice Ensures the NFT name is correct.
    function test_NameIsCorrect() public view {
        assertEq(collection.name(), "TreeVault Proof of Plant Collection");
    }

    /// @notice Ensures the NFT symbol is correct.
    function test_SymbolIsCorrect() public view {
        assertEq(collection.symbol(), "TVPOP");
    }

    /// @notice Ensures collection IDs begin at one.
    function test_NextCollectionIdStartsAtOne() public view {
        assertEq(collection.nextCollectionId(), 1);
    }
}
