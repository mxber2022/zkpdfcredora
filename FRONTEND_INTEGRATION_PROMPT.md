# 🏦 Salary-Based Loan System - Frontend Integration Guide

## 📋 **System Overview**

You are building a **decentralized salary-based loan platform** that allows users to:
- Upload salary documents (PDFs)
- Generate zero-knowledge proofs of salary ranges
- Apply for loans based on verified salary ranges
- Make payments and track loan status

## 🔗 **Smart Contract Details**

### **Deployed Contracts (Horizon Testnet)**
- **Loan Contract**: `0x4e6AE06ed9812C007Ec45C6b152389924C405b64`
- **PyUSD Token**: `0x1A463De40d1a508574a0Bd668Fbd063a5f161933`
- **Network**: Horizon Testnet (Chain ID: 845320009)
- **RPC**: `https://horizen-rpc-testnet.appchain.base.org`

### **Contract ABI Requirements**
You'll need the ABIs for:
1. `SalaryBasedLoanContract.sol`
2. `PyUSDToken.sol` (ERC-20 standard)

## 🎯 **Core User Journey**

### **Step 1: Connect Wallet**
```javascript
// Connect to Horizon Testnet
const provider = new ethers.providers.JsonRpcProvider('https://horizen-rpc-testnet.appchain.base.org');
const signer = provider.getSigner();
```

### **Step 2: Upload Salary Document**
```javascript
// File upload component
const handleFileUpload = (file) => {
  if (file.type !== 'application/pdf') {
    throw new Error('Please upload a PDF file');
  }
  // Convert to bytes array for API
  const reader = new FileReader();
  reader.onload = (e) => {
    const pdfBytes = Array.from(new Uint8Array(e.target.result));
    // Send to proof generation API
  };
  reader.readAsArrayBuffer(file);
};
```

### **Step 3: Generate Salary Proof**
```javascript
// Call the proof generation API
const generateProof = async (pdfBytes) => {
  const response = await fetch('http://localhost:3002/prove', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ pdf_bytes: pdfBytes })
  });
  
  const proofData = await response.json();
  return {
    publicValues: proofData.public_values,
    proof: proofData.proof,
    salaryRange: extractSalaryRange(proofData.public_values)
  };
};
```

### **Step 4: Verify Document on Contract**
```javascript
// Verify salary document on blockchain
const verifySalaryDocument = async (publicValues, proof) => {
  const loanContract = new ethers.Contract(
    '0x4e6AE06ed9812C007Ec45C6b152389924C405b64',
    loanContractABI,
    signer
  );
  
  const tx = await loanContract.verifySalaryProof(publicValues, proof);
  await tx.wait();
  
  return tx.hash;
};
```

### **Step 5: Apply for Loan**
```javascript
// Apply for loan based on salary range
const applyForLoan = async (amount, termMonths, documentCommitment) => {
  const loanContract = new ethers.Contract(
    '0x4e6AE06ed9812C007Ec45C6b152389924C405b64',
    loanContractABI,
    signer
  );
  
  // Convert amount to PyUSD (6 decimals)
  const loanAmount = ethers.utils.parseUnits(amount.toString(), 6);
  
  const tx = await loanContract.applyForLoan(
    loanAmount,
    termMonths,
    documentCommitment
  );
  
  const receipt = await tx.wait();
  return receipt;
};
```

### **Step 6: Check Loan Status**
```javascript
// Get user's loans
const getUserLoans = async (userAddress) => {
  const loanContract = new ethers.Contract(
    '0x4e6AE06ed9812C007Ec45C6b152389924C405b64',
    loanContractABI,
    provider
  );
  
  const loanIds = await loanContract.getUserLoans(userAddress);
  const loans = [];
  
  for (const loanId of loanIds) {
    const loan = await loanContract.getLoanDetails(loanId);
    loans.push({
      id: loanId.toString(),
      amount: ethers.utils.formatUnits(loan.amount, 6),
      termMonths: loan.termMonths.toString(),
      isActive: loan.isActive,
      isPaidOff: loan.isPaidOff,
      salaryRange: loan.salaryRange,
      remainingBalance: ethers.utils.formatUnits(loan.remainingBalance, 6)
    });
  }
  
  return loans;
};
```

## 💰 **Loan Limits & Interest Rates**

### **Salary Range Limits (USD)**
```javascript
const SALARY_LIMITS = {
  "0-1000": { maxLoan: 100, interestRate: 20 },
  "1000-2000": { maxLoan: 500, interestRate: 15 },
  "2000-3000": { maxLoan: 1000, interestRate: 12 },
  "3000-4000": { maxLoan: 2000, interestRate: 10 },
  "4000-5000": { maxLoan: 3000, interestRate: 8 },
  "5000-6000": { maxLoan: 5000, interestRate: 6 },
  "6000-7000": { maxLoan: 8000, interestRate: 5 },
  "7000-8000": { maxLoan: 12000, interestRate: 4 },
  "8000-9000": { maxLoan: 15000, interestRate: 3 },
  "9000-10000": { maxLoan: 20000, interestRate: 2.5 },
  "10000+": { maxLoan: 50000, interestRate: 2 }
};
```

## 🎨 **UI Components Needed**

### **1. Wallet Connection**
- Connect to Horizon Testnet
- Display wallet address and balance
- Switch network if needed

### **2. Document Upload**
- PDF file upload with drag & drop
- File validation (PDF only)
- Upload progress indicator

### **3. Proof Generation**
- Loading spinner during proof generation
- Error handling for failed proofs
- Success confirmation

### **4. Loan Application Form**
- Salary range display (from proof)
- Loan amount input (with max limit validation)
- Term selection (1-60 months)
- Interest rate display
- Monthly payment calculation

### **5. Loan Dashboard**
- Active loans list
- Payment history
- Loan status (pending, approved, active, paid off)
- Payment due dates
- Remaining balance

### **6. Payment Interface**
- Payment amount input
- PyUSD token approval
- Payment confirmation
- Transaction status

## 🔧 **Technical Requirements**

### **Dependencies**
```json
{
  "ethers": "^5.7.2",
  "web3": "^1.8.0",
  "wagmi": "^1.4.0",
  "rainbowkit": "^0.8.0",
  "@tanstack/react-query": "^4.0.0"
}
```

### **Environment Variables**
```env
NEXT_PUBLIC_LOAN_CONTRACT_ADDRESS=0x4e6AE06ed9812C007Ec45C6b152389924C405b64
NEXT_PUBLIC_PYUSD_TOKEN_ADDRESS=0x1A463De40d1a508574a0Bd668Fbd063a5f161933
NEXT_PUBLIC_HORIZON_RPC=https://horizen-rpc-testnet.appchain.base.org
NEXT_PUBLIC_PROOF_API_URL=http://localhost:3002
```

### **Network Configuration**
```javascript
const horizonTestnet = {
  chainId: 845320009,
  name: 'Horizon Testnet',
  rpcUrls: ['https://horizen-rpc-testnet.appchain.base.org'],
  blockExplorerUrls: ['https://horizen-explorer-testnet.appchain.base.org/'],
  nativeCurrency: {
    name: 'ETH',
    symbol: 'ETH',
    decimals: 18,
  },
};
```

## 🚀 **Implementation Steps**

### **Phase 1: Basic Setup**
1. Set up wallet connection (MetaMask/RainbowKit)
2. Configure Horizon Testnet
3. Create basic routing and layout

### **Phase 2: Document Processing**
1. Implement PDF upload
2. Integrate proof generation API
3. Handle proof generation errors

### **Phase 3: Smart Contract Integration**
1. Connect to deployed contracts
2. Implement document verification
3. Build loan application flow

### **Phase 4: Loan Management**
1. Display user loans
2. Implement payment functionality
3. Add loan status tracking

### **Phase 5: Advanced Features**
1. Loan history and analytics
2. Payment scheduling
3. Notifications and alerts

## 🎯 **Key Features to Implement**

### **User Dashboard**
- Loan application status
- Active loans overview
- Payment history
- Document verification status

### **Loan Application Flow**
1. Upload salary document
2. Generate and verify proof
3. Select loan amount and term
4. Review terms and conditions
5. Submit application
6. Wait for approval

### **Payment System**
- PyUSD token approval
- Payment amount calculation
- Transaction confirmation
- Payment history tracking

## 🔒 **Security Considerations**

- Validate all user inputs
- Handle contract call failures gracefully
- Implement proper error messages
- Secure private key management
- Validate proof data before contract calls

## 📱 **Responsive Design**

- Mobile-first approach
- Touch-friendly interfaces
- Optimized for wallet connections
- Clear transaction status indicators

## 🎨 **UI/UX Guidelines**

- Clean, professional design
- Clear loan terms display
- Intuitive navigation
- Progress indicators for long operations
- Success/error feedback
- Loading states for all async operations

---

## 🚀 **Ready to Build!**

This system provides a complete decentralized loan platform where users can:
- Prove their salary without revealing exact amounts
- Apply for loans based on salary ranges
- Make payments in PyUSD tokens
- Track loan status and history

The smart contracts are deployed and ready for integration. Focus on creating a smooth user experience for the loan application and management process.
