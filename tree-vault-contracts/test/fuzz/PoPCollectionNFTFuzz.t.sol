// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";

import {PoPCollectionNFT} from "../../src/pop/PoPCollectionNFT.sol";

import {PoPStructs} from "../../src/pop/libraries/PoPStructs.sol";

contract PoPCollectionNFTFuzzTest is Test {
    PoPCollectionNFT public collection;

    address internal USER = address(0x1234);

    address internal USER2 = address(0x5678);

    function setUp() public {
        collection = new PoPCollectionNFT();
    }

    function createDefaultCollection() internal returns (uint256) {
        vm.prank(USER);

        return collection.createCollection("Tree", "Mango", "Growing tree", "ipfs://cover", "ipfs://metadata");
    }

    function testFuzz_CollectionIdsAlwaysIncrease(uint8 amount) public {
        amount = uint8(bound(amount, 1, 50));

        uint256 previousId = 0;

        for (uint256 i; i < amount; i++) {
            vm.prank(USER);

            uint256 id =
                collection.createCollection("Tree", "Species", "Description", "ipfs://cover", "ipfs://metadata");

            assertGt(id, previousId);

            previousId = id;
        }
    }

    function testFuzz_CollectionsRemainIndependent(uint8 amount) public {
        amount = uint8(bound(amount, 2, 30));

        uint256[] memory ids = new uint256[](amount);

        vm.startPrank(USER);

        for (uint256 i; i < amount; i++) {
            ids[i] = collection.createCollection(
                string.concat("Tree", vm.toString(i)), "Species", "Description", "ipfs://cover", "ipfs://metadata"
            );
        }

        vm.stopPrank();

        for (uint256 i; i < amount; i++) {
            PoPStructs.Collection memory data = collection.getCollection(ids[i]);

            assertEq(data.id, ids[i]);

            assertEq(data.owner, USER);
        }
    }

    function testFuzz_TransferPreservesOwnership(address receiver) public {
        vm.assume(receiver != address(0));

        uint256 id = createDefaultCollection();

        vm.prank(USER);

        collection.transferFrom(USER, receiver, id);

        assertEq(collection.ownerOf(id), receiver);

        PoPStructs.Collection memory data = collection.getCollection(id);

        assertEq(data.owner, USER);
    }

    function testFuzz_PreviousOwnerCannotControlAfterTransfer(address receiver) public {
        vm.assume(receiver != USER && receiver != address(0));

        uint256 id = createDefaultCollection();

        vm.prank(USER);

        collection.transferFrom(USER, receiver, id);

        assertFalse(collection.isCollectionOwner(id, USER));

        assertTrue(collection.isCollectionOwner(id, receiver));
    }

    function testFuzz_InvalidCollectionAlwaysFails(uint256 invalidId) public {
        vm.assume(invalidId > 1000);

        vm.expectRevert();

        collection.getCollection(invalidId);
    }

    function testFuzz_MetadataNeverChangesAfterCreation(uint256 fuzz) public {
        uint256 id = createDefaultCollection();

        PoPStructs.Collection memory beforeData = collection.getCollection(id);

        // random blockchain movement

        vm.warp(block.timestamp + bound(fuzz, 1, 365 days));

        PoPStructs.Collection memory afterData = collection.getCollection(id);

        assertEq(beforeData.name, afterData.name);

        assertEq(beforeData.species, afterData.species);

        assertEq(beforeData.description, afterData.description);

        assertEq(beforeData.coverImageURI, afterData.coverImageURI);

        assertEq(beforeData.createdAt, afterData.createdAt);
    }
}
