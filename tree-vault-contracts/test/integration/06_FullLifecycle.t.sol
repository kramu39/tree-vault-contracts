// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";

import {PoPCollectionNFT} from "../../src/pop/PoPCollectionNFT.sol";
import {PoPGrowthNFT} from "../../src/pop/PoPGrowthNFT.sol";
import {TreeVault} from "../../src/TreeVault3.sol";
import {MockTreeVault} from "../../test/mocks/MockTreeVault.sol";

import {PoPStructs} from "../../src/pop/libraries/PoPStructs.sol";

contract FullLifecycleIntegrationTest is Test {
    PoPCollectionNFT internal collection;
    PoPGrowthNFT internal growth;
    MockTreeVault internal treeVault;

    address internal OWNER = makeAddr("OWNER");
    address internal NEW_OWNER = makeAddr("NEW_OWNER");

    function setUp() public {
        treeVault = new MockTreeVault();

        collection = new PoPCollectionNFT();

        growth = new PoPGrowthNFT(address(collection), address(treeVault), address(this));

        collection.setGrowthContract(address(growth));
    }

    function createTree() internal returns (uint256) {
        vm.prank(OWNER);

        return
            collection.createCollection("Mango Tree", "Mango", "Lifecycle test tree", "ipfs://cover", "ipfs://metadata");
    }

    function upload(address user, uint256 collectionId, string memory title) internal returns (uint256) {
        vm.prank(user);

        return growth.addGrowthEntry(collectionId, title, "Growth update", "ipfs://growth");
    }

    function waitCooldown() internal {
        vm.warp(block.timestamp + 8 days);
    }

    function test_CompleteTreeLifecycle() public {
        uint256 collectionId = createTree();

        uint256 firstGrowth = upload(OWNER, collectionId, "Initial planting");

        waitCooldown();

        uint256 secondGrowth = upload(OWNER, collectionId, "First leaves");

        assertTrue(firstGrowth != secondGrowth);

        assertEq(collection.growthCount(collectionId), 2);

        vm.prank(OWNER);

        collection.transferFrom(OWNER, NEW_OWNER, collectionId);

        assertEq(collection.ownerOf(collectionId), NEW_OWNER);

        waitCooldown();

        uint256 thirdGrowth = upload(NEW_OWNER, collectionId, "New owner update");

        assertTrue(thirdGrowth != secondGrowth);

        assertEq(collection.growthCount(collectionId), 3);
    }

    function test_PreviousOwnerCannotContinueLifecycle() public {
        uint256 collectionId = createTree();

        upload(OWNER, collectionId, "Before transfer");

        vm.prank(OWNER);

        collection.transferFrom(OWNER, NEW_OWNER, collectionId);

        vm.expectRevert();

        vm.prank(OWNER);

        growth.addGrowthEntry(collectionId, "Unauthorized update", "Should fail", "ipfs://bad");
    }

    function test_LifecyclePreservesHistoricalGrowth() public {
        uint256 collectionId = createTree();

        uint256 growthId = upload(OWNER, collectionId, "Original snapshot");

        PoPStructs.GrowthEntry memory beforeData = growth.getGrowthEntry(growthId);

        waitCooldown();

        upload(OWNER, collectionId, "Later snapshot");

        PoPStructs.GrowthEntry memory afterData = growth.getGrowthEntry(growthId);

        assertEq(beforeData.title, afterData.title);

        assertEq(beforeData.imageURI, afterData.imageURI);

        assertEq(beforeData.timestamp, afterData.timestamp);

        assertEq(beforeData.uploadNumber, afterData.uploadNumber);
    }

    function test_MultipleTreesRemainIndependent() public {
        uint256 firstTree = createTree();

        vm.prank(OWNER);

        uint256 secondTree =
            collection.createCollection("Avocado Tree", "Avocado", "Second tree", "ipfs://cover2", "ipfs://metadata2");

        upload(OWNER, firstTree, "Mango update");

        waitCooldown();

        upload(OWNER, secondTree, "Avocado update");

        assertEq(collection.growthCount(firstTree), 1);

        assertEq(collection.growthCount(secondTree), 1);
    }

    function test_FullOwnershipInvariant() public {
        uint256 collectionId = createTree();

        assertEq(collection.ownerOf(collectionId), OWNER);

        vm.prank(OWNER);

        collection.transferFrom(OWNER, NEW_OWNER, collectionId);

        assertEq(collection.ownerOf(collectionId), NEW_OWNER);

        assertFalse(collection.isCollectionOwner(collectionId, OWNER));

        assertTrue(collection.isCollectionOwner(collectionId, NEW_OWNER));
    }
}
