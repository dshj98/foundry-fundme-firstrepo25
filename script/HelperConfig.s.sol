// SPDX-License-Identifier: MIT

// 1. Deploy mocks when we are on local anvil chain
// 2. Keep track of contract address across different chains

pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "lib/chainlink-brownie-contracts/contracts/src/v0.8/tests/MockV3Aggregator.sol";

contract HelperConfig is Script {
    NetworkConfig public activeNetworkConfig;
    uint8 public DECIMALS = 8;
    int256 public INITIAL_PRICE = 2000e8;

    struct NetworkConfig {
        address priceFeed; //Eth/USD price feed address
    }

    constructor() {
        if (block.chainid == 11155111) {
            activeNetworkConfig = getSepoliaEthConfig();
        }
        //elseif (block.chainid == 1) {
        //activeNetworkConfig = getMainNetEthConfig();
        //}
        else {
            activeNetworkConfig = getorcreateAnvilEthConfig();
        }
    }

    function getSepoliaEthConfig() public pure returns (NetworkConfig memory) {
        // price feed address
        NetworkConfig memory sepoliaconfig = NetworkConfig({
            priceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306
        });
        return sepoliaconfig;
    }

    // function getMainNetEthConfig() public pure returns (NetworkConfig memory) {
    // price feed address
    //NetworkConfig memory mainnetconfig = NetworkConfig({
    //   priceFeed: //Input mainnet address
    // });

    function getorcreateAnvilEthConfig() public returns (NetworkConfig memory) {
        //price feed address
        if (activeNetworkConfig.priceFeed != address(0)) {
            return activeNetworkConfig;
        }

        vm.startBroadcast();
        MockV3Aggregator mockPriceFeed = new MockV3Aggregator(
            DECIMALS,
            INITIAL_PRICE
        );
        vm.stopBroadcast();
        NetworkConfig memory anvilconfig = NetworkConfig({
            priceFeed: address(mockPriceFeed)
        });
        return anvilconfig;
    }
}
