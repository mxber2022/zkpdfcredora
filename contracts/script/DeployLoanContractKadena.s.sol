// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {SalaryBasedLoanContract} from "../src/SalaryBasedLoanContract.sol";
import {PyUSDToken} from "../src/PyUSDToken.sol";

contract DeployLoanContractKadena is Script {
    function run() external {
        vm.startBroadcast();
        
        console.log("=== Deploying Salary-Based Loan Contract on Kadena Testnet ===");
        console.log("Deployer address:");
        console.log(msg.sender);
        
        // SP1 Verifier Gateway address (using Sepolia address as placeholder)
        address sepoliaVerifier = 0x397A5f7f3dBd538f23DE225B51f532c34448dA9B;
        
        // Salary Program VKey (from your existing salary verification system)
        bytes32 salaryVKey = 0x002e215f1951759e1af40cb26d038888636ec593419636bc39c747ec6e004e08;
        
        // Deploy PyUSD Token first
        console.log("\n=== Deploying PyUSD Token on Kadena Testnet ===");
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
        console.log("Initial supply:", pyusd.totalSupply() / 1e6, "PyUSD");
        console.log("Deployer balance:", pyusd.balanceOf(msg.sender) / 1e6, "PyUSD");
        
        // Deploy the SalaryBasedLoanContract
        console.log("\n=== Deploying Salary-Based Loan Contract ===");
        SalaryBasedLoanContract loanContract = new SalaryBasedLoanContract(
            sepoliaVerifier,
            salaryVKey,
            address(pyusd)
        );
        
        console.log("SalaryBasedLoanContract deployed at:");
        console.log(address(loanContract));
        console.log("Contract owner:");
        console.log(loanContract.owner());
        console.log("Verifier address:");
        console.log(loanContract.verifier());
        console.log("USD Token address:");
        console.log(address(loanContract.usdToken()));
        
        // Fund the contract with PyUSD tokens
        console.log("\n=== Funding Loan Contract ===");
        uint256 fundingAmount = 100000 * 1e6; // 100,000 PyUSD (6 decimals)
        console.log("Transferring", fundingAmount / 1e6, "PyUSD to loan contract...");
        pyusd.transfer(address(loanContract), fundingAmount);
        
        // Check balances
        uint256 contractBalance = pyusd.balanceOf(address(loanContract));
        uint256 deployerBalance = pyusd.balanceOf(msg.sender);
        
        console.log("Loan Contract PyUSD Balance:", contractBalance / 1e6, "PyUSD");
        console.log("Deployer PyUSD Balance:", deployerBalance / 1e6, "PyUSD");
        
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
        console.log("=== Interest Rates by Salary Range ===");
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
        
        console.log("\n=== Contract Functions ===");
        console.log("verifySalaryProof(bytes publicValues, bytes proof) - Extract salary range from proof data");
        console.log("applyForLoan(uint256 amount, uint256 termMonths, bytes32 documentCommitment) - Apply for loan");
        console.log("approveLoan(uint256 loanId) - Approve loan application");
        console.log("rejectLoan(uint256 loanId, string reason) - Reject loan application");
        console.log("makePayment(uint256 loanId, uint256 paymentAmount) - Make loan payment");
        console.log("checkLoanStatus(uint256 loanId) - Check loan status");
        console.log("getUserLoans(address user) - Get user's loan history");
        console.log("getLoanDetails(uint256 loanId) - Get loan details");
        console.log("isDocumentVerified(bytes32 documentCommitment) - Check if document is verified");
        console.log("getDocumentSalaryRange(bytes32 documentCommitment) - Get salary range for document");
        
        console.log("\n=== Example Loan Application ===");
        console.log("// First verify salary document (proof verification is commented out)");
        console.log("loanContract.verifySalaryProof(publicValues, proof);");
        console.log("// Note: This just extracts salary range from proof data");
        console.log("");
        console.log("// Then apply for loan");
        console.log("uint256 loanId = loanContract.applyForLoan(");
        console.log("    2000 * 1e6,               // $2,000 USD loan amount");
        console.log("    12,                         // 12 months term");
        console.log("    documentCommitment          // Document commitment from verification");
        console.log(");");
        
        console.log("\n=== Kadena Testnet Deployment Complete ===");
        console.log("Salary-Based Loan Contract:");
        console.log(address(loanContract));
        console.log("PyUSD Token:");
        console.log(address(pyusd));
        console.log("Network: Kadena Testnet");
        console.log("Chain ID: 5920");
        console.log("RPC: https://evm-testnet.chainweb.com/chainweb/0.0/evm-testnet/chain/20/evm/rpc");
        console.log("Explorer: http://chain-20.evm-testnet-blockscout.chainweb.com/");
        
        console.log("\n=== Next Steps ===");
        console.log("1. Get Kadena testnet tokens from faucet");
        console.log("2. Start accepting loan applications");
        console.log("3. Approve/reject loans as owner");
        console.log("4. Monitor loan payments and status");
        console.log("5. PyUSD token has 6 decimals (not 18 like ETH)");
        
        vm.stopBroadcast();
    }
}
