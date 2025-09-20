// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {MockV3Aggregator} from "../test/mock/MockV3Aggregator.sol";
import {Script, console} from "forge-std/Script.sol";

abstract contract CodeConstants {
    uint8 public constant DECIMALS = 8;
    int256 public constant INITIAL_PRICE = 2000000e8; // 设置一个很高的ETH价格，这样需要的ETH就很少

    /*//////////////////////////////////////////////////////////////
                               CHAIN IDS
    //////////////////////////////////////////////////////////////*/
    uint256 public constant ETH_SEPOLIA_CHAIN_ID = 11155111;
    uint256 public constant ZKSYNC_SEPOLIA_CHAIN_ID = 300;
    uint256 public constant MONAD_TESTNET_CHAIN_ID = 10143;
    uint256 public constant LOCAL_CHAIN_ID = 31337;  // anvil
}

contract HelperConfig is CodeConstants, Script {
    /*//////////////////////////////////////////////////////////////
                                 ERRORS
    //////////////////////////////////////////////////////////////*/
    error HelperConfig__InvalidChainId();

    /*//////////////////////////////////////////////////////////////
                                 TYPES
    //////////////////////////////////////////////////////////////*/
    struct NetworkConfig {
        address priceFeed;
    }

    /*//////////////////////////////////////////////////////////////
                            STATE VARIABLES
    //////////////////////////////////////////////////////////////*/
    // Local network state variables
    NetworkConfig public localNetworkConfig;
    mapping(uint256 chainId => NetworkConfig) public networkConfigs;

    /*//////////////////////////////////////////////////////////////
                               FUNCTIONS
    //////////////////////////////////////////////////////////////*/
    constructor() {
        networkConfigs[ETH_SEPOLIA_CHAIN_ID] = getSepoliaEthConfig();
        networkConfigs[ZKSYNC_SEPOLIA_CHAIN_ID] = getZkSyncSepoliaConfig();
        networkConfigs[MONAD_TESTNET_CHAIN_ID] = getMonadTestnetConfig();
        // Note: We skip doing the local config
    }

    function getConfigByChainId(uint256 chainId) public returns (NetworkConfig memory) {
        if (networkConfigs[chainId].priceFeed != address(0)) {
            return networkConfigs[chainId];
        } else if (chainId == LOCAL_CHAIN_ID) {
            return getOrCreateAnvilEthConfig();
        } else if (chainId == MONAD_TESTNET_CHAIN_ID) {
            return getOrCreateMonadTestnetConfig();
        } else {
            revert HelperConfig__InvalidChainId();
        }
    }

    /*//////////////////////////////////////////////////////////////
                                CONFIGS
    //////////////////////////////////////////////////////////////*/
    function getSepoliaEthConfig() public pure returns (NetworkConfig memory) {
        return NetworkConfig({
            priceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306 // ETH / USD
        });
    }

    function getZkSyncSepoliaConfig() public pure returns (NetworkConfig memory) {
        return NetworkConfig({
            priceFeed: 0xfEefF7c3fB57d18C5C6Cdd71e45D2D0b4F9377bF // ETH / USD
        });
    }

    function getMonadTestnetConfig() public pure returns (NetworkConfig memory) {
        // 注意：Monad测试网可能还没有官方的Chainlink价格预言机
        // 这里使用一个占位地址，实际部署时需要先部署MockV3Aggregator
        return NetworkConfig({
            priceFeed: address(0) // 将在部署时动态创建
        });
    }

    /*//////////////////////////////////////////////////////////////
                              LOCAL CONFIG
    //////////////////////////////////////////////////////////////*/
    function getOrCreateAnvilEthConfig() public returns (NetworkConfig memory) {
        // Check to see if we set an active network config
        if (localNetworkConfig.priceFeed != address(0)) {
            return localNetworkConfig;
        }

        console.log(unicode"⚠️ You have deployed a mock contract!");
        console.log("Make sure this was intentional");
        vm.startBroadcast();
        MockV3Aggregator mockPriceFeed = new MockV3Aggregator(DECIMALS, INITIAL_PRICE);
        vm.stopBroadcast();

        localNetworkConfig = NetworkConfig({priceFeed: address(mockPriceFeed)});
        return localNetworkConfig;
    }

    function getOrCreateMonadTestnetConfig() public returns (NetworkConfig memory) {
        // Check if we already have a config for Monad testnet
        if (networkConfigs[MONAD_TESTNET_CHAIN_ID].priceFeed != address(0)) {
            return networkConfigs[MONAD_TESTNET_CHAIN_ID];
        }

        console.log(unicode"🚀 Deploying Mock Price Feed for Monad Testnet...");
        console.log("ETH/USD Price Feed will be deployed");
        vm.startBroadcast();
        MockV3Aggregator mockPriceFeed = new MockV3Aggregator(DECIMALS, INITIAL_PRICE);
        vm.stopBroadcast();

        NetworkConfig memory monadConfig = NetworkConfig({priceFeed: address(mockPriceFeed)});
        networkConfigs[MONAD_TESTNET_CHAIN_ID] = monadConfig;
        
        console.log("Mock Price Feed deployed at:", address(mockPriceFeed));
        return monadConfig;
    }
}
