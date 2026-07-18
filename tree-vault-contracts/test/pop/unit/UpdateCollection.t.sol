// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";

import {PoPCollectionNFT} from "../../../src/pop/PoPCollectionNFT.sol";
import {PoPStructs} from "../../../src/pop/libraries/PoPStructs.sol";

contract UpdateCollectionTest is Test {
    /*//////////////////////////////////////////////////////////////
                                EVENTS
    //////////////////////////////////////////////////////////////*/

    event CollectionUpdated(uint256 indexed collectionId);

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

    string internal constant UPDATED_NAME = "Updated Mango Tree";

    string internal constant UPDATED_SPECIES = "Mangifera Updated";

    string internal constant UPDATED_DESCRIPTION = "An updated collection description.";

    string internal constant UPDATED_METADATA_URI = "ipfs://updated-metadata";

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

    /// @notice Updates the collection name.
    function test_UpdateCollectionUpdatesName() public {
        vm.prank(ALICE);

        collection.updateCollection(1, UPDATED_NAME, "", "", "");

        PoPStructs.Collection memory plant = collection.getCollection(1);

        assertEq(plant.name, UPDATED_NAME);

        assertEq(plant.species, SPECIES);
    }

    /// @notice Updates the collection species.
    function test_UpdateCollectionUpdatesSpecies() public {
        vm.prank(ALICE);

        collection.updateCollection(1, "", UPDATED_SPECIES, "", "");

        PoPStructs.Collection memory plant = collection.getCollection(1);

        assertEq(plant.species, UPDATED_SPECIES);

        assertEq(plant.name, NAME);
    }

    /// @notice Updates the collection description.
    function test_UpdateCollectionUpdatesDescription() public {
        vm.prank(ALICE);

        collection.updateCollection(1, "", "", UPDATED_DESCRIPTION, "");

        PoPStructs.Collection memory plant = collection.getCollection(1);

        assertEq(plant.description, UPDATED_DESCRIPTION);
    }

    /// @notice Updates the metadata URI.
    function test_UpdateCollectionUpdatesMetadataURI() public {
        vm.prank(ALICE);

        collection.updateCollection(1, "", "", "", UPDATED_METADATA_URI);

        assertEq(collection.tokenURI(1), UPDATED_METADATA_URI);
    }

    /// @notice Allows updating multiple fields simultaneously.
    function test_UpdateCollectionAllowsMultipleUpdates() public {
        vm.prank(ALICE);

        collection.updateCollection(1, UPDATED_NAME, UPDATED_SPECIES, UPDATED_DESCRIPTION, UPDATED_METADATA_URI);

        PoPStructs.Collection memory plant = collection.getCollection(1);

        assertEq(plant.name, UPDATED_NAME);

        assertEq(plant.species, UPDATED_SPECIES);

        assertEq(plant.description, UPDATED_DESCRIPTION);

        assertEq(collection.tokenURI(1), UPDATED_METADATA_URI);
    }

    /// @notice Preserves values that are not updated.
    function test_UpdateCollectionPreservesUnchangedValues() public {
        vm.prank(ALICE);

        collection.updateCollection(1, UPDATED_NAME, "", "", "");

        PoPStructs.Collection memory plant = collection.getCollection(1);

        assertEq(plant.name, UPDATED_NAME);

        assertEq(plant.species, SPECIES);

        assertEq(plant.description, DESCRIPTION);

        assertEq(collection.tokenURI(1), METADATA_URI);
    }

    /*//////////////////////////////////////////////////////////////
                            EVENT TESTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Ensures CollectionUpdated is emitted.
    function test_UpdateCollectionEmitsEvent() public {
        vm.expectEmit(true, false, false, false);

        emit CollectionUpdated(1);

        vm.prank(ALICE);

        collection.updateCollection(1, UPDATED_NAME, "", "", "");
    }

    /*//////////////////////////////////////////////////////////////
                        SECURITY TESTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Reverts when a non-owner attempts to update a collection.
    function test_RevertWhen_UnauthorizedUserUpdatesCollection() public {
        vm.expectRevert(PoPCollectionNFT.PoP__Unauthorized.selector);

        vm.prank(BOB);

        collection.updateCollection(1, UPDATED_NAME, "", "", "");
    }

    /// @notice Ensures users cannot update collections they do not own.
    function test_RevertWhen_BobUpdatesAliceCollection() public {
        vm.prank(BOB);

        collection.createCollection("Bob Tree", "Apple", DESCRIPTION, COVER_IMAGE, METADATA_URI);

        vm.expectRevert(PoPCollectionNFT.PoP__Unauthorized.selector);

        vm.prank(BOB);

        collection.updateCollection(1, UPDATED_NAME, "", "", "");
    }

    /*//////////////////////////////////////////////////////////////
                        REVERT TESTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Reverts when the collection does not exist.
    function test_RevertWhen_CollectionDoesNotExist() public {
        vm.expectRevert(PoPCollectionNFT.PoP__CollectionNotFound.selector);

        vm.prank(ALICE);

        collection.updateCollection(999, UPDATED_NAME, "", "", "");
    }

    /*//////////////////////////////////////////////////////////////
                            EDGE CASE TESTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Updating one field must not overwrite the others.
    function test_UpdateCollectionOnlyUpdatesSpecifiedField() public {
        vm.prank(ALICE);

        collection.updateCollection(1, "", UPDATED_SPECIES, "", "");

        PoPStructs.Collection memory plant = collection.getCollection(1);

        assertEq(plant.name, NAME);

        assertEq(plant.species, UPDATED_SPECIES);

        assertEq(plant.description, DESCRIPTION);

        assertEq(collection.tokenURI(1), METADATA_URI);
    }

    /// @notice Multiple sequential updates should work correctly.
    function test_UpdateCollectionAllowsSequentialUpdates() public {
        vm.startPrank(ALICE);

        collection.updateCollection(1, UPDATED_NAME, "", "", "");

        collection.updateCollection(1, "", UPDATED_SPECIES, "", "");

        collection.updateCollection(1, "", "", UPDATED_DESCRIPTION, UPDATED_METADATA_URI);

        vm.stopPrank();

        PoPStructs.Collection memory plant = collection.getCollection(1);

        assertEq(plant.name, UPDATED_NAME);

        assertEq(plant.species, UPDATED_SPECIES);

        assertEq(plant.description, UPDATED_DESCRIPTION);

        assertEq(collection.tokenURI(1), UPDATED_METADATA_URI);
    }
}
