// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {SalaryBasedLoanContract} from "../src/SalaryBasedLoanContract.sol";

contract ApproveLoan is Script {
    function run() external {
        vm.startBroadcast();
        
        console.log("=== Approving Loan Request ===");
        
        // Contract address
        address loanContractAddress = 0x4e6AE06ed9812C007Ec45C6b152389924C405b64;
        SalaryBasedLoanContract loanContract = SalaryBasedLoanContract(loanContractAddress);
        
        console.log("Loan Contract:", loanContractAddress);
        console.log("Contract Owner:", loanContract.owner());
        console.log("Current Caller:", msg.sender);
        
        // Check if caller is the owner
        if (msg.sender != loanContract.owner()) {
            console.log("ERROR: Only contract owner can approve loans!");
            console.log("Current caller is not the owner.");
            vm.stopBroadcast();
            return;
        }
        
        // Get contract stats
        (uint256 totalLoansIssued, uint256 totalActiveLoans, uint256 contractBalance, uint256 nextLoanId) = 
            loanContract.getContractStats();
        
        console.log("\n=== Contract Status ===");
        console.log("Total Loans Issued:", totalLoansIssued);
        console.log("Total Active Loans:", totalActiveLoans);
        console.log("Contract Balance:", contractBalance / 1e6, "PyUSD");
        console.log("Next Loan ID:", nextLoanId);
        
        // Check if there are pending loans to approve
        if (nextLoanId <= 1) {
            console.log("No pending loans to approve.");
            vm.stopBroadcast();
            return;
        }
        
        // Approve the latest loan (assuming loan ID 1 or 2)
        uint256 loanIdToApprove = nextLoanId - 1; // Approve the most recent loan
        
        console.log("\n=== Approving Loan ===");
        console.log("Loan ID to approve:", loanIdToApprove);
        
        // Get loan details before approval
        SalaryBasedLoanContract.Loan memory loan = loanContract.getLoanDetails(loanIdToApprove);
        console.log("Borrower:", loan.borrower);
        console.log("Amount:", loan.amount / 1e6, "PyUSD");
        console.log("Term:", loan.termMonths, "months");
        console.log("Salary Range:", loan.salaryRange);
        console.log("Is Active:", loan.isActive);
        console.log("Is Paid Off:", loan.isPaidOff);
        
        if (loan.isActive) {
            console.log("WARNING: Loan is already active!");
        }
        
        if (loan.isPaidOff) {
            console.log("WARNING: Loan is already paid off!");
        }
        
        // Approve the loan
        console.log("Approving loan...");
        loanContract.approveLoan(loanIdToApprove);
        
        console.log("SUCCESS: Loan approved successfully!");
        
        // Get updated loan details
        loan = loanContract.getLoanDetails(loanIdToApprove);
        console.log("\n=== Updated Loan Details ===");
        console.log("Is Active:", loan.isActive);
        console.log("Is Paid Off:", loan.isPaidOff);
        console.log("Remaining Balance:", loan.remainingBalance / 1e6, "PyUSD");
        
        // Get updated contract stats
        (totalLoansIssued, totalActiveLoans, contractBalance, nextLoanId) = 
            loanContract.getContractStats();
        
        console.log("\n=== Updated Contract Status ===");
        console.log("Total Loans Issued:", totalLoansIssued);
        console.log("Total Active Loans:", totalActiveLoans);
        console.log("Contract Balance:", contractBalance / 1e6, "PyUSD");
        console.log("Next Loan ID:", nextLoanId);
        
        console.log("\n=== Success ===");
        console.log("Loan ID", loanIdToApprove, "has been approved!");
        console.log("Borrower will receive PyUSD tokens in their wallet.");
        console.log("Borrower can now make payments to pay off the loan.");
        
        vm.stopBroadcast();
    }
}
