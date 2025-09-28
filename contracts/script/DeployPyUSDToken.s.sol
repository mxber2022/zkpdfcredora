// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {PyUSDToken} from "../src/PyUSDToken.sol";

contract DeployPyUSDToken is Script {
    function run() external {
        vm.startBroadcast();
        
        console.log("=== Deploying PyUSD Token on Horizon Testnet ===");
        console.log("Deployer address:");
        console.log(msg.sender);
        
        // Deploy PyUSD Token
        PyUSDToken pyusd = new PyUSDToken(
            "PayPal USD",              // name
            "PYUSD",                   // symbol
            6,                         // decimals (same as real PyUSD)
            1000000 * 1e6            // initial supply: 1,000,000 PyUSD (6 decimals)
        );
        
        console.log("PyUSD Token deployed at:");
        console.log(address(pyusd));
        console.log("Token name:", pyusd.name());
        console.log("Token symbol:", pyusd.symbol());
        console.log("Token decimals:", pyusd.decimals());
        console.log("Initial supply:", pyusd.totalSupply());
        console.log("Deployer balance:", pyusd.balanceOf(msg.sender));
        
        console.log("\n=== PyUSD Token Functions ===");
        console.log("mint(address to, uint256 amount) - Mint PyUSD tokens to address");
        console.log("burn(address from, uint256 amount) - Burn PyUSD tokens from address");
        console.log("airdrop(address[] recipients, uint256[] amounts) - Airdrop to multiple addresses");
        console.log("transfer(address to, uint256 amount) - Transfer PyUSD tokens");
        console.log("approve(address spender, uint256 amount) - Approve spending");
        console.log("transferFrom(address from, address to, uint256 amount) - Transfer from approved address");
        console.log("getTokenInfo() - Get token information");
        
        console.log("\n=== Example Usage ===");
        console.log("// Mint 1000 PyUSD tokens to an address");
        console.log("pyusd.mint(recipientAddress, 1000 * 1e6);");
        console.log("");
        console.log("// Airdrop to multiple addresses");
        console.log("address[] memory recipients = [address1, address2, address3];");
        console.log("uint256[] memory amounts = [100 * 1e6, 200 * 1e6, 300 * 1e6];");
        console.log("pyusd.airdrop(recipients, amounts);");
        console.log("");
        console.log("// Transfer PyUSD tokens");
        console.log("pyusd.transfer(recipientAddress, 500 * 1e6); // 500 PyUSD");
        
        console.log("\n=== Important Notes ===");
        console.log("PyUSD has 6 decimals (not 18 like ETH)");
        console.log("1 PyUSD = 1e6 units");
        console.log("$1.00 = 1 * 1e6");
        console.log("$100.00 = 100 * 1e6");
        console.log("$1,000.00 = 1000 * 1e6");
        
        console.log("\n=== Horizon Testnet Deployment Complete ===");
        console.log("PyUSD Token Address:");
        console.log(address(pyusd));
        console.log("Network: Horizon Testnet");
        console.log("Chain ID: 845320009");
        console.log("RPC: https://horizen-rpc-testnet.appchain.base.org");
        console.log("Explorer: https://horizen-explorer-testnet.appchain.base.org/");
        
        vm.stopBroadcast();
    }
}
