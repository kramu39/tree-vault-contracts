// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";

import {PoPCollectionNFT} from "../../src/pop/PoPCollectionNFT.sol";
import {PoPGrowthNFT} from "../../src/pop/PoPGrowthNFT.sol";
import {TreeVault} from "../../src/TreeVault3.sol";
import {MockTreeVault} from "../../test/mocks/MockTreeVault.sol";

import {PoPStructs} from "../../src/pop/libraries/PoPStructs.sol";

contract ProtocolInvariantsIntegrationTest is Test {
    PoPCollectionNFT internal collection;
    PoPGrowthNFT internal growth;
    MockTreeVault internal treeVault;

    address internal OWNER = address(0xA11CE);
    address internal USER2 = address(0xB0B);

    function setUp() public {
        collection = new PoPCollectionNFT();

        treeVault = new MockTreeVault();

        growth = new PoPGrowthNFT(address(collection), address(treeVault), address(this));

        collection.setGrowthContract(address(growth));
    }

    function createCollection(address user) internal returns (uint256 collectionId) {
        vm.startPrank(user);

        collectionId = collection.createCollection(
            "Mango Tree", "Mango", "Protocol invariant tree", "ipfs://cover", "ipfs://metadata"
        );

        vm.stopPrank();
    }

    function uploadGrowth(address user, uint256 collectionId, string memory title) internal returns (uint256) {
        vm.startPrank(user);

        uint256 id = growth.addGrowthEntry(collectionId, title, "Growth update", "ipfs://growth");

        vm.stopPrank();

        return id;
    }

    function test_CollectionIdsRemainUnique() public {
        uint256 first = createCollection(OWNER);
        uint256 second = createCollection(USER2);

        assertTrue(first != second);
    }

    function test_GrowthIdsRemainUnique() public {
        uint256 collectionId = createCollection(OWNER);

        uint256 first = uploadGrowth(OWNER, collectionId, "First");

        vm.warp(block.timestamp + 8 days);

        uint256 second = uploadGrowth(OWNER, collectionId, "Second");

        assertTrue(first != second);
    }

    function test_GrowthCountAlwaysMatchesUploads() public {
        uint256 collectionId = createCollection(OWNER);

        uploadGrowth(OWNER, collectionId, "First");

        vm.warp(block.timestamp + 8 days);

        uploadGrowth(OWNER, collectionId, "Second");

        assertEq(collection.growthCount(collectionId), 2);
    }

    function test_GrowthEntriesCannotCrossCollections() public {
        uint256 collectionOne = createCollection(OWNER);

        uint256 collectionTwo = createCollection(USER2);

        uint256 growthId = uploadGrowth(OWNER, collectionOne, "Tree One Growth");

        PoPStructs.GrowthEntry memory entry = growth.getGrowthEntry(growthId);

        assertEq(entry.collectionId, collectionOne);

        assertTrue(entry.collectionId != collectionTwo);
    }

    function test_HistoricalSnapshotsNeverChange() public {
        uint256 collectionId = createCollection(OWNER);

        uint256 growthId = uploadGrowth(OWNER, collectionId, "Initial Growth");

        PoPStructs.GrowthEntry memory beforeData = growth.getGrowthEntry(growthId);

        vm.warp(block.timestamp + 8 days);

        uploadGrowth(OWNER, collectionId, "Later Growth");

        PoPStructs.GrowthEntry memory afterData = growth.getGrowthEntry(growthId);

        assertEq(beforeData.title, afterData.title);

        assertEq(beforeData.imageURI, afterData.imageURI);

        assertEq(beforeData.timestamp, afterData.timestamp);

        assertEq(beforeData.uploadNumber, afterData.uploadNumber);
    }

    function test_PreviousOwnerCannotMutateAfterTransfer() public {
        uint256 collectionId = createCollection(OWNER);

        vm.prank(OWNER);

        collection.transferFrom(OWNER, USER2, collectionId);

        vm.startPrank(OWNER);

        vm.expectRevert();

        growth.addGrowthEntry(collectionId, "Old Owner Attack", "Should fail", "ipfs://bad");

        vm.stopPrank();
    }

    function test_TransferDoesNotBreakOwnershipInvariant() public {
        uint256 collectionId = createCollection(OWNER);

        vm.prank(OWNER);

        collection.transferFrom(OWNER, USER2, collectionId);

        assertEq(collection.ownerOf(collectionId), USER2);
    }
}
