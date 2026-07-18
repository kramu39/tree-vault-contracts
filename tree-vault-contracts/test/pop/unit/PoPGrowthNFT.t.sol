// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {IERC721} from "@openzeppelin/contracts/token/ERC721/IERC721.sol";

import {PoPGrowthNFT} from "../../../src/pop/PoPGrowthNFT.sol";
import {PoPCollectionNFT} from "../../../src/pop/PoPCollectionNFT.sol";
import "../../../src/pop/libraries/PoPStructs.sol";
import "../../mocks/MockTreeVault.sol";
import "../../../src/pop/PoPGrowthNFT.sol";

contract PoPGrowthNFTTest is Test {
    PoPGrowthNFT public growth;
    PoPCollectionNFT public collection;

    address public OWNER = address(1);
    MockTreeVault public mockTreeVault;

    address public USER = address(10);
    address public ALICE = address(10);
    address public BOB = address(20);

    string constant NAME = "My Mango Tree";

    string constant SPECIES = "Mango";

    string constant DESCRIPTION = "Growing mango tree";

    string constant COVER_URI = "ipfs://cover";

    string constant METADATA_URI = "ipfs://metadata";

    string constant TITLE = "Day 1 Growth";

    string constant GROWTH_DESCRIPTION = "First growth update";

    string constant IMAGE_URI = "ipfs://growth-image";

    function setUp() public {
        collection = new PoPCollectionNFT();

        mockTreeVault = new MockTreeVault();

        growth = new PoPGrowthNFT(address(collection), address(mockTreeVault), OWNER);
        collection.setGrowthContract(address(growth));
    }

    /*//////////////////////////////////////////////////////////////
                        DEPLOYMENT TESTS
    //////////////////////////////////////////////////////////////*/

    function createTestCollection() internal returns (uint256) {
        vm.prank(USER);

        return
            collection.createCollection(
                "My Mango Tree", "Mango", "Growing mango tree", "ipfs://cover", "ipfs://metadata"
            );
    }

    function createGrowthEntry() internal returns (uint256 collectionId) {
        collectionId = createTestCollection();

        vm.prank(USER);

        growth.addGrowthEntry(collectionId, "Day 1 Growth", "First growth update", "ipfs://growth-image");
    }

    function createCollectionAndGrowth() internal {
        vm.startPrank(ALICE);

        collection.createCollection(NAME, SPECIES, DESCRIPTION, COVER_URI, METADATA_URI);

        growth.addGrowthEntry(1, TITLE, GROWTH_DESCRIPTION, IMAGE_URI);

        vm.stopPrank();
    }

    function test_ContractDeploysSuccessfully() public {
        assert(address(growth) != address(0));
    }

    function test_NameIsCorrect() public {
        assertEq(growth.name(), "TreeVault Proof of Plant Growth");
    }

    function test_SymbolIsCorrect() public {
        assertEq(growth.symbol(), "TV-POP-GROWTH");
    }

    function test_CollectionContractIsStored() public {
        assertEq(address(growth.collectionContract()), address(collection));
    }

    function test_NextGrowthIdStartsAtOne() public {
        assertEq(growth.nextGrowthId(), 1);
    }

    function test_TreeVaultAddressIsStored() public {
        assertEq(address(growth.treeVault()), address(mockTreeVault));
    }

    function test_InitialOwnerIsCorrect() public {
        assertEq(growth.owner(), OWNER);
    }

    function test_CollectionAndTreeVaultAreDifferentContracts() public {
        assertNotEq(address(growth.collectionContract()), address(growth.treeVault()));
    }

    function test_AddGrowthEntryMintsNFT() public {
        uint256 collectionId = createTestCollection();

        vm.prank(USER);

        growth.addGrowthEntry(collectionId, "Day 1 Growth", "First growth update", "ipfs://growth-image");

        assertEq(growth.nextGrowthId(), 2);

        assertEq(growth.ownerOf(1), USER);
    }

    function test_AddGrowthEntryStoresCollectionId() public {
        uint256 collectionId = createGrowthEntry();

        PoPStructs.GrowthEntry memory entry = growth.getGrowthEntry(1);

        assertEq(entry.collectionId, collectionId);
    }

    function test_AddGrowthEntryStoresTitle() public {
        createGrowthEntry();

        PoPStructs.GrowthEntry memory entry = growth.getGrowthEntry(1);

        assertEq(entry.title, "Day 1 Growth");
    }

    function test_AddGrowthEntryStoresDescription() public {
        createGrowthEntry();

        PoPStructs.GrowthEntry memory entry = growth.getGrowthEntry(1);

        assertEq(entry.description, "First growth update");
    }

    function test_AddGrowthEntryStoresImageURI() public {
        createGrowthEntry();

        PoPStructs.GrowthEntry memory entry = growth.getGrowthEntry(1);

        assertEq(entry.imageURI, "ipfs://growth-image");
    }

    function test_AddGrowthEntryStartsPending() public {
        createGrowthEntry();

        PoPStructs.GrowthEntry memory entry = growth.getGrowthEntry(1);

        assertEq(uint8(entry.verification), uint8(PoPStructs.VerificationStatus.Pending));
    }

    function test_AddGrowthEntryStartsWithCorrectUploadNumber() public {
        createGrowthEntry();

        PoPStructs.GrowthEntry memory entry = growth.getGrowthEntry(1);

        assertEq(entry.uploadNumber, 1);
    }

    function test_AddGrowthEntryStoresTimestamp() public {
        createGrowthEntry();

        PoPStructs.GrowthEntry memory entry = growth.getGrowthEntry(1);

        assertGt(entry.timestamp, 0);
    }

    function test_AddGrowthEntryStoresTotalSaved() public {
        createGrowthEntry();

        PoPStructs.GrowthEntry memory entry = growth.getGrowthEntry(1);

        assertEq(entry.snapshot.totalSaved, 100 ether);
    }

    function test_AddGrowthEntryStoresTreeLevel() public {
        createGrowthEntry();

        PoPStructs.GrowthEntry memory entry = growth.getGrowthEntry(1);

        assertEq(entry.snapshot.treeLevel, 5);
    }

    function test_AddGrowthEntryStoresStreak() public {
        createGrowthEntry();

        PoPStructs.GrowthEntry memory entry = growth.getGrowthEntry(1);

        assertEq(entry.snapshot.streak, 10);
    }

    function test_AddGrowthEntryStoresPendingRewards() public {
        createGrowthEntry();

        PoPStructs.GrowthEntry memory entry = growth.getGrowthEntry(1);

        assertEq(entry.snapshot.pendingRewards, 25 ether);
    }

    function test_AddGrowthEntryStoresSnapshotTimestamp() public {
        createGrowthEntry();

        PoPStructs.GrowthEntry memory entry = growth.getGrowthEntry(1);

        assertGt(entry.snapshot.snapshotTime, 0);
    }

    function test_AddGrowthEntryCreatesSnapshot() public {
        createGrowthEntry();

        PoPStructs.GrowthEntry memory entry = growth.getGrowthEntry(1);

        assertTrue(entry.snapshot.totalSaved > 0);

        assertTrue(entry.snapshot.snapshotTime > 0);
    }

    function test_GetGrowthEntriesReturnsSingleGrowthNFT() public {
        createCollectionAndGrowth();

        uint256[] memory entries = growth.getGrowthEntries(1);

        assertEq(entries.length, 1);
        assertEq(entries[0], 1);
    }

    function test_TotalGrowthEntriesReturnsOne() public {
        createCollectionAndGrowth();

        assertEq(growth.totalGrowthEntries(1), 1);
    }

    function test_TotalGrowthEntriesReturnsCorrectAmount() public {
        vm.startPrank(ALICE);

        collection.createCollection(NAME, SPECIES, DESCRIPTION, COVER_URI, METADATA_URI);

        growth.addGrowthEntry(1, TITLE, GROWTH_DESCRIPTION, IMAGE_URI);

        vm.warp(block.timestamp + 1 days);

        growth.addGrowthEntry(1, "Day 2", "Second update", IMAGE_URI);

        vm.stopPrank();

        assertEq(growth.totalGrowthEntries(1), 2);
    }

    function test_GetGrowthEntriesPreservesOrder() public {
        vm.startPrank(ALICE);

        collection.createCollection(NAME, SPECIES, DESCRIPTION, COVER_URI, METADATA_URI);

        growth.addGrowthEntry(1, TITLE, GROWTH_DESCRIPTION, IMAGE_URI);

        vm.warp(block.timestamp + 1 days);

        growth.addGrowthEntry(1, "Day 2", "Second update", IMAGE_URI);

        vm.stopPrank();

        uint256[] memory entries = growth.getGrowthEntries(1);

        assertEq(entries.length, 2);
        assertEq(entries[0], 1);
        assertEq(entries[1], 2);
    }

    function test_GetGrowthEntriesReturnsEmptyArray() public {
        vm.prank(ALICE);

        collection.createCollection(NAME, SPECIES, DESCRIPTION, COVER_URI, METADATA_URI);

        uint256[] memory entries = growth.getGrowthEntries(1);

        assertEq(entries.length, 0);
    }

    function test_TotalGrowthEntriesReturnsZero() public {
        vm.prank(ALICE);

        collection.createCollection(NAME, SPECIES, DESCRIPTION, COVER_URI, METADATA_URI);

        assertEq(growth.totalGrowthEntries(1), 0);
    }

    function test_RevertWhen_CollectionDoesNotExist() public {
        vm.prank(ALICE);

        vm.expectRevert(PoPGrowthNFT.PoP__CollectionNotFound.selector);

        growth.addGrowthEntry(999, TITLE, GROWTH_DESCRIPTION, IMAGE_URI);
    }

    function test_RevertWhen_NotCollectionOwner() public {
        vm.prank(ALICE);

        collection.createCollection(NAME, SPECIES, DESCRIPTION, COVER_URI, METADATA_URI);

        vm.prank(BOB);

        vm.expectRevert(PoPGrowthNFT.PoP__NotCollectionOwner.selector);

        growth.addGrowthEntry(1, TITLE, GROWTH_DESCRIPTION, IMAGE_URI);
    }

    function test_RevertWhen_TitleIsEmpty() public {
        vm.prank(ALICE);

        collection.createCollection(NAME, SPECIES, DESCRIPTION, COVER_URI, METADATA_URI);

        vm.prank(ALICE);

        vm.expectRevert(PoPGrowthNFT.PoP__EmptyTitle.selector);

        growth.addGrowthEntry(1, "", GROWTH_DESCRIPTION, IMAGE_URI);
    }

    function test_RevertWhen_ImageURIIsEmpty() public {
        vm.prank(ALICE);

        collection.createCollection(NAME, SPECIES, DESCRIPTION, COVER_URI, METADATA_URI);

        vm.prank(ALICE);

        vm.expectRevert(PoPGrowthNFT.PoP__EmptyMetadataURI.selector);

        growth.addGrowthEntry(1, TITLE, GROWTH_DESCRIPTION, "");
    }

    function test_RevertWhen_UploadTooSoon() public {
        vm.startPrank(ALICE);

        collection.createCollection(NAME, SPECIES, DESCRIPTION, COVER_URI, METADATA_URI);

        growth.addGrowthEntry(1, TITLE, GROWTH_DESCRIPTION, IMAGE_URI);

        vm.expectRevert(PoPGrowthNFT.PoP__UploadTooSoon.selector);

        growth.addGrowthEntry(1, "Second Upload", "Too early", IMAGE_URI);

        vm.stopPrank();
    }

    function test_LastUploadTimestampIsUpdated() public {
        vm.prank(ALICE);

        collection.createCollection(NAME, SPECIES, DESCRIPTION, COVER_URI, METADATA_URI);

        uint256 currentTime = block.timestamp;

        vm.prank(ALICE);

        growth.addGrowthEntry(1, TITLE, GROWTH_DESCRIPTION, IMAGE_URI);

        assertEq(growth.lastUploadTimestamp(1), currentTime);
    }

    function test_VerifyGrowthChangesStatus() public {
        createCollectionAndGrowth();

        vm.prank(OWNER);
        growth.verifyGrowth(1);

        PoPStructs.GrowthEntry memory entry = growth.getGrowthEntry(1);

        assertEq(uint256(entry.verification), uint256(PoPStructs.VerificationStatus.Verified));
    }

    function test_RejectGrowthChangesStatus() public {
        createCollectionAndGrowth();

        vm.prank(OWNER);
        growth.rejectGrowth(1);

        PoPStructs.GrowthEntry memory entry = growth.getGrowthEntry(1);

        assertEq(uint256(entry.verification), uint256(PoPStructs.VerificationStatus.Rejected));
    }

    function test_RevertWhen_NonOwnerVerifiesGrowth() public {
        createCollectionAndGrowth();

        vm.prank(ALICE);

        vm.expectRevert();

        growth.verifyGrowth(1);
    }

    function test_RevertWhen_NonOwnerRejectsGrowth() public {
        createCollectionAndGrowth();

        vm.prank(ALICE);

        vm.expectRevert();

        growth.rejectGrowth(1);
    }

    function test_RevertWhen_RejectingNonExistentGrowth() public {
        vm.prank(OWNER);

        vm.expectRevert(PoPGrowthNFT.PoP__GrowthEntryNotFound.selector);

        growth.rejectGrowth(999);
    }

    function test_VerifyGrowthUpdatesPendingStatus() public {
        createCollectionAndGrowth();

        PoPStructs.GrowthEntry memory beforeEntry = growth.getGrowthEntry(1);

        assertEq(uint256(beforeEntry.verification), uint256(PoPStructs.VerificationStatus.Pending));

        vm.prank(OWNER);
        growth.verifyGrowth(1);

        PoPStructs.GrowthEntry memory afterEntry = growth.getGrowthEntry(1);

        assertEq(uint256(afterEntry.verification), uint256(PoPStructs.VerificationStatus.Verified));
    }

    function test_RejectGrowthUpdatesPendingStatus() public {
        createCollectionAndGrowth();

        PoPStructs.GrowthEntry memory beforeEntry = growth.getGrowthEntry(1);

        assertEq(uint256(beforeEntry.verification), uint256(PoPStructs.VerificationStatus.Pending));

        vm.prank(OWNER);
        growth.rejectGrowth(1);

        PoPStructs.GrowthEntry memory afterEntry = growth.getGrowthEntry(1);

        assertEq(uint256(afterEntry.verification), uint256(PoPStructs.VerificationStatus.Rejected));
    }

    function test_OwnerCanBurnGrowthNFT() public {
        createCollectionAndGrowth();

        // Ensure Alice owns the NFT.
        assertEq(growth.ownerOf(1), ALICE);

        // Alice burns her NFT.
        vm.prank(ALICE);
        growth.burn(1);

        // The token should no longer exist.
        vm.expectRevert();
        growth.ownerOf(1);
    }

    function test_BurnDeletesGrowthEntry() public {
        createCollectionAndGrowth();

        vm.prank(ALICE);
        growth.burn(1);

        vm.expectRevert();
        growth.getGrowthEntry(1);
    }

    function test_RevertWhen_NonOwnerBurns() public {
        createCollectionAndGrowth();

        // Bob attempts to burn Alice's NFT.
        vm.prank(BOB);

        vm.expectRevert();
        growth.burn(1);
    }

    function test_BurningDoesNotResetNextGrowthId() public {
        createCollectionAndGrowth();

        // Mint token #2.
        vm.warp(block.timestamp + 1 days);

        vm.prank(ALICE);
        growth.addGrowthEntry(1, "Day 2", "Second upload", "ipfs://2");

        // Verify token #2 exists.
        assertEq(growth.ownerOf(2), ALICE);

        // Burn token #2.
        vm.prank(ALICE);
        growth.burn(2);

        // Mint again.
        vm.warp(block.timestamp + 1 days);

        vm.prank(ALICE);
        uint256 tokenId = growth.addGrowthEntry(1, "Day 3", "Third upload", "ipfs://3");

        // IDs must continue increasing.
        assertEq(tokenId, 3);

        // Token #2 must remain burned.
        vm.expectRevert();
        growth.ownerOf(2);

        // Token #3 must exist.
        assertEq(growth.ownerOf(3), ALICE);
    }

    function test_BurnDoesNotChangeCollectionGrowthCount() public {
        createCollectionAndGrowth();

        vm.warp(block.timestamp + 1 days);

        vm.prank(ALICE);
        growth.addGrowthEntry(1, "Day 2 Growth", "Second upload", "ipfs://second-image");

        vm.warp(block.timestamp + 1 days);

        vm.prank(ALICE);
        growth.addGrowthEntry(1, "Day 3 Growth", "Third upload", "ipfs://third-image");

        // Collection should contain three uploads.
        assertEq(collection.growthCount(1), 3);

        // Burn one NFT.
        vm.prank(ALICE);
        growth.burn(2);

        // Historical record must remain unchanged.
        assertEq(collection.growthCount(1), 3);
    }

    function test_MultipleBurnsDoNotBreakMinting() public {
        createCollectionAndGrowth();

        vm.warp(block.timestamp + 1 days);

        vm.prank(ALICE);
        growth.addGrowthEntry(1, "Day 2", "Second", "ipfs://2");

        vm.prank(ALICE);
        growth.burn(1);

        vm.prank(ALICE);
        growth.burn(2);

        vm.warp(block.timestamp + 1 days);

        vm.prank(ALICE);

        uint256 tokenId = growth.addGrowthEntry(1, "Day 3", "Third", "ipfs://3");

        // IDs should continue increasing.
        assertEq(tokenId, 3);
    }

    /// @notice Checks ERC721 interface support.
    function test_SupportsERC721Interface() public view {
        assertTrue(growth.supportsInterface(type(IERC721).interfaceId));
    }

    /// @notice Owner can approve another address.
    function test_ApproveUpdatesApprovedAddress() public {
        createCollectionAndGrowth();

        address BOB = makeAddr("BOB");

        vm.prank(ALICE);
        growth.approve(BOB, 1);

        assertEq(growth.getApproved(1), BOB);
    }

    /// @notice Owner can set approval for all.
    function test_SetApprovalForAllWorks() public {
        address BOB = makeAddr("BOB");

        vm.prank(ALICE);
        growth.setApprovalForAll(BOB, true);

        assertTrue(growth.isApprovedForAll(ALICE, BOB));

        vm.prank(ALICE);
        growth.setApprovalForAll(BOB, false);

        assertFalse(growth.isApprovedForAll(ALICE, BOB));
    }

    /// @notice Approved address can transfer NFT.
    function test_TransferFromWorks() public {
        createCollectionAndGrowth();

        address BOB = makeAddr("BOB");

        vm.startPrank(ALICE);

        growth.approve(BOB, 1);

        vm.stopPrank();

        vm.prank(BOB);
        growth.transferFrom(ALICE, BOB, 1);

        assertEq(growth.ownerOf(1), BOB);
    }

    /// @notice Safe transfers work correctly.
    function test_SafeTransferFromWorks() public {
        createCollectionAndGrowth();

        address BOB = makeAddr("BOB");

        vm.startPrank(ALICE);

        growth.approve(BOB, 1);

        vm.stopPrank();

        vm.prank(BOB);
        growth.safeTransferFrom(ALICE, BOB, 1);

        assertEq(growth.ownerOf(1), BOB);
    }

    /// @notice Non owners cannot transfer NFTs.
    function test_RevertWhen_NonOwnerTransfersNFT() public {
        createCollectionAndGrowth();

        address BOB = makeAddr("BOB");

        vm.prank(BOB);
        vm.expectRevert();

        growth.transferFrom(ALICE, BOB, 1);
    }

    /// @notice Non approved addresses cannot safe transfer NFTs.
    function test_RevertWhen_NonApprovedSafeTransfersNFT() public {
        createCollectionAndGrowth();

        address BOB = makeAddr("BOB");

        vm.prank(BOB);
        vm.expectRevert();

        growth.safeTransferFrom(ALICE, BOB, 1);
    }

    /// @notice Approvals are cleared after transfer.
    function test_ApprovalIsClearedAfterTransfer() public {
        createCollectionAndGrowth();

        address BOB = makeAddr("BOB");
        address CHARLIE = makeAddr("CHARLIE");

        vm.startPrank(ALICE);

        growth.approve(BOB, 1);

        vm.stopPrank();

        vm.prank(BOB);
        growth.transferFrom(ALICE, CHARLIE, 1);

        assertEq(growth.getApproved(1), address(0));
    }

    /*//////////////////////////////////////////////////////////////
                        SECURITY TESTS
    //////////////////////////////////////////////////////////////*/

    function test_TransferDoesNotChangeSnapshotData() public {
        createCollectionAndGrowth();

        PoPStructs.GrowthEntry memory beforeTransfer = growth.getGrowthEntry(1);

        vm.prank(ALICE);
        growth.transferFrom(ALICE, BOB, 1);

        PoPStructs.GrowthEntry memory afterTransfer = growth.getGrowthEntry(1);

        assertEq(beforeTransfer.snapshot.totalSaved, afterTransfer.snapshot.totalSaved);

        assertEq(beforeTransfer.snapshot.treeLevel, afterTransfer.snapshot.treeLevel);

        assertEq(beforeTransfer.snapshot.streak, afterTransfer.snapshot.streak);

        assertEq(beforeTransfer.snapshot.pendingRewards, afterTransfer.snapshot.pendingRewards);

        assertEq(beforeTransfer.snapshot.snapshotTime, afterTransfer.snapshot.snapshotTime);
    }

    function test_TransferDoesNotChangeGrowthCount() public {
        createCollectionAndGrowth();

        uint256 beforeTransfer = collection.growthCount(1);

        vm.prank(ALICE);
        growth.transferFrom(ALICE, BOB, 1);

        uint256 afterTransfer = collection.growthCount(1);

        assertEq(beforeTransfer, afterTransfer);
    }

    function test_TransferDoesNotChangeUploadNumber() public {
        createCollectionAndGrowth();

        PoPStructs.GrowthEntry memory beforeTransfer = growth.getGrowthEntry(1);

        vm.prank(ALICE);
        growth.transferFrom(ALICE, BOB, 1);

        PoPStructs.GrowthEntry memory afterTransfer = growth.getGrowthEntry(1);

        assertEq(beforeTransfer.uploadNumber, afterTransfer.uploadNumber);
    }

    function test_TransferDoesNotChangeTimestamp() public {
        createCollectionAndGrowth();

        PoPStructs.GrowthEntry memory beforeTransfer = growth.getGrowthEntry(1);

        vm.prank(ALICE);
        growth.transferFrom(ALICE, BOB, 1);

        PoPStructs.GrowthEntry memory afterTransfer = growth.getGrowthEntry(1);

        assertEq(beforeTransfer.timestamp, afterTransfer.timestamp);
    }

    function test_NextGrowthIdAlwaysIncrements() public {
        createCollectionAndGrowth();

        vm.warp(block.timestamp + 7 days + 1);

        vm.prank(ALICE);
        growth.addGrowthEntry(1, "Growth 2", "Second Growth", "ipfs://growth2");

        vm.warp(block.timestamp + 7 days + 1);

        vm.prank(ALICE);
        growth.addGrowthEntry(1, "Growth 3", "Third Growth", "ipfs://growth3");

        assertEq(growth.nextGrowthId(), 4);
    }
}
