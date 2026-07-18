// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {IERC20Metadata} from "@openzeppelin/contracts/token/ERC20/extensions/IERC20Metadata.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {Pausable} from "@openzeppelin/contracts/utils/Pausable.sol";

/**
 * @title TreeVault
 * @author Ramu
 * @notice A decentralized savings vault for CELO ecosystem stablecoins.
 * @notice Users can deposit into flexible or fixed-term savings vaults and earn CELO rewards.
 * @notice Supports multiple approved stablecoins while internally normalizing balances to 18 decimals.
 *
 * @dev
 * Features:
 * - Flexible savings
 * - Fixed-term savings
 * - CELO reward distribution
 * - Savings streak bonuses
 * - Tree level progression
 * - Emergency unlock mechanism
 * - Pausable operations
 * - Rescue of unsupported tokens only
 * - Designed to be owned by a Safe multisig after deployment.
 */

contract TreeVault is Ownable, ReentrancyGuard, Pausable {
    using SafeERC20 for IERC20;
    error TreeVault__ZeroAddress();
    error TreeVault__UnsupportedStablecoin();
    error TreeVault__DepositTooSmall();
    error TreeVault__AmountMustBeGreaterThanZero();
    error TreeVault__InsufficientBalance();
    error TreeVault__NoPendingRewards();
    error TreeVault__RewardsStillLocked();
    error TreeVault__InvalidRewardParameters();
    error TreeVault__InvalidLockDuration();
    error TreeVault__LockNotFound();
    error TreeVault__LockAlreadyClaimed();
    error TreeVault__LockNotMatured();
    error TreeVault__RewardPoolEmpty();

    error TreeVault__InvalidToken();

    error TreeVault__AlreadySupported();

    error TreeVault__UnsupportedDecimals();

    /*//////////////////////////////////////////////////////////////
                            RESCUE
    //////////////////////////////////////////////////////////////*/

    error TreeVault__CannotRescueProtocolToken();
    error TreeVault__InvalidRecipient();

    /*//////////////////////////////////////////////////////////////
                               CONSTANTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Minimum normalized deposit required.
    uint256 internal constant MIN_DEPOSIT = 1e14;
    /// @notice Minimum normalized deposit eligible for rewards.
    uint256 internal constant MIN_REWARD_DEPOSIT = 1e18;
    /// @notice Reward calculation precision unit.
    uint256 internal constant REWARD_UNIT = 10e18;
    /// @notice Maximum streak bonus applied.
    uint8 internal constant MAX_STREAK = 7;
    uint256 internal constant LOCK_15 = 15 days;
    uint256 internal constant LOCK_30 = 30 days;
    uint256 internal constant LOCK_45 = 45 days;
    uint256 internal constant LOCK_60 = 60 days;
    uint256 internal constant LOCK_90 = 90 days;

    IERC20 public immutable celoToken;

    /**
     * @notice Stores all information related to a user's savings profile.
     */
    struct User {
        uint256 totalSaved;
        uint256 pendingFlexibleRewards;
        uint256 pendingLockedRewards;
        uint256 rewardUnlockTime;
        uint256 lastDepositTime;
        uint8 treeLevel;
        uint8 streak;
    }

    /**
     * @notice Represents a single fixed-term savings position.
     */

    struct LockedPosition {
        uint256 id;
        address stablecoin;
        uint256 amount;
        uint256 normalizedAmount;
        uint256 unlockTime;
        uint16 rewardMultiplier;
        bool claimed;
    }

    struct ProtocolStats {
        uint256 totalUsers;
        uint256 totalValueLocked;
        uint256 flexibleTVL;
        uint256 lockedTVL;
        uint256 rewardPool;
        uint256 rewardsDistributed;
    }

    mapping(address => User) public users;
    mapping(address => bool) public supportedStablecoins;
    mapping(address => mapping(address => uint256)) public flexibleBalances;
    mapping(address => mapping(uint256 => LockedPosition)) public lockedPositions;
    mapping(address => uint256[]) public userLockIds;

    mapping(address => bool) public emergencyUnlockEnabled;

    uint256 public nextLockId = 1;
    uint256 public totalUsers;
    uint256 public totalFlexibleDeposits;
    uint256 public totalLockedDeposits;
    uint256 public totalRewardsPaid;
    uint256 public baseRewardRate = 0.005 ether;
    uint256 public streakBonusRate = 0.008 ether;
    uint256 public rewardLockDuration = 7 days;

    /*//////////////////////////////////////////////////////////////
                        EVENTS
    //////////////////////////////////////////////////////////////*/

    event FlexibleDeposited(address indexed user, address indexed stablecoin, uint256 amount, uint256 timestamp);
    event FlexibleWithdrawn(address indexed user, address indexed stablecoin, uint256 amount, uint256 timestamp);
    event LockedDeposited(
        address indexed user, uint256 indexed lockId, address indexed stablecoin, uint256 amount, uint256 unlockTime
    );
    event LockedClaimed(address indexed user, uint256 indexed lockId, uint256 amount, uint256 timestamp);
    event RewardsClaimed(address indexed user, uint256 amount, uint256 timestamp);
    event StablecoinAdded(address indexed token);
    event StablecoinRemoved(address indexed token);
    event RewardParametersUpdated(uint256, uint256, uint256);
    event StreakUpdated(address indexed user, uint8 streak);
    event TreeLevelUpdated(address indexed user, uint8 level);
    event UnsupportedTokenRescued(address indexed token, address indexed to, uint256 amount);

    event RewardsFunded(address indexed from, uint256 amount);

    event EmergencyUnlockEnabled(address indexed token);
    event EmergencyUnlockDisabled(address indexed token);

    /**
     * @notice Initializes the protocol.
     * @param _celoToken CELO token used to distribute rewards.
     */

    constructor(address _celoToken) Ownable(msg.sender) {
        if (_celoToken == address(0)) revert TreeVault__ZeroAddress();
        celoToken = IERC20(_celoToken);
    }

    /*//////////////////////////////////////////////////////////////
                        FLEXIBLE SAVINGS
    //////////////////////////////////////////////////////////////*/

    function deposit(address stablecoinAddress, uint256 amount) external nonReentrant whenNotPaused {
        if (!supportedStablecoins[stablecoinAddress]) revert TreeVault__UnsupportedStablecoin();

        uint256 normalizedAmount = _normalizeAmount(stablecoinAddress, amount);

        if (normalizedAmount < MIN_DEPOSIT) {
            revert TreeVault__DepositTooSmall();
        }

        IERC20(stablecoinAddress).safeTransferFrom(msg.sender, address(this), amount);

        User storage user = users[msg.sender];

        if (user.lastDepositTime == 0) {
            totalUsers++;
        }

        _updateStreak(user);

        flexibleBalances[msg.sender][stablecoinAddress] += amount;
        user.totalSaved += normalizedAmount;
        totalFlexibleDeposits += normalizedAmount;

        user.lastDepositTime = block.timestamp;
        user.treeLevel = _calculateTreeLevel(user.totalSaved);

        if (amount >= MIN_REWARD_DEPOSIT) {
            uint256 reward = _calculateReward(normalizedAmount, user.streak);
            user.pendingFlexibleRewards += reward;
            user.rewardUnlockTime = block.timestamp + rewardLockDuration;
        }

        emit FlexibleDeposited(msg.sender, stablecoinAddress, amount, block.timestamp);
        emit TreeLevelUpdated(msg.sender, user.treeLevel);
        emit StreakUpdated(msg.sender, user.streak);
    }

    /**
     * @notice Withdraws funds from flexible savings.
     *
     * @dev Pending flexible rewards are forfeited on withdrawal.
     *
     * @param stablecoinAddress Stablecoin to withdraw.
     * @param amount Amount to withdraw.
     */

    function withdraw(address stablecoinAddress, uint256 amount) external nonReentrant whenNotPaused {
        if (!supportedStablecoins[stablecoinAddress]) revert TreeVault__UnsupportedStablecoin();
        if (amount == 0) revert TreeVault__AmountMustBeGreaterThanZero();

        if (flexibleBalances[msg.sender][stablecoinAddress] < amount) {
            revert TreeVault__InsufficientBalance();
        }

        uint256 normalizedAmount = _normalizeAmount(stablecoinAddress, amount);

        User storage user = users[msg.sender];

        flexibleBalances[msg.sender][stablecoinAddress] -= amount;
        user.totalSaved -= normalizedAmount;
        totalFlexibleDeposits -= normalizedAmount;

        user.treeLevel = _calculateTreeLevel(user.totalSaved);

        // Early withdrawal forfeits flexible rewards
        if (user.pendingFlexibleRewards > 0) {
            user.pendingFlexibleRewards = 0;
        }

        IERC20(stablecoinAddress).safeTransfer(msg.sender, amount);

        emit FlexibleWithdrawn(msg.sender, stablecoinAddress, amount, block.timestamp);
        emit TreeLevelUpdated(msg.sender, user.treeLevel);
    }

    /*//////////////////////////////////////////////////////////////
                        LOCKED SAVINGS
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Creates a fixed-term savings position.
     *
     * @param stablecoinAddress Supported stablecoin.
     * @param amount Deposit amount.
     * @param duration Lock duration.
     *
     * @return lockId Newly created lock identifier.
     */

    function lockSavings(address stablecoinAddress, uint256 amount, uint256 duration)
        external
        nonReentrant
        whenNotPaused
        returns (uint256 lockId)
    {
        if (!supportedStablecoins[stablecoinAddress]) {
            revert TreeVault__UnsupportedStablecoin();
        }

        uint256 normalizedAmount = _normalizeAmount(stablecoinAddress, amount);

        if (normalizedAmount < MIN_DEPOSIT) {
            revert TreeVault__DepositTooSmall();
        }

        uint16 multiplier;

        if (duration == LOCK_15) {
            multiplier = 105; // 5%
        } else if (duration == LOCK_30) {
            multiplier = 110; // 10%
        } else if (duration == LOCK_45) {
            multiplier = 120; // 20%
        } else if (duration == LOCK_60) {
            multiplier = 130; // 30%
        } else if (duration == LOCK_90) {
            multiplier = 150; // 50%
        } else {
            revert TreeVault__InvalidLockDuration();
        }

        IERC20(stablecoinAddress).safeTransferFrom(msg.sender, address(this), amount);

        User storage user = users[msg.sender];

        if (user.lastDepositTime == 0) {
            totalUsers++;
        }

        _updateStreak(user);

        lockId = nextLockId++;

        lockedPositions[msg.sender][lockId] = LockedPosition({
            id: lockId,
            stablecoin: stablecoinAddress,
            amount: amount,
            normalizedAmount: normalizedAmount,
            unlockTime: block.timestamp + duration,
            rewardMultiplier: multiplier,
            claimed: false
        });

        userLockIds[msg.sender].push(lockId);

        user.totalSaved += normalizedAmount;
        totalLockedDeposits += normalizedAmount;

        user.lastDepositTime = block.timestamp;
        user.treeLevel = _calculateTreeLevel(user.totalSaved);

        uint256 reward = 0;

        if (normalizedAmount >= MIN_REWARD_DEPOSIT) {
            reward = (_calculateReward(normalizedAmount, user.streak) * multiplier) / 100;

            user.pendingLockedRewards += reward;
            user.rewardUnlockTime = block.timestamp + duration;
        }

        emit LockedDeposited(msg.sender, lockId, stablecoinAddress, amount, block.timestamp + duration);

        emit TreeLevelUpdated(msg.sender, user.treeLevel);
        emit StreakUpdated(msg.sender, user.streak);
    }

    /**
     * @notice Claims matured locked savings.
     *
     * @dev Emergency unlock allows claiming before maturity.
     *
     * @param lockId Position identifier.
     */

    function claimLockedSavings(uint256 lockId) external nonReentrant whenNotPaused {
        LockedPosition storage position = lockedPositions[msg.sender][lockId];

        if (position.id == 0) {
            revert TreeVault__LockNotFound();
        }

        if (position.claimed) {
            revert TreeVault__LockAlreadyClaimed();
        }

        if (block.timestamp < position.unlockTime && !emergencyUnlockEnabled[position.stablecoin]) {
            revert TreeVault__LockNotMatured();
        }

        position.claimed = true;

        User storage user = users[msg.sender];

        user.totalSaved -= position.normalizedAmount;
        totalLockedDeposits -= position.normalizedAmount;

        user.treeLevel = _calculateTreeLevel(user.totalSaved);

        IERC20(position.stablecoin).safeTransfer(msg.sender, position.amount);

        emit LockedClaimed(msg.sender, lockId, position.amount, block.timestamp);

        emit TreeLevelUpdated(msg.sender, user.treeLevel);
    }

    /*//////////////////////////////////////////////////////////////
                    REWARDS & INTERNAL HELPERS
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Claims all unlocked CELO rewards.
     */

    function claimRewards() external nonReentrant whenNotPaused {
        User storage user = users[msg.sender];

        uint256 rewards = user.pendingFlexibleRewards + user.pendingLockedRewards;

        if (rewards == 0) {
            revert TreeVault__NoPendingRewards();
        }

        if (block.timestamp < user.rewardUnlockTime) {
            revert TreeVault__RewardsStillLocked();
        }

        if (celoToken.balanceOf(address(this)) < rewards) {
            revert TreeVault__RewardPoolEmpty();
        }

        user.pendingFlexibleRewards = 0;
        user.pendingLockedRewards = 0;

        totalRewardsPaid += rewards;

        celoToken.safeTransfer(msg.sender, rewards);

        emit RewardsClaimed(msg.sender, rewards, block.timestamp);
    }

    /**
     * @dev Converts token amounts to 18-decimal precision.
     */
    function _normalizeAmount(address stablecoin, uint256 amount) internal view returns (uint256) {
        uint8 decimals = IERC20Metadata(stablecoin).decimals();

        if (decimals == 18) {
            return amount;
        }

        if (decimals > 18) {
            return amount / (10 ** (decimals - 18));
        }

        return amount * (10 ** (18 - decimals));
    }

    /**
     * @dev Calculates protocol rewards.
     */
    function _calculateReward(uint256 normalizedAmount, uint8 streak) internal view returns (uint256) {
        uint256 effectiveStreak = streak > MAX_STREAK ? MAX_STREAK : streak;

        uint256 baseReward = normalizedAmount * baseRewardRate / REWARD_UNIT;

        uint256 streakReward = normalizedAmount * streakBonusRate * effectiveStreak / REWARD_UNIT;

        return baseReward + streakReward;
    }

    /**
     * @dev Updates user streak based on deposit timing.
     */
    function _updateStreak(User storage user) internal {
        if (user.lastDepositTime == 0) {
            user.streak = 1;
            return;
        }

        uint256 elapsed = block.timestamp - user.lastDepositTime;

        if (elapsed <= 1 days) {
            if (user.streak < MAX_STREAK) {
                user.streak++;
            }
        } else if (elapsed > 3 days) {
            user.streak = 1;
        }
    }

    /**
     * @dev Determines tree level from total savings.
     */
    function _calculateTreeLevel(uint256 total) internal pure returns (uint8) {
        if (total >= 500e18) return 6;
        if (total >= 250e18) return 5;
        if (total >= 100e18) return 4;
        if (total >= 50e18) return 3;
        if (total >= 20e18) return 2;
        if (total >= 5e18) return 1;

        return 0;
    }

    /*//////////////////////////////////////////////////////////////
                            VIEW FUNCTIONS
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Returns all user statistics.
     *
     * @param account User address.
     */

    function getUserData(address account)
        external
        view
        returns (
            uint256 totalSaved,
            uint8 treeLevel,
            uint8 streak,
            uint256 pendingFlexibleRewards,
            uint256 pendingLockedRewards,
            uint256 rewardUnlockTime
        )
    {
        User memory u = users[account];

        return
            (u.totalSaved, u.treeLevel, u.streak, u.pendingFlexibleRewards, u.pendingLockedRewards, u.rewardUnlockTime);
    }

    function getFlexibleBalance(address user, address stablecoin) external view returns (uint256) {
        return flexibleBalances[user][stablecoin];
    }

    function getLockedBalance(address user) public view returns (uint256 total) {
        uint256[] memory ids = userLockIds[user];

        for (uint256 i = 0; i < ids.length; ++i) {
            LockedPosition memory position = lockedPositions[user][ids[i]];

            if (!position.claimed) {
                total += position.normalizedAmount;
            }
        }
    }

    function getUserLockIds(address user) external view returns (uint256[] memory) {
        return userLockIds[user];
    }

    function getLockedPosition(address user, uint256 lockId) external view returns (LockedPosition memory) {
        return lockedPositions[user][lockId];
    }

    /*//////////////////////////////////////////////////////////////
                        PROTOCOL STATS
    //////////////////////////////////////////////////////////////*/

    /// @notice Returns protocol statistics.

    function getTotalValueLocked() external view returns (uint256) {
        return totalFlexibleDeposits + totalLockedDeposits;
    }

    function getFlexibleTVL() external view returns (uint256) {
        return totalFlexibleDeposits;
    }

    function getLockedTVL() external view returns (uint256) {
        return totalLockedDeposits;
    }

    function getRewardPoolBalance() external view returns (uint256) {
        return celoToken.balanceOf(address(this));
    }

    function getTotalRewardsDistributed() external view returns (uint256) {
        return totalRewardsPaid;
    }

    function getSupportedStablecoinStatus(address token) external view returns (bool) {
        return supportedStablecoins[token];
    }

    function getProtocolStats() external view returns (ProtocolStats memory) {
        return ProtocolStats({
            totalUsers: totalUsers,
            totalValueLocked: totalFlexibleDeposits + totalLockedDeposits,
            flexibleTVL: totalFlexibleDeposits,
            lockedTVL: totalLockedDeposits,
            rewardPool: celoToken.balanceOf(address(this)),
            rewardsDistributed: totalRewardsPaid
        });
    }

    /*//////////////////////////////////////////////////////////////
                            OWNER FUNCTIONS
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Adds a supported stablecoin.
     *
     * @dev Callable only by the protocol owner .
     *
     * @param token Stablecoin address.
     */

    function addSupportedStablecoin(address token) external onlyOwner {
        if (token == address(0)) revert TreeVault__ZeroAddress();

        if (token == address(celoToken)) {
            revert TreeVault__InvalidToken();
        }

        if (supportedStablecoins[token]) {
            revert TreeVault__AlreadySupported();
        }

        uint8 decimals = IERC20Metadata(token).decimals();

        if (decimals > 18) {
            revert TreeVault__UnsupportedDecimals();
        }
        supportedStablecoins[token] = true;
        emit StablecoinAdded(token);
    }

    /**
     * @notice Removes a supported stablecoin from new deposits.
     *
     * @dev Existing user balances remain withdrawable.
     */
    function removeSupportedStablecoin(address token) external onlyOwner {
        supportedStablecoins[token] = false;
        emit StablecoinRemoved(token);
    }

    /**
     * @notice Funds the protocol reward pool.
     */
    function refillRewards(uint256 amount) external onlyOwner {
        if (amount == 0) revert TreeVault__AmountMustBeGreaterThanZero();
        celoToken.safeTransferFrom(msg.sender, address(this), amount);
        emit RewardsFunded(msg.sender, amount);
    }

    /**
     * @notice Updates reward parameters.
     *
     * @dev Does not modify rewards already accrued by users.
     */
    function setRewardParameters(uint256 baseRate, uint256 streakRate, uint256 lockDuration) external onlyOwner {
        if (baseRate == 0 || streakRate == 0) {
            revert TreeVault__InvalidRewardParameters();
        }

        baseRewardRate = baseRate;
        streakBonusRate = streakRate;
        rewardLockDuration = lockDuration;

        emit RewardParametersUpdated(baseRate, streakRate, lockDuration);
    }

    /**
     * @notice Enables emergency unlock for a stablecoin.
     *
     * @dev Existing locked positions become immediately claimable.
     * New deposits are automatically disabled.
     */
    function enableEmergencyUnlock(address token) external onlyOwner {
        emergencyUnlockEnabled[token] = true;
        supportedStablecoins[token] = false;

        emit EmergencyUnlockEnabled(token);
    }

    /**
     * @notice Disables emergency unlock.
     */
    function disableEmergencyUnlock(address token) external onlyOwner {
        emergencyUnlockEnabled[token] = false;
        supportedStablecoins[token] = true;

        emit EmergencyUnlockDisabled(token);
    }
    /*//////////////////////////////////////////////////////////////
                            RESCUE
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Rescues unsupported ERC20 tokens accidentally sent to the contract.
     *
     * @dev Cannot rescue supported stablecoins or CELO reward tokens.
     */

    function rescueUnsupportedToken(address token, address to, uint256 amount) external onlyOwner {
        if (to == address(0)) {
            revert TreeVault__InvalidRecipient();
        }

        // Never allow protocol assets to be rescued
        if (token == address(celoToken) || supportedStablecoins[token]) {
            revert TreeVault__CannotRescueProtocolToken();
        }

        IERC20(token).safeTransfer(to, amount);

        emit UnsupportedTokenRescued(token, to, amount);
    }

    /**
     * @notice Pauses protocol operations.
     *
     * @dev Callable only by owner.
     */
    function pause() external onlyOwner {
        _pause();
    }

    /**
     * @notice Resumes protocol operations.
     */
    function unpause() external onlyOwner {
        _unpause();
    }
}
