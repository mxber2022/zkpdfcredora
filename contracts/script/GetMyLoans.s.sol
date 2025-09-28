// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {SalaryBasedLoanContract} from "../src/SalaryBasedLoanContract.sol";

contract GetMyLoans is Script {
    function run() external {
        vm.startBroadcast();
        
        console.log("=== Getting My Loan Data ===");
        
        // Contract address
        address loanContractAddress = 0x4e6AE06ed9812C007Ec45C6b152389924C405b64;
        SalaryBasedLoanContract loanContract = SalaryBasedLoanContract(loanContractAddress);
        
        console.log("Loan Contract:", loanContractAddress);
        console.log("My Address:", msg.sender);
        
        // Get my loan IDs
        uint256[] memory myLoanIds = loanContract.getUserLoans(msg.sender);
        console.log("Number of loans:", myLoanIds.length);
        
        if (myLoanIds.length == 0) {
            console.log("No loans found for this address.");
            vm.stopBroadcast();
            return;
        }
        
        console.log("\n=== My Loan Details ===");
        
        for (uint256 i = 0; i < myLoanIds.length; i++) {
            uint256 loanId = myLoanIds[i];
            console.log("\n--- Loan ID:", loanId, "---");
            
            // Get loan details
            SalaryBasedLoanContract.Loan memory loan = loanContract.getLoanDetails(loanId);
            
            console.log("Borrower:", loan.borrower);
            console.log("Amount:", loan.amount / 1e6, "PyUSD");
            console.log("Interest Rate:", loan.interestRate, "basis points");
            console.log("Term:", loan.termMonths, "months");
            console.log("Monthly Payment:", loan.monthlyPayment / 1e6, "PyUSD");
            console.log("Total Amount:", loan.totalAmount / 1e6, "PyUSD");
            console.log("Remaining Balance:", loan.remainingBalance / 1e6, "PyUSD");
            console.log("Start Time:", loan.startTime);
            console.log("Last Payment Time:", loan.lastPaymentTime);
            console.log("Is Active:", loan.isActive);
            console.log("Is Paid Off:", loan.isPaidOff);
            console.log("Salary Range:", loan.salaryRange);
            console.log("Document Commitment:");
            console.logBytes32(loan.documentCommitment);
            
            // Calculate loan status
            if (loan.isPaidOff) {
                console.log("Status: PAID OFF");
            } else if (loan.isActive) {
                console.log("Status: ACTIVE");
                
                // Check if overdue
                (bool isOverdue, uint256 daysOverdue) = loanContract.checkLoanStatus(loanId);
                if (isOverdue) {
                    console.log("WARNING: Loan is overdue by", daysOverdue, "days");
                } else {
                    console.log("Status: Current (not overdue)");
                }
            } else {
                console.log("Status: PENDING APPROVAL");
            }
            
            // Calculate progress
            if (loan.totalAmount > 0) {
                uint256 paidAmount = loan.totalAmount - loan.remainingBalance;
                uint256 progressPercent = (paidAmount * 100) / loan.totalAmount;
                console.log("Progress:", progressPercent, "% paid off");
            }
        }
        
        // Check if I have an active loan
        bool hasActiveLoan = loanContract.hasActiveLoan(msg.sender);
        console.log("\n=== Summary ===");
        console.log("Has Active Loan:", hasActiveLoan);
        console.log("Total Loans:", myLoanIds.length);
        
        // Get contract stats
        (uint256 totalLoansIssued, uint256 totalActiveLoans, uint256 contractBalance, uint256 nextLoanId) = 
            loanContract.getContractStats();
        
        console.log("\n=== Contract Overview ===");
        console.log("Total Loans Issued:", totalLoansIssued);
        console.log("Total Active Loans:", totalActiveLoans);
        console.log("Contract Balance:", contractBalance / 1e6, "PyUSD");
        console.log("Next Loan ID:", nextLoanId);
        
        vm.stopBroadcast();
    }
}
