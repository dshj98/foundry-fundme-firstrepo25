// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import "forge-std/Test.sol"; // for Test
import "forge-std/console.sol"; // for console.log
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {FundFundMe, WithdrawFundMe} from "../../script/Interactions.s.sol";

contract InteractionsTest is Test {
    FundMe fundMe; // Declaring a variable
    address USER = makeAddr("user"); // Creating a random address
    uint256 constant SEND_VALUE = 0.01 ether; // Constant to use
    uint256 constant STARTING_BALANCE = 10 ether; // Constant to use
    uint256 constant GAS_PRICE = 1; // Constant to use

    function setUp() external {
        // Similar to constructor
        DeployFundMe deployFundMe = new DeployFundMe(); // New instance of DeployFundMe helper contract
        fundMe = deployFundMe.run(); // Calls the run() function of DeployFundMe which deploys FundMe and returns its address in fundMe
        vm.deal(USER, 1e18); // Funding the user address with SEND_VALUE Eth
    }

    function testUserCanFundInteractions() public {
        //vm.prank(USER); // To force next transaction to appear as if it is coming from USER
        FundFundMe fundFundMe = new FundFundMe();
        fundFundMe.fundFundMe(address(fundMe));

        address funder = fundMe.getFunder(0);
        assertEq(funder, msg.sender);
        WithdrawFundMe withdrawFundMe = new WithdrawFundMe();
        withdrawFundMe.withdrawFundMe(address(fundMe));

        assert(address(fundMe).balance == 0);
    }
}
