// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Script, console} from "forge-std/Script.sol";
import {HeartLink} from "../src/HeartLink.sol";
import {HelperConfig} from "./HelperConfig.s.sol";
import {MockV3Aggregator} from "../test/mock/MockV3Aggregator.sol";

/**
 * @title Deploy HeartLink to Monad Testnet
 * @notice 专门用于部署HeartLink合约到Monad测试网络的脚本
 */
contract DeployToMonad is Script {
    uint8 public constant DECIMALS = 8;
    int256 public constant INITIAL_PRICE = 2000e8; // $2000
    uint256 public constant MONAD_TESTNET_CHAIN_ID = 10143;

    function run() external returns (HeartLink, address) {
        console.log("===========================================");
        console.log(" Deploying HeartLink to Monad Testnet");
        console.log("===========================================");
        
        // 验证网络
        require(block.chainid == MONAD_TESTNET_CHAIN_ID, "Must be on Monad Testnet (Chain ID: 10143)");
        
        console.log(" Network verified: Monad Testnet");
        console.log("Chain ID:", block.chainid);
        console.log("Deployer:", msg.sender);
        console.log("Deployer balance:", msg.sender.balance / 1e18, "MON");
        
        // 检查余额
        require(msg.sender.balance > 0.1 ether, "Insufficient MON balance for deployment");
        
        vm.startBroadcast();
        
        // 1. 部署价格预言机模拟合约
        console.log("\n Deploying Mock Price Feed...");
        MockV3Aggregator priceFeed = new MockV3Aggregator(DECIMALS, INITIAL_PRICE);
        console.log("Price Feed deployed at:", address(priceFeed));
        console.log("Initial ETH/USD price: $2000");
        
        // 2. 部署HeartLink主合约
        console.log("\n  Deploying HeartLink Contract...");
        HeartLink heartLink = new HeartLink(address(priceFeed));
        console.log("HeartLink deployed at:", address(heartLink));
        
        vm.stopBroadcast();
        
        // 验证部署
        console.log("\n Verifying deployment...");
        console.log("HeartLink owner:");
        console.logAddress(heartLink.getOwner());
        console.log("Price feed address:");
        console.logAddress(address(heartLink.getPriceFeed()));
        console.log("Minimum USD:");
        console.logUint(heartLink.MINIMUM_USD() / 1e18);
        console.log("USD");
        
        console.log("\n Deployment completed successfully!");
        console.log("===========================================");
        console.log("Deployment Summary:");
        console.log("HeartLink Contract:");
        console.logAddress(address(heartLink));
        console.log("Price Feed:");
        console.logAddress(address(priceFeed));
        console.log("Network: Monad Testnet");
        console.log("Block Explorer: https://testnet.monadexplorer.com/");
        console.log("===========================================");
        
        return (heartLink, address(priceFeed));
    }
    
    /**
     * @notice 部署后验证合约功能
     */
    function verifyContract(address heartLinkAddress) external view {
        HeartLink heartLink = HeartLink(heartLinkAddress);
        
        console.log(" Contract Verification:");
        console.log("Owner:");
        console.logAddress(heartLink.getOwner());
        console.log("Minimum USD:", heartLink.MINIMUM_USD());
        console.log("Price Feed:");
        console.logAddress(address(heartLink.getPriceFeed()));
        console.log("Version:", heartLink.getVersion());
    }
}
