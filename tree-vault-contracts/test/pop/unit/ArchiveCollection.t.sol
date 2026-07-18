// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";

import {PoPCollectionNFT} from "../../../src/pop/PoPCollectionNFT.sol";
import {PoPStructs} from "../../../src/pop/libraries/PoPStructs.sol";

contract ArchiveCollectionTest is Test {
    /*//////////////////////////////////////////////////////////////
                                EVENTS
    //////////////////////////////////////////////////////////////*/

    event CollectionArchived(uint256 indexed collectionId);

    /*//////////////////////////////////////////////////////////////
                            STATE VARIABLES
    //////////////////////////////////////////////////////////////*/

    PoPCollectionNFT internal collection;

    address internal constant ALICE = address(1);
    address internal constant BOB = address(2);

    string internal constant NAME = "Mango Tree";

    string internal constant SPECIES = "Mangifera indica";

    string internal constant DESCRIPTION = "A beautiful mango tree.";

    string internal constant COVER_IMAGE = "ipfs://cover-image";

    string internal constant METADATA_URI = "ipfs://metadata-uri";

    /*//////////////////////////////////////////////////////////////
                                SETUP
    //////////////////////////////////////////////////////////////*/

    function setUp() public {
        collection = new PoPCollectionNFT();

        vm.prank(ALICE);

        collection.createCollection(NAME, SPECIES, DESCRIPTION, COVER_IMAGE, METADATA_URI);
    }

    /*//////////////////////////////////////////////////////////////
                            SUCCESS TESTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Updates the collection status to Archived.
    function test_ArchiveCollectionUpdatesStatus() public {
        vm.prank(ALICE);

        collection.archiveCollection(1);

        PoPStructs.Collection memory plant = collection.getCollection(1);

        assertEq(uint256(plant.status), uint256(PoPStructs.CollectionStatus.Archived));
    }

    /// @notice Owner can archive their collection.
    function test_ArchiveCollectionAllowsOwnerToArchive() public {
        vm.prank(ALICE);

        collection.archiveCollection(1);

        PoPStructs.Collection memory plant = collection.getCollection(1);

        assertEq(uint256(plant.status), uint256(PoPStructs.CollectionStatus.Archived));
    }

    /// @notice NFT ownership is preserved after archiving.
    function test_ArchiveCollectionPreservesNFTOwnership() public {
        vm.prank(ALICE);

        collection.archiveCollection(1);

        assertEq(collection.ownerOf(1), ALICE);
    }

    /// @notice Metadata URI remains unchanged after archiving.
    function test_ArchiveCollectionPreservesMetadata() public {
        vm.prank(ALICE);

        collection.archiveCollection(1);

        assertEq(collection.tokenURI(1), METADATA_URI);
    }

    /// @notice Collection data remains unchanged after archiving.
    function test_ArchiveCollectionPreservesCollectionData() public {
        vm.prank(ALICE);

        collection.archiveCollection(1);

        PoPStructs.Collection memory plant = collection.getCollection(1);

        assertEq(plant.name, NAME);

        assertEq(plant.species, SPECIES);

        assertEq(plant.description, DESCRIPTION);
    }

    /*//////////////////////////////////////////////////////////////
                            EVENT TESTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Ensures CollectionArchived is emitted.
    function test_ArchiveCollectionEmitsEvent() public {
        vm.expectEmit(true, false, false, false);

        emit CollectionArchived(1);

        vm.prank(ALICE);

        collection.archiveCollection(1);
    }

    /*//////////////////////////////////////////////////////////////
                        SECURITY TESTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Unauthorized users cannot archive collections.
    function test_RevertWhen_UnauthorizedUserArchivesCollection() public {
        vm.expectRevert(PoPCollectionNFT.PoP__Unauthorized.selector);

        vm.prank(BOB);

        collection.archiveCollection(1);
    }

    /// @notice Multiple users remain isolated.
    function test_RevertWhen_BobArchivesAliceCollection() public {
        vm.prank(BOB);

        collection.createCollection("Bob Tree", "Apple", DESCRIPTION, COVER_IMAGE, METADATA_URI);

        vm.expectRevert(PoPCollectionNFT.PoP__Unauthorized.selector);

        vm.prank(BOB);

        collection.archiveCollection(1);
    }

    /*//////////////////////////////////////////////////////////////
                            REVERT TESTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Reverts when the collection does not exist.
    function test_RevertWhen_CollectionDoesNotExist() public {
        vm.expectRevert(PoPCollectionNFT.PoP__CollectionNotFound.selector);

        vm.prank(ALICE);

        collection.archiveCollection(999);
    }

    /*//////////////////////////////////////////////////////////////
                            EDGE CASE TESTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Allows archiving after updating a collection.
    function test_ArchiveCollectionAfterUpdate() public {
        vm.startPrank(ALICE);

        collection.updateCollection(1, "Updated Tree", "", "", "");

        collection.archiveCollection(1);

        vm.stopPrank();

        PoPStructs.Collection memory plant = collection.getCollection(1);

        assertEq(plant.name, "Updated Tree");

        assertEq(uint256(plant.status), uint256(PoPStructs.CollectionStatus.Archived));
    }

    /// @notice Supports multiple collections.
    function test_ArchiveCollectionSupportsMultipleCollections() public {
        vm.startPrank(ALICE);

        collection.createCollection("Plant Two", "Orange", DESCRIPTION, COVER_IMAGE, METADATA_URI);

        collection.archiveCollection(1);

        vm.stopPrank();

        PoPStructs.Collection memory first = collection.getCollection(1);

        PoPStructs.Collection memory second = collection.getCollection(2);

        assertEq(uint256(first.status), uint256(PoPStructs.CollectionStatus.Archived));

        assertEq(uint256(second.status), uint256(PoPStructs.CollectionStatus.Active));
    }

    /// @notice Sequential operations remain valid.
    function test_ArchiveCollectionSupportsSequentialOperations() public {
        vm.startPrank(ALICE);

        collection.updateCollection(1, "My Updated Tree", "", "", "");

        collection.archiveCollection(1);

        vm.stopPrank();

        assertEq(collection.ownerOf(1), ALICE);

        assertEq(collection.tokenURI(1), METADATA_URI);

        PoPStructs.Collection memory plant = collection.getCollection(1);

        assertEq(plant.name, "My Updated Tree");

        assertEq(uint256(plant.status), uint256(PoPStructs.CollectionStatus.Archived));
    }
}
