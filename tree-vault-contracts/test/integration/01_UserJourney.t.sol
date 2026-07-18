// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";

import {PoPCollectionNFT} from "../../src/pop/PoPCollectionNFT.sol";
import {PoPGrowthNFT} from "../../src/pop/PoPGrowthNFT.sol";
import {TreeVault} from "../../src/TreeVault3.sol";
import {MockTreeVault} from "../../test/mocks/MockTreeVault.sol";

import {PoPStructs} from "../../src/pop/libraries/PoPStructs.sol";

contract UserJourneyIntegrationTest is Test {
    PoPCollectionNFT internal collection;
    PoPGrowthNFT internal growth;
    MockTreeVault internal treeVault;

    address internal constant OWNER = address(100);
    address internal constant USER = address(0xA11CE);

    function setUp() public {
        collection = new PoPCollectionNFT();

        treeVault = new MockTreeVault();

        growth = new PoPGrowthNFT(address(collection), address(treeVault), OWNER);

        collection.setGrowthContract(address(growth));
    }

    /*//////////////////////////////////////////////////////////////
                        COMPLETE USER JOURNEY
    //////////////////////////////////////////////////////////////*/

    function test_CompleteUserCanCreateCollectionAndUploadGrowth() public {
        vm.startPrank(USER);

        uint256 collectionId = collection.createCollection(
            "My Mango Tree", "Mango", "Growing my first mango tree.", "ipfs://cover-image", "ipfs://metadata"
        );

        vm.stopPrank();

        vm.startPrank(USER);

        uint256 growthId = growth.addGrowthEntry(collectionId, "Day 1 Growth", "First Growth Update", "ipfs://growth-1");

        vm.stopPrank();

        PoPStructs.Collection memory userCollection = collection.getCollection(collectionId);

        PoPStructs.GrowthEntry memory entry = growth.getGrowthEntry(growthId);

        assertEq(collection.ownerOf(collectionId), USER);
        assertEq(growth.ownerOf(growthId), USER);

        assertEq(userCollection.totalGrowthEntries, 1);
        assertEq(entry.collectionId, collectionId);
        assertEq(entry.uploadNumber, 1);
    }

    /*//////////////////////////////////////////////////////////////
                        GROWTH COUNT INTEGRATION
    //////////////////////////////////////////////////////////////*/

    function test_MultipleGrowthUploadsIncrementGrowthCountCorrectly() public {
        vm.startPrank(USER);

        uint256 collectionId = collection.createCollection(
            "My Mango Tree", "Mango", "Growing my first mango tree.", "ipfs://cover-image", "ipfs://metadata"
        );

        growth.addGrowthEntry(collectionId, "Day 1", "Growth Update", "ipfs://1");

        vm.warp(block.timestamp + 1 days);

        growth.addGrowthEntry(collectionId, "Day 2", "Growth Update", "ipfs://2");

        vm.warp(block.timestamp + 1 days);

        growth.addGrowthEntry(collectionId, "Day 3", "Growth Update", "ipfs://3");

        vm.stopPrank();

        assertEq(collection.growthCount(collectionId), 3);

        PoPStructs.Collection memory userCollection = collection.getCollection(collectionId);

        assertEq(userCollection.totalGrowthEntries, 3);
    }

    /*//////////////////////////////////////////////////////////////
                        UPLOAD NUMBER INTEGRATION
    //////////////////////////////////////////////////////////////*/

    function test_UploadNumbersIncrementCorrectlyAcrossGrowthEntries() public {
        vm.startPrank(USER);

        uint256 collectionId = collection.createCollection(
            "My Mango Tree", "Mango", "Growing my first mango tree.", "ipfs://cover-image", "ipfs://metadata"
        );

        uint256 firstGrowth = growth.addGrowthEntry(collectionId, "Day 1", "Growth", "ipfs://1");

        vm.warp(block.timestamp + 1 days);

        uint256 secondGrowth = growth.addGrowthEntry(collectionId, "Day 2", "Growth", "ipfs://2");

        vm.warp(block.timestamp + 1 days);

        uint256 thirdGrowth = growth.addGrowthEntry(collectionId, "Day 3", "Growth", "ipfs://3");

        vm.stopPrank();

        assertEq(growth.getGrowthEntry(firstGrowth).uploadNumber, 1);

        assertEq(growth.getGrowthEntry(secondGrowth).uploadNumber, 2);

        assertEq(growth.getGrowthEntry(thirdGrowth).uploadNumber, 3);
    }

    /*//////////////////////////////////////////////////////////////
                        COLLECTION RELATIONSHIPS
    //////////////////////////////////////////////////////////////*/

    function test_GrowthEntriesAlwaysReferenceTheirCorrectCollection() public {
        vm.startPrank(USER);

        uint256 collectionOne = collection.createCollection(
            "My Mango Tree", "Mango", "Growing my first mango tree.", "ipfs://cover-image", "ipfs://metadata"
        );

        vm.stopPrank();

        vm.startPrank(USER);

        uint256 collectionTwo = collection.createCollection(
            "Avocado Tree", "Avocado", "Second collection", "ipfs://cover-2", "ipfs://metadata-2"
        );

        vm.stopPrank();

        vm.startPrank(USER);

        uint256 growthOne = growth.addGrowthEntry(collectionOne, "Collection One", "Growth", "ipfs://one");

        vm.warp(block.timestamp + 1 days);

        uint256 growthTwo = growth.addGrowthEntry(collectionTwo, "Collection Two", "Growth", "ipfs://two");

        vm.stopPrank();

        assertEq(growth.getGrowthEntry(growthOne).collectionId, collectionOne);

        assertEq(growth.getGrowthEntry(growthTwo).collectionId, collectionTwo);
    }

    /*//////////////////////////////////////////////////////////////
                        IMMUTABILITY GUARANTEES
    //////////////////////////////////////////////////////////////*/

    function test_HistoricalGrowthEntriesRemainImmutableAfterNewUploads() public {
        vm.startPrank(USER);

        uint256 collectionId = collection.createCollection(
            "My Mango Tree", "Mango", "Growing my first mango tree.", "ipfs://cover-image", "ipfs://metadata"
        );

        uint256 firstGrowth = growth.addGrowthEntry(collectionId, "Day 1", "First Growth", "ipfs://1");

        PoPStructs.GrowthEntry memory snapshotBefore = growth.getGrowthEntry(firstGrowth);

        vm.warp(block.timestamp + 1 days);

        growth.addGrowthEntry(collectionId, "Day 2", "Second Growth", "ipfs://2");

        vm.stopPrank();

        PoPStructs.GrowthEntry memory snapshotAfter = growth.getGrowthEntry(firstGrowth);

        assertEq(snapshotBefore.collectionId, snapshotAfter.collectionId);

        assertEq(snapshotBefore.uploadNumber, snapshotAfter.uploadNumber);

        assertEq(snapshotBefore.timestamp, snapshotAfter.timestamp);

        assertEq(snapshotBefore.snapshot.totalSaved, snapshotAfter.snapshot.totalSaved);

        assertEq(snapshotBefore.snapshot.treeLevel, snapshotAfter.snapshot.treeLevel);

        assertEq(snapshotBefore.snapshot.streak, snapshotAfter.snapshot.streak);
    }
}

