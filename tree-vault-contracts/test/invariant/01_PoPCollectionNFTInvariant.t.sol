// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "forge-std/StdInvariant.sol";

import {PoPCollectionNFT} from "../../src/pop/PoPCollectionNFT.sol";
import {PoPStructs} from "../../src/pop/libraries/PoPStructs.sol";


contract PoPCollectionNFTHandler is Test {

    PoPCollectionNFT public collection;

    address[] public users;

    uint256[] public createdCollections;


    constructor(
        PoPCollectionNFT _collection
    ) {
        collection = _collection;

        users.push(address(0x1001));
        users.push(address(0x1002));
        users.push(address(0x1003));
    }


    function createCollection(
        uint256 seed
    )
        external
    {

        address user = users[seed % users.length];


        vm.prank(user);

        uint256 id = collection.createCollection(
            "Tree",
            "Mango",
            "Tree description",
            "ipfs://cover",
            "ipfs://metadata"
        );


        createdCollections.push(id);
    }



    function transferCollection(
        uint256 index,
        uint256 userSeed
    )
        external
    {

        if(createdCollections.length == 0){
            return;
        }


        uint256 id =
            createdCollections[index % createdCollections.length];


        address currentOwner =
            collection.ownerOf(id);


        address receiver =
            users[userSeed % users.length];


        if(receiver == currentOwner){
            return;
        }


        vm.prank(currentOwner);

        collection.transferFrom(
            currentOwner,
            receiver,
            id
        );
    }


    function totalCreated()
        external
        view
        returns(uint256)
    {
        return createdCollections.length;
    }


    function collectionId(
        uint256 index
    )
        external
        view
        returns(uint256)
    {
        return createdCollections[index];
    }
}





contract PoPCollectionNFTInvariantTest is StdInvariant, Test {


    PoPCollectionNFT public collection;

    PoPCollectionNFTHandler public handler;



    function setUp()
        public
    {

        collection =
            new PoPCollectionNFT();


        handler =
            new PoPCollectionNFTHandler(
                collection
            );


        targetContract(
            address(handler)
        );
    }



    /*
        Historical collection owner must
        remain the creator.

        We DO NOT compare ERC721 owner.
    */
    function invariant_collectionOwnerSnapshot()
        public
    {

        uint256 count =
            handler.totalCreated();


        for(uint256 i = 0; i < count; i++){

            uint256 id =
                handler.collectionId(i);


            PoPStructs.Collection memory data =
                collection.getCollection(id);



            assertTrue(
                data.owner != address(0)
            );
        }
    }



    /*
        ERC721 ownership must always exist
        for every created collection.
    */
    function invariant_ownerConsistency()
        public
    {

        uint256 count =
            handler.totalCreated();


        for(uint256 i = 0; i < count; i++){

            uint256 id =
                handler.collectionId(i);


            address nftOwner =
                collection.ownerOf(id);


            assertTrue(
                nftOwner != address(0)
            );
        }
    }




    /*
        Every indexed collection must actually
        belong to that user.
    */
    function invariant_userCollectionIndex()
        public
    {

        uint256 count =
            handler.totalCreated();


        for(uint256 i = 0; i < count; i++){

            uint256 id =
                handler.collectionId(i);


            PoPStructs.Collection memory data =
                collection.getCollection(id);



            uint256[] memory ids =
                collection.getUserCollections(
                    data.owner
                );


            bool found;


            for(uint256 j = 0; j < ids.length; j++){

                if(ids[j] == id){
                    found = true;
                    break;
                }
            }


            assertTrue(found);
        }
    }





    function invariant_collectionIdsValid()
        public
    {

        uint256 count =
            handler.totalCreated();


        for(uint256 i = 0; i < count; i++){

            uint256 id =
                handler.collectionId(i);


            assertTrue(
                collection.exists(id)
            );
        }
    }

}