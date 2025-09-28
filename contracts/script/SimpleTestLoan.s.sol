// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {SalaryBasedLoanContract} from "../src/SalaryBasedLoanContract.sol";

contract SimpleTestLoan is Script {
    function run() external {
        vm.startBroadcast();
        
        console.log("=== Simple Loan Test ===");
        
        address loanContractAddress = 0x4e6AE06ed9812C007Ec45C6b152389924C405b64;
        SalaryBasedLoanContract loanContract = SalaryBasedLoanContract(loanContractAddress);
        
        // Step 1: Verify document
        string memory salaryRange = "3000-4000";
        bytes32 documentCommitment = keccak256("test_doc_123");
        bytes memory publicValues = abi.encode(salaryRange, true, documentCommitment, keccak256("test_key"));
        bytes memory proof = "mock_proof";
        
        loanContract.verifySalaryProof(publicValues, proof);
        console.log("Document verified for range:", salaryRange);
        
        // Step 2: Apply for loan
        uint256 loanAmount = 1000 * 1e6; // $1,000 PyUSD
        uint256 termMonths = 12;
        
        uint256 loanId = loanContract.applyForLoan(loanAmount, termMonths, documentCommitment);
        
        console.log("Loan applied successfully!");
        console.log("Loan ID:", loanId);
        
        // Check loan status
        SalaryBasedLoanContract.Loan memory loan = loanContract.getLoanDetails(loanId);
        console.log("Borrower:", loan.borrower);
        console.log("Amount:", loan.amount);
        console.log("Is Active:", loan.isActive);
        
        vm.stopBroadcast();
    }
}
