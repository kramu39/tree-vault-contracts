// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/*//////////////////////////////////////////////////////////////
                            IMPORTS
//////////////////////////////////////////////////////////////*/

import {Test} from "forge-std/Test.sol";

import {PoPCollectionNFT} from "../../../src/pop/PoPCollectionNFT.sol";
import {PoPStructs} from "../../../src/pop/libraries/PoPStructs.sol";

/*//////////////////////////////////////////////////////////////
                        CONTRACT
//////////////////////////////////////////////////////////////*/

contract ViewFunctionsTest is Test {
    /*//////////////////////////////////////////////////////////////
                            STORAGE
    //////////////////////////////////////////////////////////////*/

    PoPCollectionNFT internal collection;

    address internal constant ALICE = address(1);
    address internal constant BOB = address(2);
    address internal constant CHARLIE = address(3);

    string internal constant NAME = "My Mango Tree";
    string internal constant SPECIES = "Mango";
    string internal constant DESCRIPTION = "My first plant collection.";

    string internal constant COVER_IMAGE = "ipfs://mango-cover";

    string internal constant METADATA_URI = "ipfs://mango-metadata";

    /*//////////////////////////////////////////////////////////////
                            SETUP
    //////////////////////////////////////////////////////////////*/

    function setUp() public {
        collection = new PoPCollectionNFT();
    }

    /*//////////////////////////////////////////////////////////////
                        INTERNAL HELPERS
    //////////////////////////////////////////////////////////////*/

    function _createCollection(address owner) internal returns (uint256) {
        vm.startPrank(owner);

        uint256 collectionId = collection.createCollection(NAME, SPECIES, DESCRIPTION, COVER_IMAGE, METADATA_URI);

        vm.stopPrank();

        return collectionId;
    }

    /*//////////////////////////////////////////////////////////////
                        SUCCESS TESTS
    //////////////////////////////////////////////////////////////*/

    function test_ExistsReturnsTrueForCreatedCollection() public {
        uint256 collectionId = _createCollection(ALICE);

        assertTrue(collection.exists(collectionId));
    }

    function test_ExistsReturnsTrueForMultipleCollections() public {
        uint256 firstId = _createCollection(ALICE);

        uint256 secondId = _createCollection(ALICE);

        uint256 thirdId = _createCollection(BOB);

        assertTrue(collection.exists(firstId));
        assertTrue(collection.exists(secondId));
        assertTrue(collection.exists(thirdId));
    }

    function test_ExistsReturnsTrueAfterCollectionUpdate() public {
        uint256 collectionId = _createCollection(ALICE);

        vm.prank(ALICE);

        collection.updateCollection(
            collectionId, "Updated Mango", "Updated Species", "Updated Description", "ipfs://updated-metadata"
        );

        assertTrue(collection.exists(collectionId));
    }

    /*//////////////////////////////////////////////////////////////
                        EDGE CASE TESTS
    //////////////////////////////////////////////////////////////*/

    function test_ExistsReturnsFalseForNonExistentCollection() public {
        assertFalse(collection.exists(999));
    }

    function test_ExistsReturnsTrueAfterCollectionArchive() public {
        uint256 collectionId = _createCollection(ALICE);

        vm.prank(ALICE);

        collection.archiveCollection(collectionId);

        assertTrue(collection.exists(collectionId));
    }

    /*//////////////////////////////////////////////////////////////
                    PROTOCOL GUARANTEE TESTS
    //////////////////////////////////////////////////////////////*/

    function test_ExistsSupportsMultipleUsers() public {
        uint256 aliceCollection = _createCollection(ALICE);

        uint256 bobCollection = _createCollection(BOB);

        uint256 charlieCollection = _createCollection(CHARLIE);

        assertTrue(collection.exists(aliceCollection));

        assertTrue(collection.exists(bobCollection));

        assertTrue(collection.exists(charlieCollection));
    }

    /*//////////////////////////////////////////////////////////////
                        getCollection()
    //////////////////////////////////////////////////////////////*/

    /*//////////////////////////////////////////////////////////////
                        SUCCESS TESTS
    //////////////////////////////////////////////////////////////*/

    function test_GetCollectionReturnsCorrectCollectionId() public {
        uint256 collectionId = _createCollection(ALICE);

        PoPStructs.Collection memory plant = collection.getCollection(collectionId);

        assertEq(plant.id, collectionId);
    }

    function test_GetCollectionReturnsCorrectOwner() public {
        uint256 collectionId = _createCollection(ALICE);

        PoPStructs.Collection memory plant = collection.getCollection(collectionId);

        assertEq(plant.owner, ALICE);
    }

    function test_GetCollectionReturnsCorrectName() public {
        uint256 collectionId = _createCollection(ALICE);

        PoPStructs.Collection memory plant = collection.getCollection(collectionId);

        assertEq(plant.name, NAME);
    }

    function test_GetCollectionReturnsCorrectSpecies() public {
        uint256 collectionId = _createCollection(ALICE);

        PoPStructs.Collection memory plant = collection.getCollection(collectionId);

        assertEq(plant.species, SPECIES);
    }

    function test_GetCollectionReturnsCorrectDescription() public {
        uint256 collectionId = _createCollection(ALICE);

        PoPStructs.Collection memory plant = collection.getCollection(collectionId);

        assertEq(plant.description, DESCRIPTION);
    }

    /*//////////////////////////////////////////////////////////////
                        EDGE CASE TESTS
    //////////////////////////////////////////////////////////////*/

    function test_RevertWhen_GetCollectionDoesNotExist() public {
        vm.expectRevert(PoPCollectionNFT.PoP__CollectionNotFound.selector);

        collection.getCollection(999);
    }

    /*//////////////////////////////////////////////////////////////
                    PROTOCOL GUARANTEE TESTS
    //////////////////////////////////////////////////////////////*/

    function test_GetCollectionPreservesDataAfterUpdate() public {
        uint256 collectionId = _createCollection(ALICE);

        vm.prank(ALICE);

        collection.updateCollection(
            collectionId, "Updated Mango", "Updated Species", "Updated Description", "ipfs://updated-metadata"
        );

        PoPStructs.Collection memory plant = collection.getCollection(collectionId);

        assertEq(plant.id, collectionId);

        assertEq(plant.owner, ALICE);

        assertEq(plant.name, "Updated Mango");

        assertEq(plant.species, "Updated Species");

        assertEq(plant.description, "Updated Description");
    }

    function test_GetCollectionPreservesDataAfterArchive() public {
        uint256 collectionId = _createCollection(ALICE);

        vm.prank(ALICE);

        collection.archiveCollection(collectionId);

        PoPStructs.Collection memory plant = collection.getCollection(collectionId);

        assertEq(plant.id, collectionId);

        assertEq(plant.owner, ALICE);

        assertEq(uint256(plant.status), uint256(PoPStructs.CollectionStatus.Archived));
    }

    function test_GetCollectionSupportsMultipleUsers() public {
        uint256 aliceId = _createCollection(ALICE);

        uint256 bobId = _createCollection(BOB);

        PoPStructs.Collection memory alice = collection.getCollection(aliceId);

        PoPStructs.Collection memory bob = collection.getCollection(bobId);

        assertEq(alice.owner, ALICE);

        assertEq(bob.owner, BOB);

        assertEq(alice.name, NAME);

        assertEq(bob.name, NAME);
    }

    /*//////////////////////////////////////////////////////////////
                    getUserCollections()
    //////////////////////////////////////////////////////////////*/

    /*//////////////////////////////////////////////////////////////
                        SUCCESS TESTS
    //////////////////////////////////////////////////////////////*/

    function test_GetUserCollectionsReturnsSingleCollection() public {
        uint256 collectionId = _createCollection(ALICE);

        uint256[] memory userCollections = collection.getUserCollections(ALICE);

        assertEq(userCollections.length, 1);

        assertEq(userCollections[0], collectionId);
    }

    function test_GetUserCollectionsReturnsMultipleCollections() public {
        uint256 first = _createCollection(ALICE);

        uint256 second = _createCollection(ALICE);

        uint256[] memory userCollections = collection.getUserCollections(ALICE);

        assertEq(userCollections.length, 2);

        assertEq(userCollections[0], first);

        assertEq(userCollections[1], second);
    }

    function test_GetUserCollectionsSupportsMultipleUsers() public {
        uint256 aliceCollection = _createCollection(ALICE);

        uint256 bobCollection = _createCollection(BOB);

        uint256[] memory aliceCollections = collection.getUserCollections(ALICE);

        uint256[] memory bobCollections = collection.getUserCollections(BOB);

        assertEq(aliceCollections.length, 1);

        assertEq(bobCollections.length, 1);

        assertEq(aliceCollections[0], aliceCollection);

        assertEq(bobCollections[0], bobCollection);
    }

    /*//////////////////////////////////////////////////////////////
                        EDGE CASE TESTS
    //////////////////////////////////////////////////////////////*/

    function test_GetUserCollectionsReturnsEmptyForNewUser() public {
        uint256[] memory collections = collection.getUserCollections(CHARLIE);

        assertEq(collections.length, 0);
    }

    function test_GetUserCollectionsPreservesOrder() public {
        uint256 first = _createCollection(ALICE);

        uint256 second = _createCollection(ALICE);

        uint256 third = _createCollection(ALICE);

        uint256[] memory collections = collection.getUserCollections(ALICE);

        assertEq(collections[0], first);

        assertEq(collections[1], second);

        assertEq(collections[2], third);
    }

    /*//////////////////////////////////////////////////////////////
                PROTOCOL GUARANTEE TESTS
    //////////////////////////////////////////////////////////////*/

    function test_GetUserCollectionsPreservesHistoryAfterUpdate() public {
        uint256 collectionId = _createCollection(ALICE);

        vm.prank(ALICE);

        collection.updateCollection(
            collectionId, "Updated Tree", "Updated Species", "Updated Description", "ipfs://updated"
        );

        uint256[] memory collections = collection.getUserCollections(ALICE);

        assertEq(collections.length, 1);

        assertEq(collections[0], collectionId);
    }

    function test_GetUserCollectionsPreservesHistoryAfterArchive() public {
        uint256 collectionId = _createCollection(ALICE);

        vm.prank(ALICE);

        collection.archiveCollection(collectionId);

        uint256[] memory collections = collection.getUserCollections(ALICE);

        assertEq(collections.length, 1);

        assertEq(collections[0], collectionId);
    }

    function test_GetUserCollectionsSupportsSequentialCreation() public {
        for (uint256 i = 0; i < 5; i++) {
            _createCollection(ALICE);
        }

        uint256[] memory collections = collection.getUserCollections(ALICE);

        assertEq(collections.length, 5);

        for (uint256 i = 0; i < 5; i++) {
            assertEq(collections[i], i + 1);
        }
    }

    /*//////////////////////////////////////////////////////////////
                    totalCollections()
    //////////////////////////////////////////////////////////////*/

    /*//////////////////////////////////////////////////////////////
                        SUCCESS TESTS
    //////////////////////////////////////////////////////////////*/

    function test_TotalCollectionsReturnsZeroForNewUser() public {
        uint256 total = collection.totalCollections(CHARLIE);

        assertEq(total, 0);
    }

    function test_TotalCollectionsReturnsOneAfterCreation() public {
        _createCollection(ALICE);

        uint256 total = collection.totalCollections(ALICE);

        assertEq(total, 1);
    }

    function test_TotalCollectionsReturnsCorrectAmountForMultipleCollections() public {
        _createCollection(ALICE);
        _createCollection(ALICE);
        _createCollection(ALICE);

        uint256 total = collection.totalCollections(ALICE);

        assertEq(total, 3);
    }

    function test_TotalCollectionsSupportsMultipleUsers() public {
        _createCollection(ALICE);

        _createCollection(ALICE);

        _createCollection(BOB);

        uint256 aliceTotal = collection.totalCollections(ALICE);

        uint256 bobTotal = collection.totalCollections(BOB);

        assertEq(aliceTotal, 2);

        assertEq(bobTotal, 1);
    }

    /*//////////////////////////////////////////////////////////////
                    PROTOCOL GUARANTEE TESTS
    //////////////////////////////////////////////////////////////*/

    function test_TotalCollectionsDoesNotChangeAfterUpdate() public {
        uint256 collectionId = _createCollection(ALICE);

        vm.prank(ALICE);

        collection.updateCollection(
            collectionId, "Updated Tree", "Updated Species", "Updated Description", "ipfs://updated"
        );

        uint256 total = collection.totalCollections(ALICE);

        assertEq(total, 1);
    }

    function test_TotalCollectionsDoesNotChangeAfterArchive() public {
        uint256 collectionId = _createCollection(ALICE);

        vm.prank(ALICE);

        collection.archiveCollection(collectionId);

        uint256 total = collection.totalCollections(ALICE);

        assertEq(total, 1);
    }

    function test_TotalCollectionsMatchesGetUserCollectionsLength() public {
        _createCollection(ALICE);

        _createCollection(ALICE);

        _createCollection(ALICE);

        _createCollection(ALICE);

        uint256 total = collection.totalCollections(ALICE);

        uint256[] memory collections = collection.getUserCollections(ALICE);

        assertEq(total, collections.length);
    }

    function test_TotalCollectionsSupportsSequentialCreation() public {
        for (uint256 i = 1; i <= 5; i++) {
            _createCollection(ALICE);

            uint256 total = collection.totalCollections(ALICE);

            assertEq(total, i);
        }
    }

    /*//////////////////////////////////////////////////////////////
                    isCollectionOwner()
    //////////////////////////////////////////////////////////////*/

    /*//////////////////////////////////////////////////////////////
                        SUCCESS TESTS
    //////////////////////////////////////////////////////////////*/

    function test_IsCollectionOwnerReturnsTrueForOwner() public {
        uint256 collectionId = _createCollection(ALICE);

        bool result = collection.isCollectionOwner(collectionId, ALICE);

        assertTrue(result);
    }

    function test_IsCollectionOwnerRevertsForNonExistentCollection() public {
        vm.expectRevert();

        collection.isCollectionOwner(999, ALICE);
    }

    function test_IsCollectionOwnerSupportsMultipleUsers() public {
        uint256 aliceCollection = _createCollection(ALICE);

        uint256 bobCollection = _createCollection(BOB);

        assertTrue(collection.isCollectionOwner(aliceCollection, ALICE));

        assertTrue(collection.isCollectionOwner(bobCollection, BOB));

        assertFalse(collection.isCollectionOwner(aliceCollection, BOB));

        assertFalse(collection.isCollectionOwner(bobCollection, ALICE));
    }

    /*//////////////////////////////////////////////////////////////
                    LIFECYCLE GUARANTEE TESTS
    //////////////////////////////////////////////////////////////*/

    function test_IsCollectionOwnerRemainsTrueAfterUpdate() public {
        uint256 collectionId = _createCollection(ALICE);

        vm.prank(ALICE);

        collection.updateCollection(
            collectionId, "Updated Tree", "Updated Species", "Updated Description", "ipfs://updated"
        );

        assertTrue(collection.isCollectionOwner(collectionId, ALICE));
    }

    function test_IsCollectionOwnerRemainsTrueAfterArchive() public {
        uint256 collectionId = _createCollection(ALICE);

        vm.prank(ALICE);

        collection.archiveCollection(collectionId);

        assertTrue(collection.isCollectionOwner(collectionId, ALICE));
    }

    function test_IsCollectionOwnerReturnsFalseForDifferentAddress() public {
        uint256 collectionId = _createCollection(ALICE);

        assertFalse(collection.isCollectionOwner(collectionId, CHARLIE));
    }

    function test_IsCollectionOwnerMatchesERC721OwnerOf() public {
        uint256 collectionId = _createCollection(ALICE);

        address nftOwner = collection.ownerOf(collectionId);

        bool result = collection.isCollectionOwner(collectionId, nftOwner);

        assertTrue(result);
    }
}
