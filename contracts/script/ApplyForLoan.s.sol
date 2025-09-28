// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {SalaryBasedLoanContract} from "../src/SalaryBasedLoanContract.sol";

contract ApplyForLoan is Script {
    function run() external {
        vm.startBroadcast();
        
        console.log("=== Applying for Loan on Horizon Testnet ===");
        
        // Contract addresses
        address loanContractAddress = 0x4e6AE06ed9812C007Ec45C6b152389924C405b64;
        SalaryBasedLoanContract loanContract = SalaryBasedLoanContract(loanContractAddress);
        
        console.log("Loan Contract Address:");
        console.log(loanContractAddress);
        console.log("Applicant Address:");
        console.log(msg.sender);
        
        // Step 1: First verify a salary document (simulate with mock data)
        console.log("\n=== Step 1: Verify Salary Document ===");
        
        // Mock salary proof data (in real scenario, this comes from the proof generation API)
        string memory salaryRange = "3000-4000";
        bool signatureValid = true;
        bytes32 documentCommitment = keccak256("mock_salary_document_123");
        bytes32 publicKeyHash = keccak256("mock_public_key_456");
        
        bytes memory publicValues = abi.encode(salaryRange, signatureValid, documentCommitment, publicKeyHash);
        bytes memory proof = "mock_proof_data";
        
        console.log("Salary Range:", salaryRange);
        console.log("Document Commitment:");
        console.logBytes32(documentCommitment);
        
        // Verify the salary document
        (string memory returnedSalaryRange, bool returnedSignatureValid, bytes32 returnedDocumentCommitment, bytes32 returnedPublicKeyHash) = 
            loanContract.verifySalaryProof(publicValues, proof);
        
        console.log("Document verified successfully!");
        console.log("Returned Salary Range:", returnedSalaryRange);
        
        // Step 2: Apply for loan
        console.log("\n=== Step 2: Apply for Loan ===");
        
        // Loan parameters
        uint256 loanAmount = 1000 * 1e6; // $1,000 PyUSD (6 decimals)
        uint256 termMonths = 12; // 12 months
        
        console.log("Loan Amount: $1,000 PyUSD");
        console.log("Term: 12 months");
        console.log("Salary Range:", salaryRange);
        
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
        
        // Get salary range limits
        console.log("Checking salary range limits...");
        uint256 maxLoanAmount = loanContract.salaryRangeLimits(salaryRange);
        console.log("Max loan amount for salary range:", maxLoanAmount);
        
        if (loanAmount > maxLoanAmount) {
            console.log("ERROR: Loan amount exceeds salary-based limit!");
            vm.stopBroadcast();
            return;
        }
        
        // Apply for the loan
        try loanContract.applyForLoan(loanAmount, termMonths, documentCommitment) returns (uint256 loanId) {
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
            
            console.log("\n=== Next Steps ===");
            console.log("1. Wait for contract owner to approve the loan");
            console.log("2. Once approved, you'll receive PyUSD tokens");
            console.log("3. Make monthly payments to pay off the loan");
            
        } catch Error(string memory reason) {
            console.log("ERROR applying for loan:", reason);
        } catch {
            console.log("ERROR: Unknown error occurred while applying for loan");
        }
        
        vm.stopBroadcast();
    }
}
