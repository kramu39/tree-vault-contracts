// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721Burnable.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/interfaces/IERC4906.sol";

import "./libraries/PoPStructs.sol";
import "./interfaces/IPoPGrowth.sol";
import "./interfaces/IPoPCollection.sol";
import "./interfaces/ITreeVault.sol";

/// @title Proof of Plant Growth NFT
/// @author Ramu
/// @notice Child NFTs representing immutable growth updates of real-world plants.
/// @dev Each NFT belongs to one Collection NFT and stores a snapshot of the owner's TreeVault progress.
contract PoPGrowthNFT is ERC721URIStorage, ERC721Burnable, Ownable, ReentrancyGuard, IPoPGrowth {
    /*//////////////////////////////////////////////////////////////
                               CONSTANTS
    //////////////////////////////////////////////////////////////*/

    uint256 public constant UPLOAD_INTERVAL = 1 days;

    /*//////////////////////////////////////////////////////////////
                               IMMUTABLES
    //////////////////////////////////////////////////////////////*/

    IPoPCollection public immutable collectionContract;
    ITreeVault public immutable treeVault;

    /*//////////////////////////////////////////////////////////////
                              STORAGE
    //////////////////////////////////////////////////////////////*/

    uint256 public nextGrowthId = 1;

    mapping(uint256 => PoPStructs.GrowthEntry) private _growthEntries;

    mapping(uint256 => uint256[]) private _collectionGrowthEntries;

    mapping(uint256 => uint256) public lastUploadTimestamp;

    /*//////////////////////////////////////////////////////////////
                                EVENTS
    //////////////////////////////////////////////////////////////*/

    event GrowthEntryCreated(
        uint256 indexed tokenId,
        uint256 indexed collectionId,
        address indexed owner,
        uint256 plantAgeDays,
        uint32 uploadNumber
    );

    event GrowthVerified(uint256 indexed tokenId);

    event GrowthRejected(uint256 indexed tokenId);

    event MetadataURIUpdated(uint256 indexed tokenId, string metadataURI);

    /*//////////////////////////////////////////////////////////////
                                ERRORS
    //////////////////////////////////////////////////////////////*/

    error PoP__CollectionNotFound();

    error PoP__GrowthEntryNotFound();

    error PoP__NotCollectionOwner();

    error PoP__UploadTooSoon();

    error PoP__EmptyMetadataURI();

    error PoP__EmptyTitle();

    error PoP__Unauthorized();

    /*//////////////////////////////////////////////////////////////
                              MODIFIERS
    //////////////////////////////////////////////////////////////*/

    modifier collectionExists(uint256 collectionId) {
        if (!collectionContract.exists(collectionId)) {
            revert PoP__CollectionNotFound();
        }
        _;
    }

    modifier growthExists(uint256 tokenId) {
        if (_ownerOf(tokenId) == address(0)) {
            revert PoP__GrowthEntryNotFound();
        }
        _;
    }

    modifier onlyCollectionOwner(uint256 collectionId) {
        if (!collectionContract.isCollectionOwner(collectionId, msg.sender)) {
            revert PoP__NotCollectionOwner();
        }
        _;
    }

    /*//////////////////////////////////////////////////////////////
                            CONSTRUCTOR
    //////////////////////////////////////////////////////////////*/

    constructor(address collectionAddress, address treeVaultAddress, address initialOwner)
        ERC721("TreeVault Proof of Plant Growth", "TV-POP-GROWTH")
        Ownable(initialOwner)
    {
        collectionContract = IPoPCollection(collectionAddress);
        treeVault = ITreeVault(treeVaultAddress);
    }

    /*//////////////////////////////////////////////////////////////
                        CORE MINTING LOGIC
    //////////////////////////////////////////////////////////////*/

    /// @inheritdoc IPoPGrowth
    function addGrowthEntry(
        uint256 collectionId,
        string calldata title,
        string calldata description,
        string calldata imageURI
    )
        external
        override
        nonReentrant
        collectionExists(collectionId)
        onlyCollectionOwner(collectionId)
        returns (uint256 tokenId)
    {
        // ---------------------------------------------------------------------
        // Validation
        // ---------------------------------------------------------------------

        if (bytes(title).length == 0) {
            revert PoP__EmptyTitle();
        }

        if (bytes(imageURI).length == 0) {
            revert PoP__EmptyMetadataURI();
        }

        if (
            lastUploadTimestamp[collectionId] != 0
                && block.timestamp < lastUploadTimestamp[collectionId] + UPLOAD_INTERVAL
        ) {
            revert PoP__UploadTooSoon();
        }

        // ---------------------------------------------------------------------
        // Effects
        // ---------------------------------------------------------------------

        lastUploadTimestamp[collectionId] = block.timestamp;

        PoPStructs.Collection memory collection = collectionContract.getCollection(collectionId);

        uint256 plantAgeDays = (block.timestamp - collection.createdAt) / 1 days;

        uint32 uploadNumber = collection.totalGrowthEntries + 1;

        PoPStructs.SavingSnapshot memory snapshot = _buildSnapshot(msg.sender);

        tokenId = nextGrowthId++;

        // ---------------------------------------------------------------------
        // Mint NFT
        // ---------------------------------------------------------------------

        _safeMint(msg.sender, tokenId);

        _setTokenURI(tokenId, imageURI);

        // ---------------------------------------------------------------------
        // Store Growth Entry
        // ---------------------------------------------------------------------

        _growthEntries[tokenId] = PoPStructs.GrowthEntry({
            id: tokenId,
            collectionId: collectionId,
            title: title,
            description: description,
            imageURI: imageURI,
            timestamp: block.timestamp,
            plantAgeDays: plantAgeDays,
            uploadNumber: uploadNumber,
            stage: _calculateGrowthStage(plantAgeDays),
            verification: PoPStructs.VerificationStatus.Pending,
            snapshot: snapshot
        });

        _collectionGrowthEntries[collectionId].push(tokenId);

        collectionContract.incrementGrowthCount(collectionId);

        // ---------------------------------------------------------------------
        // Events
        // ---------------------------------------------------------------------

        emit GrowthEntryCreated(tokenId, collectionId, msg.sender, plantAgeDays, uploadNumber);

        emit MetadataUpdate(tokenId);
    }

    function _buildSnapshot(address user) internal view returns (PoPStructs.SavingSnapshot memory snapshot) {
        (
            uint256 totalSaved,
            uint8 treeLevel,
            uint8 streak,
            uint256 pendingFlexibleRewards,
            uint256 pendingLockedRewards,
        ) = treeVault.getUserData(user);

        snapshot = PoPStructs.SavingSnapshot({
            totalSaved: totalSaved,
            treeLevel: treeLevel,
            streak: streak,
            pendingRewards: pendingFlexibleRewards + pendingLockedRewards,
            snapshotTime: block.timestamp
        });
    }

    /*//////////////////////////////////////////////////////////////
                            VIEW FUNCTIONS
    //////////////////////////////////////////////////////////////*/

    /// @inheritdoc IPoPGrowth
    function getGrowthEntries(uint256 collectionId) external view override returns (uint256[] memory) {
        return _collectionGrowthEntries[collectionId];
    }

    /// @inheritdoc IPoPGrowth
    function totalGrowthEntries(uint256 collectionId) external view override returns (uint256) {
        return _collectionGrowthEntries[collectionId].length;
    }

    /// @notice Returns a complete Growth Entry.
    function getGrowthEntry(uint256 tokenId)
        external
        view
        growthExists(tokenId)
        returns (PoPStructs.GrowthEntry memory)
    {
        return _growthEntries[tokenId];
    }

    /*//////////////////////////////////////////////////////////////
                        VERIFICATION
    //////////////////////////////////////////////////////////////*/

    function verifyGrowth(uint256 tokenId) external onlyOwner growthExists(tokenId) {
        _growthEntries[tokenId].verification = PoPStructs.VerificationStatus.Verified;

        emit GrowthVerified(tokenId);
        emit MetadataUpdate(tokenId);
    }

    function rejectGrowth(uint256 tokenId) external onlyOwner growthExists(tokenId) {
        _growthEntries[tokenId].verification = PoPStructs.VerificationStatus.Rejected;

        emit GrowthRejected(tokenId);
        emit MetadataUpdate(tokenId);
    }

    /*//////////////////////////////////////////////////////////////
                        COLLECTION COVER
    //////////////////////////////////////////////////////////////*/

    function updateCollectionCover(uint256 collectionId, uint256 tokenId)
        external
        onlyCollectionOwner(collectionId)
        growthExists(tokenId)
    {
        PoPStructs.GrowthEntry storage entry = _growthEntries[tokenId];

        if (entry.collectionId != collectionId) {
            revert PoP__GrowthEntryNotFound();
        }

        if (entry.verification != PoPStructs.VerificationStatus.Verified) {
            revert PoP__Unauthorized();
        }

        collectionContract.updateCoverImage(collectionId, entry.imageURI);
    }

    /*//////////////////////////////////////////////////////////////
                        INTERNAL HELPERS
    //////////////////////////////////////////////////////////////*/

    function _calculateGrowthStage(uint256 ageDays) internal pure returns (PoPStructs.GrowthStage) {
        if (ageDays < 7) {
            return PoPStructs.GrowthStage.Seed;
        }

        if (ageDays < 21) {
            return PoPStructs.GrowthStage.Germinated;
        }

        if (ageDays < 60) {
            return PoPStructs.GrowthStage.Seedling;
        }

        if (ageDays < 120) {
            return PoPStructs.GrowthStage.Young;
        }

        if (ageDays < 365) {
            return PoPStructs.GrowthStage.Growing;
        }

        if (ageDays < 730) {
            return PoPStructs.GrowthStage.Mature;
        }

        return PoPStructs.GrowthStage.Fruiting;
    }

    /*//////////////////////////////////////////////////////////////
                        ERC721 OVERRIDES
    //////////////////////////////////////////////////////////////*/

    function tokenURI(uint256 tokenId) public view override(ERC721, ERC721URIStorage) returns (string memory) {
        return super.tokenURI(tokenId);
    }

    function supportsInterface(bytes4 interfaceId) public view override(ERC721, ERC721URIStorage) returns (bool) {
        return super.supportsInterface(interfaceId);
    }

    /*//////////////////////////////////////////////////////////////
                            BURN
    //////////////////////////////////////////////////////////////*/

    function burn(uint256 tokenId) public override {
        delete _growthEntries[tokenId];

        super.burn(tokenId);

        emit MetadataUpdate(tokenId);
    }
}
