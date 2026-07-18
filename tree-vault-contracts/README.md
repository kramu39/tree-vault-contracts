<div align="center">

# 🌳 Tree Protocol

### The MultiChain Sustainable Savings Protocol

**Grow your wealth. Grow real trees. Build verifiable environmental impact on-chain.**

[![Network](https://img.shields.io/badge/Network-Celo%20Mainnet-FCFF52?style=flat-square)](https://celoscan.io)
[![Chain ID](https://img.shields.io/badge/Chain%20ID-42220-35D07F?style=flat-square)](https://celoscan.io)
[![Reward](https://img.shields.io/badge/Rewards-CELO-FBCC5C?style=flat-square)](https://celo.org)
[![Framework](https://img.shields.io/badge/Built%20with-Foundry-orange?style=flat-square)](https://getfoundry.sh)
[![Standard](https://img.shields.io/badge/NFT-ERC--721-blueviolet?style=flat-square)](https://eips.ethereum.org/EIPS/eip-721)
[![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)](#-license)

*Save stablecoins → grow your tree & streak → earn CELO → plant a real tree → mint its growth history forever.*

</div>

---

## 📑 Table of Contents

- [Overview](#-overview)
- [Mission & Vision](#-mission--vision)
- [Key Features](#-key-features)
- [Deployed Contracts](#-deployed-contracts-celo-mainnet)
- [System Architecture](#-system-architecture)
- [Contract Business Logic](#-contract-business-logic)
  - [TreeVault — Savings Engine](#treevault--savings-engine)
  - [PoPCollectionNFT — Parent NFT](#popcollectionnft--parent-nft)
  - [PoPGrowthNFT — Growth NFT](#popgrowthnft--growth-nft)
- [Supported Networks & Assets](#-supported-networks--assets)
- [Savings Products](#-savings-products)
- [Reward Mathematics](#-reward-mathematics)
- [Tree Levels & Streaks](#-tree-levels--streaks)
- [Proof of Plant (PoP)](#-proof-of-plant-pop)
- [System Flows](#-system-flows)
- [MiniApp User Journey](#-miniapp-user-journey)
- [Repository Structure](#-repository-structure)
- [Getting Started](#-getting-started)
- [Testing](#-testing)
- [Deployment](#-deployment)
- [Security](#-security)
- [Roadmap](#-roadmap)
- [Glossary](#-glossary)
- [License](#-license)

---

## 🌍 Overview

**Tree Protocol** is a decentralized, non-custodial savings protocol that turns the abstract act of saving money
into a tangible, gamified, and environmentally-meaningful journey. Users deposit Celo-ecosystem stablecoins into a
vault, earn **CELO** rewards for consistent saving, and — through the **Proof of Plant (PoP)** system — plant real
trees whose entire growth history is minted as immutable NFTs on-chain.

The protocol is built from **three production smart contracts** that work together while remaining cleanly
decoupled:

| Contract | Role | One-liner |
|----------|------|-----------|
| **`TreeVault`** | Savings engine | Flexible & fixed-term stablecoin savings, CELO rewards, streaks, tree levels. |
| **`PoPCollectionNFT`** | Parent NFT | One NFT = one real-world plant project (e.g. "My Mango Tree"). |
| **`PoPGrowthNFT`** | Growth NFT | Every growth update mints an immutable NFT + a permanent savings snapshot. |

The savings engine and PoP are **loosely coupled**: PoP *reads* savings data through a narrow interface, but the
vault has **no dependency** on PoP. This keeps the money-handling contract minimal, auditable, and independent of
the NFT layer's evolution.

> **Consumer-first by design.** Delivered as a **MiniPay Mini App**, the experience feels like Duolingo or the
> Forest app — a growing tree, a saving streak, a reward countdown — with the blockchain hidden behind a
> world-class UX.

---

## 🎯 Mission & Vision

| Pillar | Commitment |
|--------|------------|
| 🌱 **Environmental Impact** | Plant **1,000,000 trees** across Africa with on-chain verifiability. |
| 💰 **Financial Inclusion** | Encourage sustainable saving using stablecoins accessible via MiniPay. |
| 🎁 **Aligned Incentives** | Reward savers directly in CELO. |
| 🔗 **Permanence** | Build immutable environmental records that outlive any single app or owner. |
| 🌐 **MultiChain Future** | Expand beyond Celo into a cross-chain sustainable savings network. |

---

## ✨ Key Features

| # | Feature | Contract(s) |
|---|---------|-------------|
| 1 | Sustainable (flexible) savings | `TreeVault` |
| 2 | Locked / fixed-term savings (15–90 days) | `TreeVault` |
| 3 | CELO reward distribution | `TreeVault` |
| 4 | Savings streak bonuses (up to 7 days) | `TreeVault` |
| 5 | Six-level tree progression | `TreeVault` |
| 6 | Multi-stablecoin support + 18-decimal normalization | `TreeVault` |
| 7 | Emergency unlock mechanism | `TreeVault` |
| 8 | Pausable operations & token rescue | `TreeVault` |
| 9 | Proof of Plant — Collection NFTs | `PoPCollectionNFT` |
| 10 | Proof of Plant — Growth NFTs | `PoPGrowthNFT` |
| 11 | Immutable historical saving snapshots | `PoPGrowthNFT` |
| 12 | Growth verification (anti-fraud) | `PoPGrowthNFT` |
| 13 | 1-per-day upload cooldown (anti-spam) | `PoPGrowthNFT` |
| 14 | Ownership-transfer continuity | ERC-721 (both NFTs) |

---

## 📍 Deployed Contracts (Celo Mainnet)

**Network:** Celo Mainnet · **Chain ID:** `42220`

| Contract | Address | Explorer |
|----------|---------|----------|
| **TreeVault** | `0xBF9eA5ee08DB15F85f0b69abe32C0569a088094c` | [Celoscan ↗](https://celoscan.io/address/0xBF9eA5ee08DB15F85f0b69abe32C0569a088094c) |
| **PoPCollectionNFT** | `0xcc6421ED1ca0ce4b877f9E956226906cE4bb221B` | [Celoscan ↗](https://celoscan.io/address/0xcc6421ED1ca0ce4b877f9E956226906cE4bb221B) |
| **PoPGrowthNFT** | `0x613d6D864F6Ad4bBa8594761b702e02F599E85d5` | [Celoscan ↗](https://celoscan.io/address/0x613d6D864F6Ad4bBa8594761b702e02F599E85d5) |
| **CELO (reward token)** | `0x471EcE3750Da237f93B8E339c536989b8978a438` | [Celoscan ↗](https://celoscan.io/token/0x471EcE3750Da237f93B8E339c536989b8978a438) |

---

## 🏛️ System Architecture

A high-level view of how users, off-chain services, and the on-chain contracts interact.

```mermaid
flowchart TB
    subgraph User["📱 User Layer"]
        MP[MiniPay / Wallet]
        UI[Tree Protocol MiniApp<br/>React 19 · wagmi · viem]
    end

    subgraph Off["🗄️ Off-Chain Services"]
        CLOUD[Cloudinary<br/>image hosting]
        IPFS[IPFS / Pinata<br/>metadata + images]
    end

    subgraph Chain["⛓️ Celo Mainnet (42220)"]
        TV[TreeVault<br/>Savings Engine]
        PC[PoPCollectionNFT<br/>Parent NFTs]
        PG[PoPGrowthNFT<br/>Growth NFTs]
        CELO[(CELO Token)]
        SC[(Stablecoins<br/>USDm · EURm · KESm · XOFm · USDC · USDT)]
    end

    MP --> UI
    UI -->|reads / writes| TV
    UI -->|create / update| PC
    UI -->|addGrowthEntry| PG
    UI -->|upload photo| CLOUD
    UI -->|pin metadata| IPFS

    TV <-->|transfer| SC
    TV -->|reward payout| CELO
    PG -->|reads getUserData| TV
    PG -->|incrementGrowthCount / updateCover| PC

    style TV fill:#1b5e20,color:#fff
    style PC fill:#2e7d32,color:#fff
    style PG fill:#388e3c,color:#fff
    style CELO fill:#f9a825,color:#000
```

### Contract Topology & Inheritance

```mermaid
classDiagram
    class TreeVault {
        <<Ownable, ReentrancyGuard, Pausable>>
        +deposit(stablecoin, amount)
        +withdraw(stablecoin, amount)
        +lockSavings(stablecoin, amount, duration)
        +claimLockedSavings(lockId)
        +claimRewards()
        +getUserData(account)
        +getProtocolStats()
    }
    class PoPCollectionNFT {
        <<ERC721URIStorage, Ownable>>
        +createCollection(...)
        +updateCollection(...)
        +archiveCollection(id)
        +incrementGrowthCount(id)
        +updateCoverImage(id, uri)
        +getCollection(id)
    }
    class PoPGrowthNFT {
        <<ERC721URIStorage, ERC721Burnable, Ownable, ReentrancyGuard, IERC4906>>
        +addGrowthEntry(collectionId, title, desc, imageURI)
        +verifyGrowth(tokenId)
        +rejectGrowth(tokenId)
        +getGrowthEntry(tokenId)
        +burn(tokenId)
    }
    class ITreeVault {
        <<interface>>
        +getUserData(account)
    }
    class IPoPCollection {
        <<interface>>
        +exists / incrementGrowthCount / updateCoverImage / getCollection / isCollectionOwner
    }

    TreeVault ..|> ITreeVault
    PoPCollectionNFT ..|> IPoPCollection
    PoPGrowthNFT ..> ITreeVault : reads savings snapshot
    PoPGrowthNFT ..> IPoPCollection : increments count / cover
    PoPGrowthNFT --> PoPCollectionNFT : immutable link @ deploy
    PoPGrowthNFT --> TreeVault : immutable link @ deploy
```

**Structural facts:**
- `TreeVault` is standalone — it imports nothing from PoP.
- `PoPGrowthNFT` stores two **immutables** set at construction: the collection address and the vault address.
- `PoPCollectionNFT` has one mutable link, `growthContract`, set once by the owner to gate privileged calls.

---

## ⚙️ Contract Business Logic

### TreeVault — Savings Engine

`src/TreeVault3.sol` · Ownable · ReentrancyGuard · Pausable · uses `SafeERC20`.

**Purpose:** a non-custodial, multi-stablecoin savings vault. Users deposit into **flexible** or **locked**
positions and earn **CELO** rewards. All balances are normalized to 18 decimals internally.

**Core state:**

```solidity
struct User {
    uint256 totalSaved;              // normalized savings (flexible + locked)
    uint256 pendingFlexibleRewards;  // forfeited on flexible withdraw
    uint256 pendingLockedRewards;
    uint256 rewardUnlockTime;        // earliest claim time
    uint256 lastDepositTime;         // streak tracking
    uint8   treeLevel;               // 0..6
    uint8   streak;                  // 1..7
}

struct LockedPosition {
    uint256 id; address stablecoin; uint256 amount; uint256 normalizedAmount;
    uint256 unlockTime; uint16 rewardMultiplier; bool claimed;
}
```

**Business rules:**

```mermaid
flowchart TB
    subgraph Deposit["deposit()"]
        d1[Require supported stablecoin]
        d2[Normalize → require ≥ MIN_DEPOSIT 1e14]
        d3[Pull tokens · update streak]
        d4[totalSaved += · recompute tree level]
        d5{amount ≥ 1e18?}
        d5 -->|yes| d6[accrue flexible reward · unlock = now+7d]
        d1 --> d2 --> d3 --> d4 --> d5
    end
    subgraph Withdraw["withdraw()"]
        w1[Require balance ≥ amount]
        w2[Reduce balances & totalSaved]
        w3[⚠️ Forfeit ALL pending flexible rewards]
        w4[Transfer tokens out]
        w1 --> w2 --> w3 --> w4
    end
    subgraph Lock["lockSavings()"]
        l1[duration → multiplier 105..150 or revert]
        l2[Store LockedPosition · unlockTime = now+duration]
        l3{normalized ≥ 1e18?}
        l3 -->|yes| l4[reward × multiplier / 100]
        l1 --> l2 --> l3
    end
```

| Rule | Detail |
|------|--------|
| Min deposit | Normalized `≥ 1e14`. |
| Reward eligibility | Flexible: raw `amount ≥ 1e18`; Locked: normalized `≥ 1e18`. |
| Reward maturity | Flexible rewards claimable after `rewardLockDuration` (7 days). |
| Early withdraw penalty | Any flexible withdraw **zeroes all pending flexible rewards**. |
| Lock claim | Only after `unlockTime`, or immediately if `emergencyUnlockEnabled[token]`. |
| Claim rewards | Reverts if none pending, still locked, or reward pool empty. |
| Owner controls | Add/remove stablecoins, fund/tune rewards, emergency unlock, pause, rescue. |

**Owner (admin) surface:** `addSupportedStablecoin`, `removeSupportedStablecoin`, `refillRewards`,
`setRewardParameters`, `enableEmergencyUnlock`, `disableEmergencyUnlock`, `rescueUnsupportedToken`, `pause`,
`unpause`. Intended to be transferred to a **Safe multisig** post-deployment.

---

### PoPCollectionNFT — Parent NFT

`src/pop/PoPCollectionNFT.sol` · ERC721URIStorage · Ownable · Name/Symbol: `TreeVault Proof of Plant Collection` / `TVPOP`.

**Purpose:** each real-world tree is registered as one Collection NFT. Collection *editing rights* derive from
ERC-721 token ownership (`onlyCollectionOwner`), while *contract admin* (setting the growth contract) is `onlyOwner`.

```mermaid
stateDiagram-v2
    [*] --> Active: createCollection()
    Active --> Active: updateCollection / updateCoverImage / incrementGrowthCount
    Active --> Archived: archiveCollection()
    Archived --> Active: reactivateCollection()
    note right of Archived
        Reversible. NFT ownership
        and metadata are preserved.
    end note
```

| Function | Access | Effect |
|----------|--------|--------|
| `createCollection(name, species, desc, coverURI, metadataURI)` | public | Mints NFT, stores struct (all strings required non-empty). |
| `updateCollection(...)` | collection owner | Partial update (only non-empty fields). |
| `archiveCollection` / `reactivateCollection` | collection owner | Toggle status. |
| `updateCoverImage(id, uri)` | collection owner | Set cover. |
| `incrementGrowthCount(id)` | **growth contract only** | Bump growth counter. |
| `setGrowthContract(addr)` | contract owner | One-time link to `PoPGrowthNFT`. |

---

### PoPGrowthNFT — Growth NFT

`src/pop/PoPGrowthNFT.sol` · ERC721URIStorage · ERC721Burnable · Ownable · ReentrancyGuard · IERC4906 ·
Name/Symbol: `TreeVault Proof of Plant Growth` / `TV-POP-GROWTH`.

**Purpose:** each growth upload mints one immutable Growth NFT and embeds a live **savings snapshot** read from
`TreeVault`. Enforces a **1-per-day** upload cooldown per collection.

```mermaid
flowchart TB
    A[addGrowthEntry] --> B{collection exists?}
    B -->|no| BR[revert CollectionNotFound]
    B -->|yes| C{caller owns collection?}
    C -->|no| CR[revert NotCollectionOwner]
    C -->|yes| D{title & imageURI non-empty?}
    D -->|no| DR[revert EmptyTitle / EmptyMetadataURI]
    D -->|yes| E{cooldown elapsed? 1 day}
    E -->|no| ER[revert UploadTooSoon]
    E -->|yes| F[snapshot = TreeVault.getUserData]
    F --> G[mint NFT · set tokenURI · store GrowthEntry Pending]
    G --> H[collection.incrementGrowthCount]
    H --> I[emit GrowthEntryCreated + MetadataUpdate]
```

**Immutable snapshot embedded per Growth NFT:**

```solidity
struct SavingSnapshot {
    uint256 totalSaved; uint8 treeLevel; uint8 streak;
    uint256 pendingRewards; uint256 snapshotTime;
}
```

| Derived value | Source |
|---------------|--------|
| `plantAgeDays` | `(now − collection.createdAt) / 1 days` |
| `uploadNumber` | `collection.totalGrowthEntries + 1` |
| `stage` | Seed(<7) → Germinated(<21) → Seedling(<60) → Young(<120) → Growing(<365) → Mature(<730) → Fruiting |
| `verification` | `Pending` → `Verified` / `Rejected` (owner-moderated) |

Verified entries may be promoted to the collection cover via `updateCollectionCover`.

---

## 🌐 Supported Networks & Assets

### Networks

| Network | Chain ID | Status |
|---------|----------|--------|
| **Celo Mainnet** | `42220` | ✅ Live (current) |
| Celo Alfajores | `44787` | 🧪 Staging |
| Future EVM chains | — | 🔜 Roadmap (MultiChain) |

### Reward Asset

| Asset | Symbol | Address | Decimals |
|-------|--------|---------|----------|
| Celo | **CELO** | `0x471EcE3750Da237f93B8E339c536989b8978a438` | 18 |

### Savings Assets

| # | Asset | Symbol | Issuer | Decimals | Address |
|---|-------|--------|--------|----------|---------|
| 1 | Mento USD | **USDm** | Mento | 18 | `0x765DE816845861e75A25fCA122bb6898B8B1282a` |
| 2 | Mento EUR | **EURm** | Mento | 18 | `0xD8763CBa276a3738E6DE85b4b3bF5FDed6D6cA73` |
| 3 | Mento KES | **KESm** | Mento | 18 | `0x456a3D042C0DbD3db53D5489e98dFb038553B0d0` |
| 4 | Mento XOF | **XOFm** | Mento | 18 | `0x73F93dcc49cB8A239e2032663e9475dd5ef29A08` |
| 5 | USD Coin | **USDC** | Circle | 6 | `0xcebA9300f2b948710d2653dD7B07f33A8B32118C` |
| 6 | Tether USD | **USDT** | Tether | 6 | `0x48065fbBE25f71C9282ddf5e1cD6D6A887483D5e` |

**Decimal normalization** — every balance is scaled to 18 decimals so 6-dec and 18-dec assets are comparable:

```mermaid
flowchart LR
    A[Raw amount] --> B{decimals?}
    B -->|== 18| C[unchanged]
    B -->|> 18| D[amount / 10^decimals-18]
    B -->|< 18| E[amount × 10^18-decimals]
    C --> F[Normalized 18-dec value]
    D --> F
    E --> F
```

---

## 💧 Savings Products

| Property | 💧 Flexible | 🔒 Locked |
|----------|-------------|-----------|
| Withdraw anytime | ✅ Yes | ❌ Only at maturity (or emergency unlock) |
| Reward multiplier | 1.0× (base + streak) | 1.05×–1.50× |
| Early-exit penalty | Forfeits pending flexible rewards | Principal locked until maturity |
| Counts toward Tree Level | ✅ | ✅ |
| Tracking | Per-token balance | Per-lock `LockedPosition` (`lockId`) |

### Lock Duration → Multiplier

| Duration | Multiplier | Bonus |
|----------|------------|-------|
| 15 days | `105` | **+5%** |
| 30 days | `110` | **+10%** |
| 45 days | `120` | **+20%** |
| 60 days | `130` | **+30%** |
| 90 days | `150` | **+50%** |

Any other duration reverts with `TreeVault__InvalidLockDuration`.

---

## 🧮 Reward Mathematics

Rewards are computed at deposit time, denominated in CELO, and paid from an owner-funded pool.

**Constants:** `MIN_DEPOSIT = 1e14` · `MIN_REWARD_DEPOSIT = 1e18` · `REWARD_UNIT = 10e18` · `MAX_STREAK = 7` ·
`baseRewardRate = 0.005e18` · `streakBonusRate = 0.008e18` · `rewardLockDuration = 7 days`.

For normalized amount `A` and effective streak `s = min(streak, 7)`:

```
baseReward   = (A × baseRewardRate)          / REWARD_UNIT
streakReward = (A × streakBonusRate × s)     / REWARD_UNIT
reward       = baseReward + streakReward
lockedReward = reward × multiplier / 100
```

**Worked example** — deposit **100 USDm** (`A = 100e18`), streak **3**:

| Term | Computation | Result |
|------|-------------|--------|
| baseReward | `100e18 × 0.005e18 / 10e18` | 0.05 CELO |
| streakReward | `100e18 × 0.008e18 × 3 / 10e18` | 0.24 CELO |
| **Flexible total** | base + streak | **0.29 CELO** |
| **Locked 90d (×150)** | `0.29 × 150 / 100` | **0.435 CELO** |

> **Note:** flexible reward eligibility uses the **raw** amount (`≥ 1e18`), while locked uses the **normalized**
> amount. For 6-decimal assets these differ — reward-bearing deposits are expected primarily in 18-decimal
> Mento assets.

### Claim Rewards Flow

```mermaid
flowchart TB
    A[pending = flexible + locked] --> B{now ≥ rewardUnlockTime?}
    B -->|no| C[revert RewardsStillLocked]
    B -->|yes| D{pending > 0?}
    D -->|no| E[revert NoPendingRewards]
    D -->|yes| F{pool ≥ pending?}
    F -->|no| G[revert RewardPoolEmpty]
    F -->|yes| H[zero pending · transfer CELO · emit RewardsClaimed]
```

---

## 🌲 Tree Levels & Streaks

### Tree Levels (pure function of normalized `totalSaved`)

| Level | Threshold | Name |
|-------|-----------|------|
| 0 | `< 5e18` | Seed |
| 1 | `≥ 5e18` | Seedling |
| 2 | `≥ 20e18` | Young Tree |
| 3 | `≥ 50e18` | Growing Tree |
| 4 | `≥ 100e18` | Healthy Tree |
| 5 | `≥ 250e18` | Mature Tree |
| 6 | `≥ 500e18` | Ancient Tree |

### Streak rules (`_updateStreak`)

| Time since last deposit | Effect |
|-------------------------|--------|
| First-ever deposit | `streak = 1` |
| ≤ 1 day | increment (cap 7) |
| > 1 and ≤ 3 days | unchanged (grace) |
| > 3 days | reset to 1 |

---

## 🌱 Proof of Plant (PoP)

Proof of Plant creates **verifiable, permanent environmental records**. A parent/child NFT model represents one
tree and its many growth updates over years.

```mermaid
flowchart TB
    C["🌳 Collection NFT #15<br/>My Mango Tree · Mango · Alice"]
    C --> G1["📸 Growth #1 · Day 1 · Seed"]
    C --> G2["📸 Growth #2 · Day 18 · Seedling"]
    C --> G3["📸 Growth #3 · Day 37 · Seedling"]
    C --> G4["📸 Growth #4 · Day 125 · Young"]
    G1 -.snapshot.-> TV[(TreeVault savings)]
    G2 -.snapshot.-> TV
    G3 -.snapshot.-> TV
    G4 -.snapshot.-> TV
    style C fill:#1b5e20,color:#fff
    style TV fill:#f9a825,color:#000
```

**NFT metadata** (ERC-721, stored on IPFS):

```json
{
  "name": "Day 45 - My Mango Tree",
  "description": "My mango tree is growing well.",
  "image": "ipfs://Qm...",
  "attributes": [
    { "trait_type": "Species",         "value": "Mango" },
    { "trait_type": "Day",             "value": "45" },
    { "trait_type": "Growth Stage",    "value": "Seedling" },
    { "trait_type": "TreeVault Level", "value": "4" },
    { "trait_type": "Savings",         "value": "450" },
    { "trait_type": "Streak",          "value": "7" }
  ]
}
```

**Integrity protections:** 1-per-day cooldown (anti-spam), verification status (anti-fraud), verified-only covers,
and ownership gating — all enforced on-chain and covered by tests.

---

## 🔄 System Flows

### Proof of Plant Lifecycle (with ownership handoff)

```mermaid
flowchart TB
    A([👤 User]) --> B[Plant Tree]
    B --> C[Create Collection NFT]
    C --> D[✅ Collection Created]
    D --> E[Growth Upload #1] --> F[Growth NFT + Snapshot]
    F --> G[Growth Upload #2] --> H[Growth NFT + Snapshot]
    H --> I[Growth Upload #3] --> J[Growth NFT + Snapshot]
    J --> K[(🔒 Historical Records Preserved Forever)]
    K --> L[Transfer Collection Ownership]
    L --> M([👤 New Owner]) --> N[Continues Journey] --> G
    style D fill:#2e7d32,color:#fff
    style K fill:#1b5e20,color:#fff
    style M fill:#0277bd,color:#fff
```

### Cross-Contract Interaction (plant + record growth)

```mermaid
sequenceDiagram
    actor U as User
    participant App as MiniApp
    participant PC as PoPCollectionNFT
    participant PG as PoPGrowthNFT
    participant TV as TreeVault
    participant IPFS as IPFS/Pinata

    U->>App: Deposit stablecoins
    App->>TV: deposit(stablecoin, amount)
    U->>App: Photo of planted tree
    App->>IPFS: pin image + metadata
    App->>PC: createCollection(...)
    PC-->>App: Collection NFT (collectionId)
    U->>App: Upload growth photo
    App->>IPFS: pin growth image + metadata
    App->>PG: addGrowthEntry(collectionId, title, desc, imageURI)
    PG->>PC: isCollectionOwner(collectionId, user) ✅
    PG->>TV: getUserData(user) → snapshot
    PG->>PC: incrementGrowthCount(collectionId)
    PG-->>App: Growth NFT minted + snapshot stored forever
```

### Ownership Transfer Continuity

```mermaid
sequenceDiagram
    actor Alice
    actor Bob
    participant PC as PoPCollectionNFT
    participant PG as PoPGrowthNFT
    Alice->>PC: safeTransferFrom(Alice, Bob, collectionId)
    Alice--xPG: addGrowthEntry(...) ❌ NotCollectionOwner
    Bob->>PG: addGrowthEntry(...) ✅ history preserved
```

---

## 📱 MiniApp User Journey

The intended MiniPay experience (Save → Grow → Plant → Record → Repeat):

```mermaid
flowchart TB
    A([👤 User]) --> B[Connect MiniPay]
    B --> C[Select Stablecoin]
    C --> D[Deposit Savings]
    D --> E[Earn CELO Rewards]
    E --> F[Plant Tree]
    F --> G[Create Collection NFT]
    G --> H[Take Tree Photo]
    H --> I[Upload to Cloudinary]
    I --> J[Generate Metadata]
    J --> K[Upload Metadata to IPFS]
    K --> L[Mint Collection NFT]
    L --> M[View Collection]
    M --> N[Add Growth Updates]
    N --> O[Mint Growth NFT]
    O --> P[Track Tree Growth]
    P --> Q[Withdraw Savings]
    Q --> R[Continue Tree Journey]
    R --> D
    style E fill:#f9a825,color:#000
    style L fill:#2e7d32,color:#fff
    style O fill:#388e3c,color:#fff
```

**Frontend stack:** React 19 · TypeScript · Vite · Tailwind · wagmi v2 · viem · TanStack Query · Framer Motion.
Wallet priority: **MiniPay → Valora → MetaMask → Rabby → WalletConnect.** The chain is always the source of
truth; owner-only functions are never exposed to regular users.

---

## 📂 Repository Structure

```
tree-vault-v1/
├── src/
│   ├── TreeVault3.sol                 # Savings engine (contract: TreeVault)
│   └── pop/
│       ├── PoPCollectionNFT.sol       # Parent NFT
│       ├── PoPGrowthNFT.sol           # Growth NFT
│       ├── interfaces/
│       │   ├── ITreeVault.sol         # Vault read surface used by PoP
│       │   ├── IPoPCollection.sol     # Collection surface used by Growth
│       │   └── IPoPGrowth.sol         # Growth external surface
│       └── libraries/
│           ├── PoPStructs.sol         # Shared structs & enums
│           ├── PoPErrors.sol          # Error taxonomy (reference)
│           └── PoPEvents.sol          # Event taxonomy (reference)
├── script/
│   ├── DeployTreeVault.s.sol          # Deploy vault (Celo config)
│   ├── ConfigureTreeVault.s.sol       # Add supported stablecoins
│   ├── DeployPoPCollection.s.sol      # Deploy Collection NFT
│   ├── DeployPoPGrowth.s.sol          # Deploy Growth NFT
│   ├── SetGrowthContract.s.sol        # Link Collection → Growth
│   ├── HelperConfig.s.sol             # Celo Mainnet addresses (vault)
│   └── HelperConfigPoP.s.sol          # Celo Mainnet addresses (PoP)
├── test/
│   ├── TreeVault3.t.sol               # Base test harness + mocks
│   ├── FlexibleSavings.t.sol          # Flexible deposit/withdraw units
│   ├── LockedSavings.t.sol            # Locked savings units
│   ├── Rewards.t.sol                  # Reward/streak/level units
│   ├── OwnerAndViews.t.sol            # Admin & view functions
│   ├── Fuzz.t.sol / Invariant.t.sol   # Vault fuzz & invariants
│   ├── pop/unit/                      # PoP unit tests
│   ├── integration/                   # User journey, security, lifecycle
│   ├── fuzz/                          # PoP fuzz tests
│   ├── invariant/                     # PoP invariants + handlers
│   └── mocks/MockTreeVault.sol        # ITreeVault mock
├── foundry.toml
└── README.md                          # (this file)
```

---

## 🚀 Getting Started

### Prerequisites

- [Foundry](https://getfoundry.sh) (Forge, Cast, Anvil)
- Git

### Install & Build

```shell
# Clone
git clone <repo-url> && cd tree-vault-v1

# Install dependencies (OpenZeppelin, forge-std)
forge install

# Compile
forge build
```

### Format

```shell
forge fmt
```

---

## 🧪 Testing

The suite spans **unit, integration, fuzz, and invariant** layers.

```shell
# Run everything
forge test -vvv

# A single file
forge test --match-path test/Rewards.t.sol -vvv

# Gas snapshot
forge snapshot

# Coverage
forge coverage
```

| Layer | Files | Focus |
|-------|-------|-------|
| **Unit — Vault** | `FlexibleSavings`, `LockedSavings`, `Rewards`, `OwnerAndViews` | Deposits, withdrawals, locks, rewards, streaks, levels, admin, views. |
| **Unit — PoP** | `pop/unit/*` | Collection create/update/archive, growth minting, verification, view functions. |
| **Integration** | `integration/01_UserJourney`, `02_SecurityFlows`, `05_ProtocolInvariants`, `06_FullLifecycle` | End-to-end journeys, transfer security, protocol invariants, full lifecycle. |
| **Fuzz** | `Fuzz`, `fuzz/PoPCollectionNFTFuzz`, `fuzz/PoPGrowthNFTFuzz` | Random amounts/ids/transfers; ids always increase; snapshots never change. |
| **Invariant** | `Invariant`, `invariant/01_PoPCollectionNFTInvariant` + handlers | `totalSaved` matches balances, tree level ≤ 6, ownership consistency. |

**Security properties tested:** users can't steal NFTs, random ids can't corrupt storage, upload cooldown holds,
`nextGrowthId` always increases, and historical records are preserved across transfers.

---

## 📦 Deployment

Deployment uses Foundry scripts with hard-coded Celo Mainnet configs in `HelperConfig` / `HelperConfigPoP`.

```mermaid
flowchart LR
    A[1. Deploy TreeVault] --> B[2. Configure stablecoins]
    B --> C[3. Deploy PoPCollectionNFT]
    C --> D[4. Deploy PoPGrowthNFT<br/>links vault + collection]
    D --> E[5. setGrowthContract<br/>link collection → growth]
    E --> F[6. Fund reward pool · verify on Celoscan]
```

### Environment variables

| Var | Used by |
|-----|---------|
| `TREE_VAULT` | `ConfigureTreeVault` |
| `POP_COLLECTION` | `DeployPoPGrowth`, `SetGrowthContract` |
| `POP_GROWTH` | `SetGrowthContract` |

### Commands

```shell
# 1. Deploy TreeVault
forge script script/DeployTreeVault.s.sol:DeployTreeVault \
  --rpc-url $CELO_RPC --private-key $PK --broadcast --verify

# 2. Add supported stablecoins
TREE_VAULT=0x... forge script script/ConfigureTreeVault.s.sol:ConfigureTreeVault \
  --rpc-url $CELO_RPC --private-key $PK --broadcast

# 3. Deploy Collection NFT
forge script script/DeployPoPCollection.s.sol:DeployPoPCollection \
  --rpc-url $CELO_RPC --private-key $PK --broadcast --verify

# 4. Deploy Growth NFT (reads POP_COLLECTION env)
POP_COLLECTION=0x... forge script script/DeployPoPGrowth.s.sol:DeployPoPGrowth \
  --rpc-url $CELO_RPC --private-key $PK --broadcast --verify

# 5. Link Collection → Growth
POP_COLLECTION=0x... POP_GROWTH=0x... \
  forge script script/SetGrowthContract.s.sol:SetGrowthContract \
  --rpc-url $CELO_RPC --private-key $PK --broadcast
```

> `foundry.toml` targets `evm_version = "cancun"`. Broadcast artifacts for Celo (chain `42220`) live under
> `broadcast/`.

---

## 🔐 Security

| Area | Protection |
|------|------------|
| **Reentrancy** | `nonReentrant` on all vault state-changing user functions and `addGrowthEntry`; Checks-Effects-Interactions ordering. |
| **Access control** | `onlyOwner` (admin), `onlyCollectionOwner` (ERC-721 ownership), `onlyGrowthContract` (privileged counter). |
| **Pausability** | `whenNotPaused` gates deposits/withdrawals/locks/claims. |
| **Ownership continuity** | Authorization re-derived live from `ownerOf` — transfers immediately move control; history preserved. |
| **Cooldowns** | 1-per-day growth upload prevents spam. |
| **Reward abuse** | Flexible withdraw forfeits pending flexible rewards; maturity delay before claim. |
| **Snapshot immutability** | Growth snapshots never mutated post-mint (fuzz + invariant verified). |
| **Token rescue** | `rescueUnsupportedToken` cannot touch CELO or supported stablecoins. |
| **Decimals** | Only ≤18-decimal tokens accepted; CELO and duplicates rejected. |

### Threat model

```mermaid
flowchart TB
    subgraph Threats["⚠️ Threats"]
        T1[NFT theft]
        T2[Storage corruption via bad ids]
        T3[Upload spam]
        T4[Reward farming]
        T5[Snapshot tampering]
        T6[Unauthorized admin]
    end
    subgraph Mitigations["🛡️ Mitigations"]
        M1[ERC-721 ownership checks]
        M2[exists / ownerOf validation]
        M3[UPLOAD_INTERVAL cooldown]
        M4[Withdraw forfeiture + maturity]
        M5[Immutable growth entries]
        M6[onlyOwner + Safe multisig]
    end
    T1-->M1
    T2-->M2
    T3-->M3
    T4-->M4
    T5-->M5
    T6-->M6
```

### Operational security notes

- **Transfer ownership to a Safe multisig** immediately after deployment.
- **Never** ship IPFS/Pinata or any API secrets in the client bundle; use a server-side signing proxy.
- Keep the CELO reward pool funded; the UI should surface pool status.
- ⚠️ **Repo hygiene:** ensure no live API keys or `.env` files are committed. Rotate any credentials that have
  ever been pushed and add them to `.gitignore`.

---

## 🗺️ Roadmap

```mermaid
flowchart LR
    P1[Phase 1<br/>Celo Mainnet + MiniPay] --> P2[Phase 2<br/>MultiChain Expansion]
    P2 --> P3[Phase 3<br/>Environmental Impact Metrics]
    P3 --> P4[Phase 4<br/>One Million Trees Initiative]
    P4 --> P5[Phase 5<br/>DAO Governance]
    style P1 fill:#1b5e20,color:#fff
    style P4 fill:#2e7d32,color:#fff
    style P5 fill:#6a1b9a,color:#fff
```

| Phase | Focus | Highlights |
|-------|-------|-----------|
| **1** | Celo Mainnet + MiniPay | ✅ Live contracts, MiniApp, PoP NFTs. |
| **2** | MultiChain expansion | Chain config registry, deploy to more EVM chains. |
| **3** | Environmental impact metrics | Cross-chain impact aggregator & dashboards. |
| **4** | One Million Trees Initiative | Partnerships, verified planting at scale across Africa. |
| **5** | DAO governance | Community verifiers, decentralized moderation, protocol parameters on-chain. |

---

## 📖 Glossary

| Term | Meaning |
|------|---------|
| **Flexible Savings** | Withdraw-anytime deposits; withdrawal forfeits unclaimed flexible rewards. |
| **Locked Savings** | Fixed-term (15–90 day) deposits earning a reward multiplier. |
| **Normalization** | Scaling all balances to 18 decimals for cross-asset comparability. |
| **Streak** | Consecutive-day saving counter (1–7) that boosts rewards. |
| **Tree Level** | 0–6 progression tier derived from total normalized savings. |
| **Proof of Plant (PoP)** | The NFT subsystem for verifiable tree records. |
| **Collection NFT** | Parent NFT = one plant project. |
| **Growth NFT** | Child NFT = one growth update + savings snapshot. |
| **Saving Snapshot** | Immutable record of savings state captured when a Growth NFT is minted. |
| **Emergency Unlock** | Owner mechanism to free locked positions early (also disables new deposits of that token). |

---

## 📄 License

Released under the **MIT License**. All contracts carry `SPDX-License-Identifier: MIT`.

---

<div align="center">

**Tree Protocol** — *Save. Grow. Plant. Forever.*

Built on 🟡 Celo · Powered by 🌱 CELO rewards · Delivered through 📱 MiniPay

</div>
