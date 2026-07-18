// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";

import {PoPCollectionNFT} from "../../src/pop/PoPCollectionNFT.sol";
import {PoPGrowthNFT} from "../../src/pop/PoPGrowthNFT.sol";
import {TreeVault} from "../../src/TreeVault3.sol";
import {MockTreeVault} from "../../test/mocks/MockTreeVault.sol";

import {PoPStructs} from "../../src/pop/libraries/PoPStructs.sol";

contract PoPGrowthNFTFuzzTest is Test {
    PoPCollectionNFT internal collection;
    PoPGrowthNFT internal growth;
    MockTreeVault internal treeVault;

    address internal USER = address(0x1234);

    function setUp() public {
        treeVault = new MockTreeVault();

        collection = new PoPCollectionNFT();

        growth = new PoPGrowthNFT(address(collection), address(treeVault), address(this));

        collection.setGrowthContract(address(growth));
    }

    function createCollection() internal returns (uint256) {
        vm.prank(USER);

        return collection.createCollection("Tree", "Species", "Description", "ipfs://cover", "ipfs://metadata");
    }

    function uploadGrowth(uint256 collectionId, uint256 value) internal returns (uint256) {
        vm.prank(USER);

        return growth.addGrowthEntry(
            collectionId, string.concat("Growth ", vm.toString(value)), "Fuzz update", "ipfs://growth"
        );
    }

    function testFuzz_GrowthCountMatchesNumberOfUploads(uint8 uploads) public {
        uploads = uint8(bound(uploads, 1, 10));

        uint256 collectionId = createCollection();

        for (uint256 i; i < uploads; i++) {
            uploadGrowth(collectionId, i);

            vm.warp(block.timestamp + 8 days);
        }

        assertEq(collection.growthCount(collectionId), uploads);
    }

    function testFuzz_GrowthIdsAlwaysUnique(uint8 uploads) public {
        uploads = uint8(bound(uploads, 2, 10));

        uint256 collectionId = createCollection();

        uint256 previous;

        for (uint256 i; i < uploads; i++) {
            uint256 id = uploadGrowth(collectionId, i);

            if (i > 0) {
                assertTrue(id != previous);
            }

            previous = id;

            vm.warp(block.timestamp + 8 days);
        }
    }

    function testFuzz_SnapshotsNeverChange(uint256 value) public {
        uint256 safeValue = bound(value, 1 days, 365 days);

        vm.prank(USER);

        uint256 collectionId =
            collection.createCollection("Tree", "Species", "Description", "ipfs://cover", "ipfs://metadata");

        vm.prank(USER);

        uint256 growthId = growth.addGrowthEntry(
            collectionId, string.concat("Growth ", vm.toString(safeValue)), "Fuzz update", "ipfs://growth"
        );

        PoPStructs.GrowthEntry memory beforeSnapshot = growth.getGrowthEntry(growthId);

        vm.warp(block.timestamp + safeValue);

        PoPStructs.GrowthEntry memory afterSnapshot = growth.getGrowthEntry(growthId);

        assertEq(afterSnapshot.snapshot.totalSaved, beforeSnapshot.snapshot.totalSaved);

        assertEq(afterSnapshot.snapshot.treeLevel, beforeSnapshot.snapshot.treeLevel);

        assertEq(afterSnapshot.snapshot.streak, beforeSnapshot.snapshot.streak);

        assertEq(afterSnapshot.snapshot.pendingRewards, beforeSnapshot.snapshot.pendingRewards);

        assertEq(afterSnapshot.snapshot.snapshotTime, beforeSnapshot.snapshot.snapshotTime);
    }

    function testFuzz_CannotUploadToInvalidCollection(uint256 invalidId) public {
        vm.assume(invalidId > 100);

        vm.expectRevert();

        vm.prank(USER);

        growth.addGrowthEntry(invalidId, "Invalid", "Invalid", "ipfs://bad");
    }
}
