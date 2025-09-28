// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {PyUSDToken} from "../src/PyUSDToken.sol";

contract FundLoanContract is Script {
    function run() external {
        vm.startBroadcast();
        
        console.log("=== Funding Loan Contract with PyUSD Tokens ===");
        
        // Contract addresses
        address pyusdTokenAddress = 0x1A463De40d1a508574a0Bd668Fbd063a5f161933;
        address loanContractAddress = 0x4e6AE06ed9812C007Ec45C6b152389924C405b64;
        
        PyUSDToken pyusd = PyUSDToken(pyusdTokenAddress);
        
        console.log("PyUSD Token Address:", pyusdTokenAddress);
        console.log("Loan Contract Address:", loanContractAddress);
        
        // Check current balances
        uint256 deployerBalance = pyusd.balanceOf(msg.sender);
        uint256 contractBalance = pyusd.balanceOf(loanContractAddress);
        
        console.log("Deployer PyUSD Balance:", deployerBalance);
        console.log("Loan Contract PyUSD Balance:", contractBalance);
        
        // Fund the loan contract with 100,000 PyUSD
        uint256 fundingAmount = 100000 * 1e6; // 100,000 PyUSD (6 decimals)
        
        console.log("Transferring", fundingAmount / 1e6, "PyUSD to loan contract...");
        
        // Transfer PyUSD to the loan contract
        pyusd.transfer(loanContractAddress, fundingAmount);
        
        // Check new balances
        uint256 newContractBalance = pyusd.balanceOf(loanContractAddress);
        uint256 newDeployerBalance = pyusd.balanceOf(msg.sender);
        
        console.log("New Loan Contract Balance:", newContractBalance / 1e6, "PyUSD");
        console.log("New Deployer Balance:", newDeployerBalance / 1e6, "PyUSD");
        
        console.log("SUCCESS: Loan contract funded successfully!");
        console.log("The contract now has sufficient PYUSD tokens for lending.");
        
        vm.stopBroadcast();
    }
}
