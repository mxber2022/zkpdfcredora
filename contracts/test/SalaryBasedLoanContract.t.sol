// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {SalaryBasedLoanContract} from "../src/SalaryBasedLoanContract.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract SalaryBasedLoanContractTest is Test {
    SalaryBasedLoanContract public loanContract;
    address public owner;
    address public borrower1;
    address public borrower2;
    address public mockVerifier;
    address public mockUsdToken;
    
    function setUp() public {
        owner = address(this);
        borrower1 = makeAddr("borrower1");
        borrower2 = makeAddr("borrower2");
        mockVerifier = makeAddr("mockVerifier");
        mockUsdToken = makeAddr("mockUsdToken");
        
        // Deploy with mock verifier and USD token for testing
        loanContract = new SalaryBasedLoanContract(
            mockVerifier,
            0x002e215f1951759e1af40cb26d038888636ec593419636bc39c747ec6e004e08,
            mockUsdToken
        );
        
        // Mock USD token balance and approval
        vm.mockCall(
            mockUsdToken,
            abi.encodeWithSignature("balanceOf(address)", address(loanContract)),
            abi.encode(1000 * 1e18) // $1,000 USD
        );
        vm.mockCall(
            mockUsdToken,
            abi.encodeWithSignature("transfer(address,uint256)"),
            abi.encode(true)
        );
        vm.mockCall(
            mockUsdToken,
            abi.encodeWithSignature("transferFrom(address,address,uint256)"),
            abi.encode(true)
        );
    }
    
    function testInitialState() public {
        assertEq(loanContract.owner(), owner);
        assertEq(loanContract.totalLoansIssued(), 0);
        assertEq(loanContract.totalActiveLoans(), 0);
        assertEq(loanContract.verifier(), mockVerifier);
        assertEq(address(loanContract.usdToken()), mockUsdToken);
    }
    
    function testSalaryRangeLimits() public {
        assertEq(loanContract.salaryRangeLimits("0-1000"), 100 * 1e18); // $100
        assertEq(loanContract.salaryRangeLimits("1000-2000"), 500 * 1e18); // $500
        assertEq(loanContract.salaryRangeLimits("2000-3000"), 1000 * 1e18); // $1,000
        assertEq(loanContract.salaryRangeLimits("3000-4000"), 2000 * 1e18); // $2,000
        assertEq(loanContract.salaryRangeLimits("4000-5000"), 3000 * 1e18); // $3,000
        assertEq(loanContract.salaryRangeLimits("5000-6000"), 5000 * 1e18); // $5,000
        assertEq(loanContract.salaryRangeLimits("6000-7000"), 8000 * 1e18); // $8,000
        assertEq(loanContract.salaryRangeLimits("7000-8000"), 12000 * 1e18); // $12,000
        assertEq(loanContract.salaryRangeLimits("8000-9000"), 15000 * 1e18); // $15,000
        assertEq(loanContract.salaryRangeLimits("9000-10000"), 20000 * 1e18); // $20,000
        assertEq(loanContract.salaryRangeLimits("10000+"), 50000 * 1e18); // $50,000
    }
    
    function testInterestRates() public {
        assertEq(loanContract.salaryRangeInterestRates("0-1000"), 2000); // 20% APR
        assertEq(loanContract.salaryRangeInterestRates("1000-2000"), 1500); // 15% APR
        assertEq(loanContract.salaryRangeInterestRates("2000-3000"), 1200); // 12% APR
        assertEq(loanContract.salaryRangeInterestRates("3000-4000"), 1000); // 10% APR
        assertEq(loanContract.salaryRangeInterestRates("4000-5000"), 800); // 8% APR
        assertEq(loanContract.salaryRangeInterestRates("5000-6000"), 600); // 6% APR
        assertEq(loanContract.salaryRangeInterestRates("6000-7000"), 500); // 5% APR
        assertEq(loanContract.salaryRangeInterestRates("7000-8000"), 400); // 4% APR
        assertEq(loanContract.salaryRangeInterestRates("8000-9000"), 300); // 3% APR
        assertEq(loanContract.salaryRangeInterestRates("9000-10000"), 250); // 2.5% APR
        assertEq(loanContract.salaryRangeInterestRates("10000+"), 200); // 2% APR
    }
    
    function testVerifySalaryProof() public {
        // Note: SP1 verifier call is commented out, so no mocking needed
        // vm.mockCall(
        //     mockVerifier,
        //     abi.encodeWithSignature("verifyProof(bytes32,bytes,bytes)"),
        //     abi.encode()
        // );
        
        bytes32 documentCommitment = keccak256("test_document");
        string memory salaryRange = "3000-4000";
        bool signatureValid = true;
        bytes32 publicKeyHash = keccak256("test_public_key");
        
        // Create mock public values
        bytes memory publicValues = abi.encode(salaryRange, signatureValid, documentCommitment, publicKeyHash);
        bytes memory proof = "mock_proof";
        
        // Verify salary proof
        (string memory returnedRange, bool returnedValid, bytes32 returnedCommitment, bytes32 returnedKeyHash) = 
            loanContract.verifySalaryProof(publicValues, proof);
        
        assertEq(returnedRange, salaryRange);
        assertEq(returnedValid, signatureValid);
        assertEq(returnedCommitment, documentCommitment);
        assertEq(returnedKeyHash, publicKeyHash);
        
        // Check that document is now verified
        assertTrue(loanContract.isDocumentVerified(documentCommitment));
        assertEq(loanContract.getDocumentSalaryRange(documentCommitment), salaryRange);
    }
    
    function testApplyForLoan() public {
        // First verify a salary document (no SP1 verifier mocking needed)
        // vm.mockCall(
        //     mockVerifier,
        //     abi.encodeWithSignature("verifyProof(bytes32,bytes,bytes)"),
        //     abi.encode()
        // );
        
        bytes32 documentCommitment = keccak256("test_document");
        string memory salaryRange = "3000-4000";
        bytes memory publicValues = abi.encode(salaryRange, true, documentCommitment, keccak256("test_key"));
        bytes memory proof = "mock_proof";
        
        loanContract.verifySalaryProof(publicValues, proof);
        
        // Now apply for loan
        vm.startPrank(borrower1);
        
        uint256 loanId = loanContract.applyForLoan(
            1000 * 1e18,            // $1,000 USD loan amount
            12,                     // 12 months term
            documentCommitment      // Document commitment
        );
        
        assertEq(loanId, 1);
        assertEq(loanContract.totalLoansIssued(), 0); // Not yet approved
        assertEq(loanContract.totalActiveLoans(), 0);
        
        // Check loan details
        SalaryBasedLoanContract.Loan memory loan = loanContract.getLoanDetails(loanId);
        assertEq(loan.borrower, borrower1);
        assertEq(loan.amount, 1000 * 1e18); // $1,000 USD
        assertEq(loan.termMonths, 12);
        assertEq(loan.salaryRange, "3000-4000");
        assertEq(loan.documentCommitment, documentCommitment);
        assertEq(loan.isActive, false);
        assertEq(loan.isPaidOff, false);
        
        vm.stopPrank();
    }
    
    function testApplyForLoanExceedsLimit() public {
        // First verify a salary document (no SP1 verifier mocking needed)
        // vm.mockCall(
        //     mockVerifier,
        //     abi.encodeWithSignature("verifyProof(bytes32,bytes,bytes)"),
        //     abi.encode()
        // );
        
        bytes32 documentCommitment = keccak256("test_document");
        string memory salaryRange = "2000-3000"; // 1 ETH limit
        bytes memory publicValues = abi.encode(salaryRange, true, documentCommitment, keccak256("test_key"));
        bytes memory proof = "mock_proof";
        
        loanContract.verifySalaryProof(publicValues, proof);
        
        // Mock sufficient USD balance for this test
        vm.mockCall(
            mockUsdToken,
            abi.encodeWithSignature("balanceOf(address)", address(loanContract)),
            abi.encode(10000 * 1e18) // $10,000 USD - sufficient for the test
        );
        
        // Try to apply for loan exceeding limit
        vm.startPrank(borrower1);
        vm.expectRevert("Loan amount exceeds salary-based limit");
        loanContract.applyForLoan(
            2000 * 1e18,            // $2,000 USD (exceeds $1,000 limit for 2000-3000)
            12,
            documentCommitment
        );
        vm.stopPrank();
    }
    
    function testApplyForLoanUnverifiedDocument() public {
        vm.startPrank(borrower1);
        
        // Try to apply with unverified document
        vm.expectRevert("Document not verified");
        loanContract.applyForLoan(
            1000 * 1e18,            // $1,000 USD
            12,
            keccak256("unverified_document")
        );
        
        vm.stopPrank();
    }
    
    function testApproveLoan() public {
        // First verify salary document and apply for loan
        vm.mockCall(
            mockVerifier,
            abi.encodeWithSignature("verifyProof(bytes32,bytes,bytes)"),
            abi.encode()
        );
        
        bytes32 documentCommitment = keccak256("test_document");
        string memory salaryRange = "3000-4000";
        bytes memory publicValues = abi.encode(salaryRange, true, documentCommitment, keccak256("test_key"));
        bytes memory proof = "mock_proof";
        
        loanContract.verifySalaryProof(publicValues, proof);
        
        vm.startPrank(borrower1);
        uint256 loanId = loanContract.applyForLoan(1000 * 1e18, 12, documentCommitment);
        vm.stopPrank();
        
        // Approve the loan
        loanContract.approveLoan(loanId);
        
        // Check loan is now active
        SalaryBasedLoanContract.Loan memory loan = loanContract.getLoanDetails(loanId);
        assertEq(loan.isActive, true);
        assertEq(loanContract.totalActiveLoans(), 1);
        assertEq(loanContract.totalLoansIssued(), 1);
        assertEq(loanContract.hasActiveLoan(borrower1), true);
        
        // Check borrower received USD funds (mocked)
        // Note: In real scenario, borrower would receive USD tokens
    }
    
    function testRejectLoan() public {
        // First verify salary document and apply for loan
        vm.mockCall(
            mockVerifier,
            abi.encodeWithSignature("verifyProof(bytes32,bytes,bytes)"),
            abi.encode()
        );
        
        bytes32 documentCommitment = keccak256("test_document");
        string memory salaryRange = "3000-4000";
        bytes memory publicValues = abi.encode(salaryRange, true, documentCommitment, keccak256("test_key"));
        bytes memory proof = "mock_proof";
        
        loanContract.verifySalaryProof(publicValues, proof);
        
        vm.startPrank(borrower1);
        uint256 loanId = loanContract.applyForLoan(1000 * 1e18, 12, documentCommitment);
        vm.stopPrank();
        
        // Reject the loan
        loanContract.rejectLoan(loanId, "Insufficient income");
        
        // Check loan is not active
        SalaryBasedLoanContract.Loan memory loan = loanContract.getLoanDetails(loanId);
        assertEq(loan.isActive, false);
        assertEq(loanContract.totalActiveLoans(), 0);
        assertEq(loanContract.totalLoansIssued(), 0);
    }
    
    function testMakePayment() public {
        // First verify salary document, apply and approve loan
        vm.mockCall(
            mockVerifier,
            abi.encodeWithSignature("verifyProof(bytes32,bytes,bytes)"),
            abi.encode()
        );
        
        bytes32 documentCommitment = keccak256("test_document");
        string memory salaryRange = "3000-4000";
        bytes memory publicValues = abi.encode(salaryRange, true, documentCommitment, keccak256("test_key"));
        bytes memory proof = "mock_proof";
        
        loanContract.verifySalaryProof(publicValues, proof);
        
        vm.startPrank(borrower1);
        uint256 loanId = loanContract.applyForLoan(1000 * 1e18, 12, documentCommitment);
        vm.stopPrank();
        
        loanContract.approveLoan(loanId);
        
        // Make a payment
        vm.startPrank(borrower1);
        loanContract.makePayment(loanId, 100 * 1e18); // $100 USD payment
        vm.stopPrank();
        
        // Check loan status
        SalaryBasedLoanContract.Loan memory loan = loanContract.getLoanDetails(loanId);
        assertTrue(loan.remainingBalance < loan.totalAmount);
        assertEq(loan.lastPaymentTime, block.timestamp);
    }
    
    function testPayOffLoan() public {
        // First verify salary document, apply and approve loan
        vm.mockCall(
            mockVerifier,
            abi.encodeWithSignature("verifyProof(bytes32,bytes,bytes)"),
            abi.encode()
        );
        
        bytes32 documentCommitment = keccak256("test_document");
        string memory salaryRange = "3000-4000";
        bytes memory publicValues = abi.encode(salaryRange, true, documentCommitment, keccak256("test_key"));
        bytes memory proof = "mock_proof";
        
        loanContract.verifySalaryProof(publicValues, proof);
        
        vm.startPrank(borrower1);
        uint256 loanId = loanContract.applyForLoan(1000 * 1e18, 12, documentCommitment);
        vm.stopPrank();
        
        loanContract.approveLoan(loanId);
        
        // Get loan details to calculate total amount
        SalaryBasedLoanContract.Loan memory loan = loanContract.getLoanDetails(loanId);
        uint256 totalAmount = loan.totalAmount;
        
        // Pay off the entire loan
        vm.startPrank(borrower1);
        loanContract.makePayment(loanId, totalAmount);
        vm.stopPrank();
        
        // Check loan is paid off
        loan = loanContract.getLoanDetails(loanId);
        assertEq(loan.remainingBalance, 0);
        assertEq(loan.isPaidOff, true);
        assertEq(loan.isActive, false);
        assertEq(loanContract.hasActiveLoan(borrower1), false);
        assertEq(loanContract.totalActiveLoans(), 0);
    }
    
    function testCalculateLoanPayment() public {
        // Test loan payment calculation
        (uint256 monthlyPayment, uint256 totalAmount) = loanContract.calculateLoanPayment(
            1000 * 1e18,    // $1,000 USD loan
            800,        // 8% APR (800 basis points)
            12          // 12 months
        );
        
        assertTrue(monthlyPayment > 0);
        assertTrue(totalAmount > 1000 * 1e18); // Should include interest
        assertEq(totalAmount, monthlyPayment * 12);
    }
    
    function testGetUserLoans() public {
        // First verify salary document
        vm.mockCall(
            mockVerifier,
            abi.encodeWithSignature("verifyProof(bytes32,bytes,bytes)"),
            abi.encode()
        );
        
        bytes32 documentCommitment = keccak256("test_document");
        string memory salaryRange = "3000-4000";
        bytes memory publicValues = abi.encode(salaryRange, true, documentCommitment, keccak256("test_key"));
        bytes memory proof = "mock_proof";
        
        loanContract.verifySalaryProof(publicValues, proof);
        
        // Apply for multiple loans
        vm.startPrank(borrower1);
        uint256 loanId1 = loanContract.applyForLoan(1000 * 1e18, 12, documentCommitment);
        uint256 loanId2 = loanContract.applyForLoan(500 * 1e18, 6, documentCommitment);
        vm.stopPrank();
        
        // Get user loans
        uint256[] memory userLoans = loanContract.getUserLoans(borrower1);
        assertEq(userLoans.length, 2);
        assertEq(userLoans[0], loanId1);
        assertEq(userLoans[1], loanId2);
    }
    
    function testContractStats() public {
        // First verify salary document, apply and approve loan
        vm.mockCall(
            mockVerifier,
            abi.encodeWithSignature("verifyProof(bytes32,bytes,bytes)"),
            abi.encode()
        );
        
        bytes32 documentCommitment = keccak256("test_document");
        string memory salaryRange = "3000-4000";
        bytes memory publicValues = abi.encode(salaryRange, true, documentCommitment, keccak256("test_key"));
        bytes memory proof = "mock_proof";
        
        loanContract.verifySalaryProof(publicValues, proof);
        
        vm.startPrank(borrower1);
        uint256 loanId = loanContract.applyForLoan(1000 * 1e18, 12, documentCommitment);
        vm.stopPrank();
        
        loanContract.approveLoan(loanId);
        
        // Update mock to reflect the loan amount being transferred out
        vm.mockCall(
            mockUsdToken,
            abi.encodeWithSignature("balanceOf(address)", address(loanContract)),
            abi.encode(999 * 1e18) // $999 USD remaining after $1 loan
        );
        
        // Check contract stats
        (uint256 totalLoansIssued, uint256 totalActiveLoans, uint256 contractBalance, uint256 nextLoanId) = 
            loanContract.getContractStats();
        
        assertEq(totalLoansIssued, 1);
        assertEq(totalActiveLoans, 1);
        assertEq(contractBalance, 999 * 1e18); // 1000 - 1 (loan amount in USD)
        assertEq(nextLoanId, 2);
    }
    
    function testUpdateSalaryRangeLimit() public {
        // Update salary range limit
        loanContract.updateSalaryRangeLimit("3000-4000", 5 ether);
        assertEq(loanContract.salaryRangeLimits("3000-4000"), 5 ether);
    }
    
    function testUpdateInterestRate() public {
        // Update interest rate
        loanContract.updateInterestRate("3000-4000", 600); // 6% APR
        assertEq(loanContract.salaryRangeInterestRates("3000-4000"), 600);
    }
    
    function testOnlyOwnerFunctions() public {
        vm.startPrank(borrower1);
        
        // Try to call owner-only functions
        vm.expectRevert("Only contract owner can call this function");
        loanContract.updateSalaryRangeLimit("3000-4000", 5 ether);
        
        vm.expectRevert("Only contract owner can call this function");
        loanContract.updateInterestRate("3000-4000", 600);
        
        vm.expectRevert("Only contract owner can call this function");
        loanContract.approveLoan(1);
        
        vm.stopPrank();
    }
}
