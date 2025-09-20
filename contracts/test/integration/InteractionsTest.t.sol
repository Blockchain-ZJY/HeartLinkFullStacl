// // SPDX-License-Identifier: MIT

// pragma solidity ^0.8.19;

// import {DeployHeartLink} from "../../script/DeployHeartLink.s.sol";
// import {WithdrawHeartLink} from "../../script/Interactions.s.sol";
// import {HeartLink} from "../../src/HeartLink.sol";
// import {HelperConfig} from "../../script/HelperConfig.s.sol";
// import {Test, console} from "forge-std/Test.sol";
// import {StdCheats} from "forge-std/StdCheats.sol";

// contract InteractionsTest is  StdCheats, Test {
//     HeartLink public heartLink;
//     HelperConfig public helperConfig;

//     uint256 public constant SEND_VALUE = 0.1 ether; // just a value to make sure we are sending enough!
//     uint256 public constant STARTING_USER_BALANCE = 10 ether;
//     uint256 public constant GAS_PRICE = 1;

//     address public constant SENDER = address(1);
//     address public constant SENDER1 = address(3);
//     address public constant RECIPIENT = address(2);
 
//     // uint256 public constant SEND_VALUE = 1e18;
//     // uint256 public constant SEND_VALUE = 1_000_000_000_000_000_000;
//     // uint256 public constant SEND_VALUE = 1000000000000000000;

//     function setUp() external {
//         DeployHeartLink deployer = new DeployHeartLink();
//         (heartLink, helperConfig) = deployer.deployHeartLink();
//         vm.deal(SENDER, STARTING_USER_BALANCE);
//         vm.deal(SENDER1, STARTING_USER_BALANCE);
//     }

//     function testSenderCanFundAndRecipientCanWithdraw() public  {
//         uint256 preRecipientBalance = address(RECIPIENT).balance;
//         vm.prank(heartLink.getOwner()); // Owner执行增加接受者地址
//         heartLink.addRecipient(RECIPIENT);
        
//         address[] memory allre = heartLink.getAllRecipients();
//         assert(allre[0]==RECIPIENT);
        
//         // Using vm.prank to simulate funding from the SENDER address
//         vm.prank(SENDER);
//         heartLink.fund{value: SEND_VALUE}(RECIPIENT,"Good luck!!");
//         vm.prank(SENDER1);
//         heartLink.fund{value: SEND_VALUE}(RECIPIENT,"Good luck!!");
//         assert(heartLink.getRecipientsSumToken(RECIPIENT)==2*SEND_VALUE);

//         vm.expectRevert();
//         vm.prank(SENDER1);
//         heartLink.withdraw();

//         vm.prank(RECIPIENT);
//         heartLink.withdraw();
//         assert(heartLink.getRecipientBalance(RECIPIENT) == 0);
//         assert(address(RECIPIENT).balance == SEND_VALUE*2 + preRecipientBalance);
//     }
// }
