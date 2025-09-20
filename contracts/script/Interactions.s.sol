// // SPDX-License-Identifier: UNLICENSED
// pragma solidity ^0.8.30;
// import {Script, console} from "forge-std/Script.sol";
// import {HeartLink} from "../src/HeartLink.sol";
// import {DevOpsTools} from "foundry-devops/src/DevOpsTools.sol";

// contract FundHeartLink is Script {
//     uint256 SEND_VALUE = 0.1 ether;

//     function fundHeartLink(address mostRecentlyDeployed) public returns (bool) {
//         console.log("Funded HeartLink with %s", SEND_VALUE);
//         vm.startBroadcast();
//         HeartLink heartLink = HeartLink(payable(mostRecentlyDeployed));

//         heartLink.addRecipient(address(0x123));
//         heartLink.addRecipient(address(0x456));

//         heartLink.fund{value: SEND_VALUE}(address(0x123),"Good luck!");
//         heartLink.fund{value: SEND_VALUE}(address(0x456),"Have fun!");

//         heartLink.withdraw();
//         vm.stopBroadcast();
//         return true;
//     }

//     function run() external returns (bool) {
//         address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("HeartLink", block.chainid);
//         return fundHeartLink(mostRecentlyDeployed);
//     }
// }

// contract WithdrawHeartLink is Script {
//     function withdrawHeartLink(address mostRecentlyDeployed) public {
//         vm.startBroadcast();
//         HeartLink(payable(mostRecentlyDeployed)).withdraw();
//         vm.stopBroadcast();
//         console.log("Withdraw HeartLink balance!");
//     }

//     function run() external {
//         address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("HeartLink", block.chainid);
//         withdrawHeartLink(mostRecentlyDeployed);
//     }
// }