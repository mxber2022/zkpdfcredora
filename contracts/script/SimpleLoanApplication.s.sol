// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {SalaryBasedLoanContract} from "../src/SalaryBasedLoanContract.sol";

contract SimpleLoanApplication is Script {
    function run() external {
        vm.startBroadcast();
        
        console.log("=== Simple Loan Application ===");
        
        // Contract address
        address loanContractAddress = 0x4e6AE06ed9812C007Ec45C6b152389924C405b64;
        SalaryBasedLoanContract loanContract = SalaryBasedLoanContract(loanContractAddress);
        
        console.log("Loan Contract:", loanContractAddress);
        console.log("Applicant:", msg.sender);
        
        // Step 1: Verify salary document with mock data
        console.log("\n=== Step 1: Verify Salary Document ===");
        
        string memory salaryRange = "3000-4000";
        bytes32 documentCommitment = keccak256("test_document_123");
        bytes memory publicValues = abi.encode(salaryRange, true, documentCommitment, keccak256("test_key"));
        bytes memory proof = "mock_proof";
        
        loanContract.verifySalaryProof(publicValues, proof);
        console.log("Document verified for salary range:", salaryRange);
        
        // Step 2: Apply for loan
        console.log("\n=== Step 2: Apply for Loan ===");
        
        uint256 loanAmount = 1000 * 1e6; // $1,000 PyUSD
        uint256 termMonths = 12;
        
        console.log("Applying for $1,000 loan for 12 months...");
        
        uint256 loanId = loanContract.applyForLoan(loanAmount, termMonths, documentCommitment);
        
        console.log("Loan application submitted!");
        console.log("Loan ID:", loanId);
        
        // Get basic loan info
        SalaryBasedLoanContract.Loan memory loan = loanContract.getLoanDetails(loanId);
        console.log("Borrower:", loan.borrower);
        console.log("Amount:", loan.amount);
        console.log("Term:", loan.termMonths, "months");
        console.log("Is Active:", loan.isActive);
        
        console.log("\n=== Status ===");
        console.log("Loan application submitted successfully!");
        console.log("Waiting for owner approval...");
        console.log("Once approved, you'll receive PyUSD tokens");
        
        vm.stopBroadcast();
    }
}
