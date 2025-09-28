// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {SalaryBasedLoanContract} from "../src/SalaryBasedLoanContract.sol";

contract TestLoanApplication is Script {
    function run() external {
        vm.startBroadcast();
        
        console.log("=== Testing Complete Loan Application Process ===");
        
        // Contract address
        address loanContractAddress = 0x4e6AE06ed9812C007Ec45C6b152389924C405b64;
        SalaryBasedLoanContract loanContract = SalaryBasedLoanContract(loanContractAddress);
        
        console.log("Loan Contract:", loanContractAddress);
        console.log("Test User:", msg.sender);
        
        // Step 1: Verify salary document
        console.log("\n=== Step 1: Verify Salary Document ===");
        
        string memory salaryRange = "3000-4000";
        bytes32 documentCommitment = keccak256("test_salary_document_123");
        bytes32 publicKeyHash = keccak256("test_public_key_456");
        
        bytes memory publicValues = abi.encode(salaryRange, true, documentCommitment, publicKeyHash);
        bytes memory proof = "mock_proof_data";
        
        console.log("Salary Range:", salaryRange);
        console.log("Document Commitment:");
        console.logBytes32(documentCommitment);
        
        // Verify the document
        (string memory returnedSalaryRange, bool returnedSignatureValid, bytes32 returnedDocumentCommitment, bytes32 returnedPublicKeyHash) = 
            loanContract.verifySalaryProof(publicValues, proof);
        
        console.log("Document verification successful!");
        console.log("Returned Salary Range:", returnedSalaryRange);
        
        // Step 2: Apply for loan
        console.log("\n=== Step 2: Apply for Loan ===");
        
        uint256 loanAmount = 1000 * 1e6; // $1,000 PyUSD (6 decimals)
        uint256 termMonths = 12;
        
        console.log("Loan Amount: $1,000 PyUSD");
        console.log("Term: 12 months");
        
        // Check if user already has active loan
        bool hasActiveLoan = loanContract.hasActiveLoan(msg.sender);
        console.log("User has active loan:", hasActiveLoan);
        
        if (hasActiveLoan) {
            console.log("ERROR: User already has an active loan!");
            vm.stopBroadcast();
            return;
        }
        
        // Check if document is verified
        bool isDocumentVerified = loanContract.isDocumentVerified(documentCommitment);
        console.log("Document is verified:", isDocumentVerified);
        
        if (!isDocumentVerified) {
            console.log("ERROR: Document not verified!");
            vm.stopBroadcast();
            return;
        }
        
        // Apply for loan
        uint256 loanId = loanContract.applyForLoan(loanAmount, termMonths, documentCommitment);
        
        console.log("Loan application submitted successfully!");
        console.log("Loan ID:", loanId);
        
        // Get loan details
        SalaryBasedLoanContract.Loan memory loan = loanContract.getLoanDetails(loanId);
        console.log("\n=== Loan Details ===");
        console.log("Loan ID:", loan.loanId);
        console.log("Borrower:", loan.borrower);
        console.log("Amount:", loan.amount);
        console.log("Term (months):", loan.termMonths);
        console.log("Interest Rate:", loan.interestRate);
        console.log("Monthly Payment:", loan.monthlyPayment);
        console.log("Total Amount:", loan.totalAmount);
        console.log("Salary Range:", loan.salaryRange);
        console.log("Is Active:", loan.isActive);
        console.log("Is Paid Off:", loan.isPaidOff);
        
        console.log("\n=== Status ===");
        console.log("Loan application submitted successfully!");
        console.log("Waiting for owner approval...");
        console.log("Once approved, borrower will receive PyUSD tokens");
        
        vm.stopBroadcast();
    }
}
