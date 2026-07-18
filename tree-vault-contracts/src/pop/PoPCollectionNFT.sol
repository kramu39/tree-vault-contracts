// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/*//////////////////////////////////////////////////////////////
                            IMPORTS
//////////////////////////////////////////////////////////////*/

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

import "./libraries/PoPStructs.sol";
import "./interfaces/IPoPCollection.sol";

/*//////////////////////////////////////////////////////////////
                        CONTRACT
//////////////////////////////////////////////////////////////*/

/// @title Proof of Plant Collection NFT
/// @author Ramu
/// @notice Parent NFT representing a real-world plant journey.
/// @dev
/// One NFT represents one plant project.
/// Each collection can contain unlimited Growth NFTs minted by
/// the PoPGrowthNFT contract.
///
/// Example:
/// Collection #15
/// Name: My Mango Tree
/// Species: Mango
/// Owner: Alice
///
/// Growth NFTs:
/// Day 1
/// Day 18
/// Day 37
/// Day 125
///
/// Metadata is stored on IPFS.

contract PoPCollectionNFT is ERC721URIStorage, Ownable, IPoPCollection {
    using PoPStructs for PoPStructs.Collection;

    /*//////////////////////////////////////////////////////////////
                            ERRORS
    //////////////////////////////////////////////////////////////*/

    error PoP__Unauthorized();
    error PoP__CollectionNotFound();
    error PoP__InvalidGrowthContract();
    error PoP__EmptyString();
    error PoP__InvalidAddress();

    /*//////////////////////////////////////////////////////////////
                            EVENTS
    //////////////////////////////////////////////////////////////*/

    event CollectionCreated(uint256 indexed collectionId, address indexed owner, string name, string species);

    event CollectionUpdated(uint256 indexed collectionId);

    event CoverImageUpdated(uint256 indexed collectionId, string imageURI);

    event CollectionArchived(uint256 indexed collectionId);

    event CollectionReactivated(uint256 indexed collectionId);

    event GrowthCountIncremented(uint256 indexed collectionId, uint256 totalGrowthEntries);

    event GrowthContractUpdated(address indexed oldContract, address indexed newContract);

    /*//////////////////////////////////////////////////////////////
                        STATE VARIABLES
    //////////////////////////////////////////////////////////////*/

    /// @notice Next collection id.
    uint256 public nextCollectionId = 1;

    /// @notice Address of the PoPGrowthNFT contract.
    address public growthContract;

    /// @notice collectionId => Collection
    mapping(uint256 => PoPStructs.Collection) private collections;

    /// @notice owner => collection ids
    mapping(address => uint256[]) private userCollections;

    /*//////////////////////////////////////////////////////////////
                            MODIFIERS
    //////////////////////////////////////////////////////////////*/

    modifier onlyCollectionOwner(uint256 collectionId) {
        if (_ownerOf(collectionId) == address(0)) {
            revert PoP__CollectionNotFound();
        }

        if (ownerOf(collectionId) != msg.sender) {
            revert PoP__Unauthorized();
        }

        _;
    }

    modifier onlyGrowthContract() {
        if (msg.sender != growthContract) {
            revert PoP__Unauthorized();
        }

        _;
    }

    /*//////////////////////////////////////////////////////////////
                            CONSTRUCTOR
    //////////////////////////////////////////////////////////////*/

    constructor() ERC721("TreeVault Proof of Plant Collection", "TVPOP") Ownable(msg.sender) {}

    /*//////////////////////////////////////////////////////////////
                        ADMIN FUNCTIONS
    //////////////////////////////////////////////////////////////*/

    /// @notice Sets the authorized growth NFT contract.
    /// @dev Can only be changed by the owner.
    function setGrowthContract(address _growthContract) external onlyOwner {
        if (_growthContract == address(0)) {
            revert PoP__InvalidAddress();
        }

        address previous = growthContract;

        growthContract = _growthContract;

        emit GrowthContractUpdated(previous, _growthContract);
    }

    /*//////////////////////////////////////////////////////////////
                        USER FUNCTIONS
    //////////////////////////////////////////////////////////////*/

    /// @notice Creates a new Proof of Plant collection.
    /// @param name User-defined collection name.
    /// @param species Plant species.
    /// @param description Collection description.
    /// @param coverImageURI IPFS URI for the cover image.
    /// @param metadataURI IPFS URI for the ERC721 metadata JSON.
    /// @return collectionId Newly created collection id.
    function createCollection(
        string calldata name,
        string calldata species,
        string calldata description,
        string calldata coverImageURI,
        string calldata metadataURI
    ) external returns (uint256 collectionId) {
        if (bytes(name).length == 0) revert PoP__EmptyString();
        if (bytes(species).length == 0) revert PoP__EmptyString();
        if (bytes(coverImageURI).length == 0) revert PoP__EmptyString();
        if (bytes(metadataURI).length == 0) revert PoP__EmptyString();

        collectionId = nextCollectionId++;

        _safeMint(msg.sender, collectionId);

        _setTokenURI(collectionId, metadataURI);

        collections[collectionId] = PoPStructs.Collection({
            id: collectionId,
            owner: msg.sender,
            name: name,
            species: species,
            description: description,
            coverImageURI: coverImageURI,
            createdAt: block.timestamp,
            totalGrowthEntries: 0,
            status: PoPStructs.CollectionStatus.Active
        });

        userCollections[msg.sender].push(collectionId);

        emit CollectionCreated(collectionId, msg.sender, name, species);
    }

    /// @notice Updates collection information.
    function updateCollection(
        uint256 collectionId,
        string calldata name,
        string calldata species,
        string calldata description,
        string calldata metadataURI
    ) external onlyCollectionOwner(collectionId) {
        PoPStructs.Collection storage collection = collections[collectionId];

        if (bytes(name).length > 0) {
            collection.name = name;
        }

        if (bytes(species).length > 0) {
            collection.species = species;
        }

        if (bytes(description).length > 0) {
            collection.description = description;
        }

        if (bytes(metadataURI).length > 0) {
            _setTokenURI(collectionId, metadataURI);
        }

        emit CollectionUpdated(collectionId);
    }

    /// @notice Archives a collection.
    function archiveCollection(uint256 collectionId) external onlyCollectionOwner(collectionId) {
        collections[collectionId].status = PoPStructs.CollectionStatus.Archived;

        emit CollectionArchived(collectionId);
    }

    /// @notice Reactivates an archived collection.
    function reactivateCollection(uint256 collectionId) external onlyCollectionOwner(collectionId) {
        collections[collectionId].status = PoPStructs.CollectionStatus.Active;

        emit CollectionReactivated(collectionId);
    }

    /// @inheritdoc IPoPCollection
    function updateCoverImage(uint256 collectionId, string calldata imageURI)
        external
        override
        onlyCollectionOwner(collectionId)
    {
        if (bytes(imageURI).length == 0) {
            revert PoP__EmptyString();
        }

        collections[collectionId].coverImageURI = imageURI;

        emit CoverImageUpdated(collectionId, imageURI);
    }

    /// @inheritdoc IPoPCollection
    function incrementGrowthCount(uint256 collectionId) external override onlyGrowthContract {
        if (!exists(collectionId)) {
            revert PoP__CollectionNotFound();
        }

        collections[collectionId].totalGrowthEntries++;

        emit GrowthCountIncremented(collectionId, collections[collectionId].totalGrowthEntries);
    }

    /*//////////////////////////////////////////////////////////////
                            VIEW FUNCTIONS
    //////////////////////////////////////////////////////////////*/
    function isCollectionOwner(uint256 collectionId, address user) external view returns (bool) {
        return ownerOf(collectionId) == user;
    }

    /// @inheritdoc IPoPCollection
    function exists(uint256 collectionId) public view override returns (bool) {
        return _ownerOf(collectionId) != address(0);
    }

    /// @inheritdoc IPoPCollection
    function getCollection(uint256 collectionId)
        external
        view
        override
        returns (PoPStructs.Collection memory collection)
    {
        if (!exists(collectionId)) {
            revert PoP__CollectionNotFound();
        }

        return collections[collectionId];
    }

    /// @notice Returns all collection IDs owned by a user.
    function getUserCollections(address user) external view returns (uint256[] memory) {
        return userCollections[user];
    }

    /// @notice Returns the total number of collections owned by a user.
    function totalCollections(address user) external view returns (uint256) {
        return userCollections[user].length;
    }

    /// @notice Returns whether a collection is currently active.
    function isActive(uint256 collectionId) external view returns (bool) {
        if (!exists(collectionId)) {
            revert PoP__CollectionNotFound();
        }

        return collections[collectionId].status == PoPStructs.CollectionStatus.Active;
    }

    /// @notice Returns the current growth entry count.
    function growthCount(uint256 collectionId) external view returns (uint32) {
        if (!exists(collectionId)) {
            revert PoP__CollectionNotFound();
        }

        return collections[collectionId].totalGrowthEntries;
    }

    /*//////////////////////////////////////////////////////////////
                        ERC721 OVERRIDES
    //////////////////////////////////////////////////////////////*/

    /// @inheritdoc ERC721URIStorage
    function tokenURI(uint256 tokenId) public view override(ERC721URIStorage) returns (string memory) {
        return super.tokenURI(tokenId);
    }

    /// @inheritdoc ERC721URIStorage
    function supportsInterface(bytes4 interfaceId) public view override(ERC721URIStorage) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
}
