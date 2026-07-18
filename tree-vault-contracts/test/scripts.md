forge script script/DeployPoPCollection.s.sol \
--rpc-url https://forno.celo.org \
--account cRamu \
--sender 0x8cBb135D04C2D976f014e4F32D9f0F9d18AEbc5c \
--broadcast \
--verify \
--verifier blockscout \
--verifier-url 'https://celo.blockscout.com/api/' \
--gas-price 200000000000

forge script script/DeployPoPGrowth.s.sol \
--rpc-url https://forno.celo.org \
--account cRamu \
--sender 0x8cBb135D04C2D976f014e4F32D9f0F9d18AEbc5c \
--broadcast \
--verify \
--verifier blockscout \
--verifier-url 'https://celo.blockscout.com/api/' \
--gas-price 200000000000

forge script script/ConfigurePoPContracts.s.sol \
--rpc-url https://forno.celo.org \
--account cRamu \
--sender YOUR_ADDRESS \
--broadcast \
--gas-price 200000000000


export POP_COLLECTION=0xcc6421ED1ca0ce4b877f9E956226906cE4bb221B


forge script \
script/DeployPoPGrowth.s.sol \
--rpc-url https://forno.celo.org \
--account cRamu \
--sender 0x8cBb135D04C2D976f014e4F32D9f0F9d18AEbc5c \
--broadcast \
--gas-price 200000000000 \
--verify