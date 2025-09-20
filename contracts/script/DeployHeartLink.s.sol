// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import {Script} from "forge-std/Script.sol";
import {HelperConfig} from "./HelperConfig.s.sol";
import {HeartLink} from "../src/HeartLink.sol";

contract DeployHeartLink is Script {
    function deployHeartLink() public returns (HeartLink, HelperConfig) {
        HelperConfig helperConfig = new HelperConfig(); // This comes with our mocks!
        address priceFeed = helperConfig.getConfigByChainId(block.chainid).priceFeed;

        vm.startBroadcast();
        HeartLink heartLink = new HeartLink(priceFeed);
        vm.stopBroadcast();
        return (heartLink, helperConfig);
    }

    function run() external returns (HeartLink, HelperConfig) {
        return deployHeartLink();
    }
}