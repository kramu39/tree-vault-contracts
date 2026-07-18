// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";

import {PoPCollectionNFT} from "../../../src/pop/PoPCollectionNFT.sol";

import {PoPStructs} from "../../../src/pop/libraries/PoPStructs.sol";

contract CreateCollectionTest is Test {
    /*//////////////////////////////////////////////////////////////
                                USERS
    //////////////////////////////////////////////////////////////*/

    address internal ALICE = makeAddr("alice");

    address internal BOB = makeAddr("bob");

    /*//////////////////////////////////////////////////////////////
                                STORAGE
    //////////////////////////////////////////////////////////////*/

    PoPCollectionNFT internal collection;

    /*//////////////////////////////////////////////////////////////
                                CONSTANTS
    //////////////////////////////////////////////////////////////*/

    string internal constant NAME = "My Mango Tree";

    string internal constant SPECIES = "Mango";

    string internal constant DESCRIPTION = "My first TreeVault plant.";

    string internal constant COVER_IMAGE = "ipfs://collection-image";

    string internal constant METADATA_URI = "ipfs://collection-metadata";

    /*//////////////////////////////////////////////////////////////
                                SETUP
    //////////////////////////////////////////////////////////////*/

    function setUp() public {
        collection = new PoPCollectionNFT();
    }

    /*//////////////////////////////////////////////////////////////
                                MODIFIERS
    //////////////////////////////////////////////////////////////*/

    modifier collectionCreated() {
        vm.prank(ALICE);

        collection.createCollection(NAME, SPECIES, DESCRIPTION, COVER_IMAGE, METADATA_URI);

        _;
    }

    /*//////////////////////////////////////////////////////////////
                        SUCCESSFUL CREATION TESTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Ensures an NFT is minted successfully.
    function test_CreateCollectionMintsNFT() public collectionCreated {
        assertEq(collection.ownerOf(1), ALICE);
    }

    /// @notice Ensures collections exist after creation.
    function test_CreateCollectionExists() public collectionCreated {
        assertTrue(collection.exists(1));
    }

    /// @notice Ensures collection ownership is correct.
    function test_CreateCollectionSetsOwner() public collectionCreated {
        PoPStructs.Collection memory plant = collection.getCollection(1);

        assertEq(plant.owner, ALICE);
    }

    /// @notice Ensures collection IDs increment correctly.
    function test_CreateCollectionIncrementsNextCollectionId() public collectionCreated {
        assertEq(collection.nextCollectionId(), 2);
    }

    /*//////////////////////////////////////////////////////////////
                    COLLECTION STORAGE TESTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Ensures the collection name is stored correctly.
    function test_CreateCollectionStoresName() public collectionCreated {
        PoPStructs.Collection memory plant = collection.getCollection(1);

        assertEq(plant.name, NAME);
    }

    /// @notice Ensures the species is stored correctly.
    function test_CreateCollectionStoresSpecies() public collectionCreated {
        PoPStructs.Collection memory plant = collection.getCollection(1);

        assertEq(plant.species, SPECIES);
    }

    /// @notice Ensures the description is stored correctly.
    function test_CreateCollectionStoresDescription() public collectionCreated {
        PoPStructs.Collection memory plant = collection.getCollection(1);

        assertEq(plant.description, DESCRIPTION);
    }

    /// @notice Ensures the cover image URI is stored correctly.
    function test_CreateCollectionStoresCoverImageURI() public collectionCreated {
        PoPStructs.Collection memory plant = collection.getCollection(1);

        assertEq(plant.coverImageURI, COVER_IMAGE);
    }

    /// @notice Ensures collections begin with zero growth entries.
    function test_CreateCollectionStartsWithZeroGrowthEntries() public collectionCreated {
        PoPStructs.Collection memory plant = collection.getCollection(1);

        assertEq(plant.totalGrowthEntries, 0);
    }

    /// @notice Ensures collections begin as Active.
    function test_CreateCollectionStartsAsActive() public collectionCreated {
        PoPStructs.Collection memory plant = collection.getCollection(1);

        assertEq(uint256(plant.status), uint256(PoPStructs.CollectionStatus.Active));
    }

    /// @notice Ensures tokenURI stores the metadata URI.
    function test_CreateCollectionStoresMetadataURI() public collectionCreated {
        assertEq(collection.tokenURI(1), METADATA_URI);
    }

    /*//////////////////////////////////////////////////////////////
                        USER COLLECTION TESTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Ensures user collections are updated correctly.
    function test_CreateCollectionAddsUserCollection() public collectionCreated {
        uint256[] memory collections = collection.getUserCollections(ALICE);

        assertEq(collections.length, 1);

        assertEq(collections[0], 1);
    }

    /// @notice Ensures users can own multiple collections.
    function test_CreateCollectionSupportsMultipleCollections() public {
        vm.startPrank(ALICE);

        collection.createCollection(NAME, SPECIES, DESCRIPTION, COVER_IMAGE, METADATA_URI);

        collection.createCollection("My Orange Tree", "Orange", DESCRIPTION, COVER_IMAGE, METADATA_URI);

        vm.stopPrank();

        uint256[] memory collections = collection.getUserCollections(ALICE);

        assertEq(collections.length, 2);

        assertEq(collections[0], 1);

        assertEq(collections[1], 2);
    }

    /// @notice Ensures multiple users can create collections.
    function test_CreateCollectionSupportsMultipleUsers() public {
        vm.prank(ALICE);

        collection.createCollection(NAME, SPECIES, DESCRIPTION, COVER_IMAGE, METADATA_URI);

        vm.prank(BOB);

        collection.createCollection("Bob's Mango Tree", SPECIES, DESCRIPTION, COVER_IMAGE, METADATA_URI);

        uint256[] memory aliceCollections = collection.getUserCollections(ALICE);

        uint256[] memory bobCollections = collection.getUserCollections(BOB);

        assertEq(aliceCollections.length, 1);

        assertEq(bobCollections.length, 1);

        assertEq(aliceCollections[0], 1);

        assertEq(bobCollections[0], 2);
    }

    /*//////////////////////////////////////////////////////////////
                        COLLECTION COUNT TESTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Ensures collection IDs increment correctly.
    function test_CreateCollectionStoresCorrectCollectionIds() public {
        vm.startPrank(ALICE);

        collection.createCollection(NAME, SPECIES, DESCRIPTION, COVER_IMAGE, METADATA_URI);

        collection.createCollection("Second Collection", "Orange", DESCRIPTION, COVER_IMAGE, METADATA_URI);

        vm.stopPrank();

        assertTrue(collection.exists(1));

        assertTrue(collection.exists(2));

        assertEq(collection.nextCollectionId(), 3);
    }

    /// @notice Ensures createdAt is initialized correctly.
    function test_CreateCollectionStoresCreatedTimestamp() public collectionCreated {
        PoPStructs.Collection memory plant = collection.getCollection(1);

        assertEq(plant.createdAt, block.timestamp);
    }

    /*//////////////////////////////////////////////////////////////
                                EVENTS
    //////////////////////////////////////////////////////////////*/

    event CollectionCreated(uint256 indexed collectionId, address indexed owner, string name, string species);

    /*//////////////////////////////////////////////////////////////
                            EVENT TESTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Ensures CollectionCreated is emitted correctly.
    function test_CreateCollectionEmitsEvent() public {
        vm.expectEmit(true, true, false, false);

        emit CollectionCreated(1, ALICE, NAME, SPECIES);

        vm.prank(ALICE);

        collection.createCollection(NAME, SPECIES, DESCRIPTION, COVER_IMAGE, METADATA_URI);
    }

    /*//////////////////////////////////////////////////////////////
                            REVERT TESTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Reverts when the name is empty.
    function test_RevertWhen_NameIsEmpty() public {
        vm.expectRevert(PoPCollectionNFT.PoP__EmptyString.selector);

        vm.prank(ALICE);

        collection.createCollection("", SPECIES, DESCRIPTION, COVER_IMAGE, METADATA_URI);
    }

    /// @notice Reverts when the species is empty.
    function test_RevertWhen_SpeciesIsEmpty() public {
        vm.expectRevert(PoPCollectionNFT.PoP__EmptyString.selector);

        vm.prank(ALICE);

        collection.createCollection(NAME, "", DESCRIPTION, COVER_IMAGE, METADATA_URI);
    }

    /// @notice Reverts when the cover image URI is empty.
    function test_RevertWhen_CoverImageIsEmpty() public {
        vm.expectRevert(PoPCollectionNFT.PoP__EmptyString.selector);

        vm.prank(ALICE);

        collection.createCollection(NAME, SPECIES, DESCRIPTION, "", METADATA_URI);
    }

    /// @notice Reverts when the metadata URI is empty.
    function test_RevertWhen_MetadataURIIsEmpty() public {
        vm.expectRevert(PoPCollectionNFT.PoP__EmptyString.selector);

        vm.prank(ALICE);

        collection.createCollection(NAME, SPECIES, DESCRIPTION, COVER_IMAGE, "");
    }
}
