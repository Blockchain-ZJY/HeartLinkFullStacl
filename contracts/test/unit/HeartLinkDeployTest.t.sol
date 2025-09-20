// SPDX-License-Identifier: MIT

pragma solidity ^0.8.30;

import {HeartLink} from "../../src/HeartLink.sol";
import {HelperConfig, CodeConstants} from "../../script/HelperConfig.s.sol";
import {Test} from "forge-std/Test.sol";

contract HeartLinkDeployTest is Test {
    HeartLink public heartLink;

    function setUp() public {
        heartLink = new HeartLink(0x694AA1769357215DE4FAC081bf1f309aDC325306);
    }

    function testDeploy() public view {
        assertEq(address(heartLink.getPriceFeed()), 0x694AA1769357215DE4FAC081bf1f309aDC325306);
    }
}
