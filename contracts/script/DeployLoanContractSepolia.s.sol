// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {SalaryBasedLoanContract} from "../src/SalaryBasedLoanContract.sol";
import {PyUSDToken} from "../src/PyUSDToken.sol";

contract DeployLoanContractSepolia is Script {
    function run() external {
        vm.startBroadcast();
        
        console.log("=== Deploying Salary-Based Loan Contract on Ethereum Sepolia ===");
        console.log("Deployer address:");
        console.log(msg.sender);
        
        // SP1 Verifier Gateway address for Sepolia
        address sepoliaVerifier = 0x397A5f7f3dBd538f23DE225B51f532c34448dA9B;
        
        // Salary Program VKey (from your existing salary verification system)
        bytes32 salaryVKey = 0x002e215f1951759e1af40cb26d038888636ec593419636bc39c747ec6e004e08;
        
        // Use the existing PyUSD token address on Sepolia
        address pyusdTokenAddress = 0xCaC524BcA292aaade2DF8A05cC58F0a65B1B3bB9;
        PyUSDToken pyusd = PyUSDToken(pyusdTokenAddress);
        
        console.log("Using existing PyUSD Token at:", pyusdTokenAddress);
        console.log("PyUSD Token name:", pyusd.name());
        console.log("PyUSD Token symbol:", pyusd.symbol());
        console.log("PyUSD Token decimals:", pyusd.decimals());
        
        // Deploy the SalaryBasedLoanContract
        console.log("\n=== Deploying Salary-Based Loan Contract ===");
        SalaryBasedLoanContract loanContract = new SalaryBasedLoanContract(
            sepoliaVerifier,
            salaryVKey,
            pyusdTokenAddress
        );
        
        console.log("SalaryBasedLoanContract deployed at:");
        console.log(address(loanContract));
        console.log("Contract owner:");
        console.log(loanContract.owner());
        console.log("Verifier address:");
        console.log(loanContract.verifier());
        console.log("PyUSD Token address:");
        console.log(address(loanContract.usdToken()));
        
        // Check current balances
        uint256 contractBalance = pyusd.balanceOf(address(loanContract));
        uint256 deployerBalance = pyusd.balanceOf(msg.sender);
        
        console.log("\n=== Current Balances ===");
        console.log("Loan Contract PyUSD Balance:", contractBalance / 1e6, "PyUSD");
        console.log("Deployer PyUSD Balance:", deployerBalance / 1e6, "PyUSD");
        
        // Fund the loan contract with PyUSD tokens if deployer has balance
        if (deployerBalance > 0) {
            console.log("\n=== Funding Loan Contract ===");
            uint256 fundingAmount = 100000 * 1e6; // 100,000 PyUSD
            console.log("Transferring", fundingAmount / 1e6, "PyUSD to loan contract...");
            
            if (deployerBalance >= fundingAmount) {
                pyusd.transfer(address(loanContract), fundingAmount);
                
                // Check new balances
                uint256 newContractBalance = pyusd.balanceOf(address(loanContract));
                uint256 newDeployerBalance = pyusd.balanceOf(msg.sender);
                
                console.log("New Loan Contract Balance:", newContractBalance / 1e6, "PyUSD");
                console.log("New Deployer Balance:", newDeployerBalance / 1e6, "PyUSD");
            } else {
                console.log("Insufficient PyUSD balance to fund contract");
                console.log("Deployer needs to acquire PyUSD tokens first");
            }
        } else {
            console.log("\n=== Funding Required ===");
            console.log("Deployer has no PyUSD tokens");
            console.log("Contract owner needs to acquire and transfer PyUSD tokens to fund lending");
        }
        
        // Display salary range limits
        console.log("\n=== Salary Range Loan Limits (USD) ===");
        console.log("0-1000: $100 max");
        console.log("1000-2000: $500 max");
        console.log("2000-3000: $1,000 max");
        console.log("3000-4000: $2,000 max");
        console.log("4000-5000: $3,000 max");
        console.log("5000-6000: $5,000 max");
        console.log("6000-7000: $8,000 max");
        console.log("7000-8000: $12,000 max");
        console.log("8000-9000: $15,000 max");
        console.log("9000-10000: $20,000 max");
        console.log("10000+: $50,000 max");
        
        // Display interest rates
        console.log("\n=== Interest Rates by Salary Range ===");
        console.log("0-1000: 20% APR");
        console.log("1000-2000: 15% APR");
        console.log("2000-3000: 12% APR");
        console.log("3000-4000: 10% APR");
        console.log("4000-5000: 8% APR");
        console.log("5000-6000: 6% APR");
        console.log("6000-7000: 5% APR");
        console.log("7000-8000: 4% APR");
        console.log("8000-9000: 3% APR");
        console.log("9000-10000: 2.5% APR");
        console.log("10000+: 2% APR");
        
        console.log("\n=== Ethereum Sepolia Deployment Complete ===");
        console.log("Salary-Based Loan Contract:");
        console.log(address(loanContract));
        console.log("PyUSD Token:");
        console.log(pyusdTokenAddress);
        console.log("Network: Ethereum Sepolia Testnet");
        console.log("Chain ID: 11155111");
        console.log("RPC: https://ethereum-sepolia.publicnode.com");
        console.log("Explorer: https://sepolia.etherscan.io/");
        
        console.log("\n=== Next Steps ===");
        console.log("1. Get Sepolia ETH from faucet");
        console.log("2. Acquire PyUSD tokens for contract funding");
        console.log("3. Transfer PyUSD to loan contract for lending");
        console.log("4. Start accepting loan applications");
        console.log("5. Approve/reject loans as owner");
        console.log("6. Monitor loan payments and status");
        
        vm.stopBroadcast();
    }
}
