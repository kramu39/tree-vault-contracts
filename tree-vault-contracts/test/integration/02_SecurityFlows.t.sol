// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";

import {PoPCollectionNFT} from "../../src/pop/PoPCollectionNFT.sol";
import {PoPGrowthNFT} from "../../src/pop/PoPGrowthNFT.sol";
import {TreeVault} from "../../src/TreeVault3.sol";
import {MockTreeVault} from "../../test/mocks/MockTreeVault.sol";

import {PoPStructs} from "../../src/pop/libraries/PoPStructs.sol";

contract SecurityFlowsIntegrationTest is Test {
    PoPCollectionNFT internal collection;
    PoPGrowthNFT internal growth;
    MockTreeVault internal treeVault;

    address internal constant OWNER = address(100);

    address internal constant ALICE = address(0xA11CE);
    address internal constant BOB = address(0xB0B);
    address internal constant CHARLIE = address(0xCA11);

    function setUp() public {
        collection = new PoPCollectionNFT();

        treeVault = new MockTreeVault();

        growth = new PoPGrowthNFT(address(collection), address(treeVault), OWNER);

        collection.setGrowthContract(address(growth));
    }

    /*//////////////////////////////////////////////////////////////
                    SECURITY : OWNERSHIP PROTECTION
    //////////////////////////////////////////////////////////////*/

    function test_NonOwnerCannotUploadGrowthToAnotherUsersCollection() public {
        vm.startPrank(ALICE);

        uint256 collectionId = collection.createCollection(
            "Alice Tree", "Mango", "Alice owns this collection.", "ipfs://cover", "ipfs://metadata"
        );

        vm.stopPrank();

        vm.startPrank(BOB);

        vm.expectRevert();

        growth.addGrowthEntry(collectionId, "Hacked Growth", "Should fail.", "ipfs://hack");

        vm.stopPrank();
    }

    function test_MultipleUsersCannotInterfereWithEachOthersCollections() public {
        vm.startPrank(ALICE);

        uint256 aliceCollection =
            collection.createCollection("Alice Tree", "Mango", "Alice Collection", "ipfs://alice", "ipfs://alice-meta");

        vm.stopPrank();

        vm.startPrank(BOB);

        uint256 bobCollection =
            collection.createCollection("Bob Tree", "Avocado", "Bob Collection", "ipfs://bob", "ipfs://bob-meta");

        vm.stopPrank();

        vm.startPrank(ALICE);

        growth.addGrowthEntry(aliceCollection, "Alice Growth", "Alice Update", "ipfs://alice-growth");

        vm.stopPrank();

        vm.startPrank(BOB);

        growth.addGrowthEntry(bobCollection, "Bob Growth", "Bob Update", "ipfs://bob-growth");

        vm.stopPrank();

        assertEq(collection.growthCount(aliceCollection), 1);
        assertEq(collection.growthCount(bobCollection), 1);
    }

    /*//////////////////////////////////////////////////////////////
                        OWNERSHIP TRANSFERS
    //////////////////////////////////////////////////////////////*/

    function test_PreviousOwnerCannotUploadAfterCollectionTransfer() public {
        vm.startPrank(ALICE);

        uint256 collectionId = collection.createCollection(
            "Transfer Test", "Mango", "Ownership Transfer", "ipfs://cover", "ipfs://metadata"
        );

        collection.transferFrom(ALICE, BOB, collectionId);

        vm.stopPrank();

        vm.startPrank(ALICE);

        vm.expectRevert();

        growth.addGrowthEntry(collectionId, "Old Owner Upload", "Should fail.", "ipfs://fail");

        vm.stopPrank();
    }

    function test_NewOwnerCanUploadGrowthAfterCollectionTransfer() public {
        vm.startPrank(ALICE);

        uint256 collectionId = collection.createCollection(
            "Transfer Test", "Mango", "Ownership Transfer", "ipfs://cover", "ipfs://metadata"
        );

        collection.transferFrom(ALICE, BOB, collectionId);

        vm.stopPrank();

        vm.startPrank(BOB);

        uint256 growthId =
            growth.addGrowthEntry(collectionId, "New Owner Upload", "Successful upload.", "ipfs://success");

        vm.stopPrank();

        assertEq(growth.ownerOf(growthId), BOB);
        assertEq(collection.growthCount(collectionId), 1);
    }

    /*//////////////////////////////////////////////////////////////
                    GROWTH NFT SECURITY
    //////////////////////////////////////////////////////////////*/

    function test_GrowthTransfersDoNotChangeCollectionOwnership() public {
        vm.startPrank(ALICE);

        uint256 collectionId =
            collection.createCollection("Security Tree", "Mango", "Security Test", "ipfs://cover", "ipfs://metadata");

        uint256 growthId = growth.addGrowthEntry(collectionId, "Growth One", "Growth", "ipfs://growth");

        growth.transferFrom(ALICE, BOB, growthId);

        vm.stopPrank();

        assertEq(collection.ownerOf(collectionId), ALICE);
        assertEq(growth.ownerOf(growthId), BOB);
    }

    /*//////////////////////////////////////////////////////////////
                    PROTOCOL STATE PROTECTION
    //////////////////////////////////////////////////////////////*/

    function test_GrowthCountsRemainIndependentAcrossUsers() public {
        vm.startPrank(ALICE);

        uint256 aliceCollection = collection.createCollection("Alice Tree", "Mango", "Alice", "ipfs://1", "ipfs://1");

        growth.addGrowthEntry(aliceCollection, "Alice Growth", "Growth", "ipfs://1");

        vm.stopPrank();

        vm.startPrank(BOB);

        uint256 bobCollection = collection.createCollection("Bob Tree", "Avocado", "Bob", "ipfs://2", "ipfs://2");

        growth.addGrowthEntry(bobCollection, "Bob Growth", "Growth", "ipfs://2");

        vm.stopPrank();

        assertEq(collection.growthCount(aliceCollection), 1);
        assertEq(collection.growthCount(bobCollection), 1);
    }

    /*//////////////////////////////////////////////////////////////
                        COOLDOWN SECURITY
    //////////////////////////////////////////////////////////////*/

    function test_CooldownProtectionsRemainEnforced() public {
        vm.startPrank(ALICE);

        uint256 collectionId =
            collection.createCollection("Cooldown Tree", "Mango", "Cooldown Test", "ipfs://cover", "ipfs://metadata");

        growth.addGrowthEntry(collectionId, "Day One", "Growth", "ipfs://1");

        vm.expectRevert();

        growth.addGrowthEntry(collectionId, "Day One Again", "Should revert.", "ipfs://2");

        vm.stopPrank();
    }

    /*//////////////////////////////////////////////////////////////
                    SNAPSHOT IMMUTABILITY SECURITY
    //////////////////////////////////////////////////////////////*/

    function test_SnapshotsRemainImmutableAfterTransfers() public {
        vm.startPrank(ALICE);

        uint256 collectionId =
            collection.createCollection("Immutable Tree", "Mango", "Snapshot Test", "ipfs://cover", "ipfs://metadata");

        uint256 growthId = growth.addGrowthEntry(collectionId, "Initial Growth", "Snapshot Test", "ipfs://growth");

        PoPStructs.GrowthEntry memory beforeTransfer = growth.getGrowthEntry(growthId);

        growth.transferFrom(ALICE, BOB, growthId);

        vm.stopPrank();

        PoPStructs.GrowthEntry memory afterTransfer = growth.getGrowthEntry(growthId);

        assertEq(beforeTransfer.snapshot.totalSaved, afterTransfer.snapshot.totalSaved);

        assertEq(beforeTransfer.snapshot.treeLevel, afterTransfer.snapshot.treeLevel);

        assertEq(beforeTransfer.snapshot.streak, afterTransfer.snapshot.streak);

        assertEq(beforeTransfer.timestamp, afterTransfer.timestamp);

        assertEq(beforeTransfer.uploadNumber, afterTransfer.uploadNumber);
    }
}
