# 🚀 Horizon Testnet Deployment Guide

## 📋 Overview

This guide will help you deploy the Salary-Based Loan Contract and Mock USD Token on Horizon Testnet.

## 🔧 Prerequisites

1. **Foundry installed** (forge, cast, anvil)
2. **Private key** for Horizon Testnet
3. **Horizon Testnet ETH** for gas fees
4. **Environment variables** set up

## 🌐 Horizon Testnet Configuration

```javascript
const horizonTestnet = defineChain({
  id: 845320009,
  name: 'horizonTestnet',
  network: 'horizonTestnet',
  nativeCurrency: {
    decimals: 18,
    name: 'ETH',
    symbol: 'ETH'
  },
  rpcUrls: {
    default: {
      http: ['https://horizen-rpc-testnet.appchain.base.org'],
    }
  },
  blockExplorers: {
    default: {name: 'Explorer', url: 'https://horizen-explorer-testnet.appchain.base.org/'}
  }
});
```

## 🔑 Environment Setup

Create a `.env` file in the contracts directory:

```bash
# Horizon Testnet
HORIZON_PRIVATE_KEY=your_private_key_here
HORIZON_RPC_URL=https://horizen-rpc-testnet.appchain.base.org
HORIZON_ETHERSCAN_API_KEY=your_etherscan_api_key_here

# Optional: Sepolia for reference
SEPOLIA_PRIVATE_KEY=your_sepolia_private_key_here
SEPOLIA_RPC_URL=https://ethereum-sepolia.publicnode.com
SEPOLIA_ETHERSCAN_API_KEY=your_sepolia_etherscan_api_key_here
```

## 🚀 Deployment Steps

### Step 1: Deploy Mock USD Token

```bash
cd contracts

# Deploy Mock USD Token
forge script script/DeployMockUSDToken.s.sol:DeployMockUSDToken \
  --rpc-url horizon_testnet \
  --broadcast \
  --verify \
  --etherscan-api-key $HORIZON_ETHERSCAN_API_KEY
```

### Step 2: Deploy Salary-Based Loan Contract

```bash
# Deploy Salary-Based Loan Contract with Mock USD Token
forge script script/DeploySalaryBasedLoanHorizon.s.sol:DeploySalaryBasedLoanHorizon \
  --rpc-url horizon_testnet \
  --broadcast \
  --verify \
  --etherscan-api-key $HORIZON_ETHERSCAN_API_KEY
```

### Step 3: Verify Deployment

```bash
# Check contract deployment
cast call <CONTRACT_ADDRESS> "name()" --rpc-url horizon_testnet

# Check contract balance
cast call <LOAN_CONTRACT_ADDRESS> "getContractStats()" --rpc-url horizon_testnet
```

## 📊 Contract Functions

### Mock USD Token Functions

```solidity
// Mint tokens
mockUSD.mint(address, amount);

// Airdrop to multiple addresses
address[] memory recipients = [addr1, addr2, addr3];
uint256[] memory amounts = [100e18, 200e18, 300e18];
mockUSD.airdrop(recipients, amounts);

// Transfer tokens
mockUSD.transfer(address, amount);

// Approve spending
mockUSD.approve(spender, amount);
```

### Salary-Based Loan Contract Functions

```solidity
// Verify salary document
loanContract.verifySalaryProof(publicValues, proof);

// Apply for loan
uint256 loanId = loanContract.applyForLoan(amount, termMonths, documentCommitment);

// Approve loan (owner only)
loanContract.approveLoan(loanId);

// Make payment
loanContract.makePayment(loanId, paymentAmount);

// Check loan status
Loan memory loan = loanContract.getLoanDetails(loanId);
bool isApproved = loan.isActive;
```

## 💰 Loan Limits by Salary Range

| Salary Range | Max Loan | Interest Rate |
|---------------|----------|---------------|
| 0-1000 | $100 | 20% APR |
| 1000-2000 | $500 | 15% APR |
| 2000-3000 | $1,000 | 12% APR |
| 3000-4000 | $2,000 | 10% APR |
| 4000-5000 | $3,000 | 8% APR |
| 5000-6000 | $5,000 | 6% APR |
| 6000-7000 | $8,000 | 5% APR |
| 7000-8000 | $12,000 | 4% APR |
| 8000-9000 | $15,000 | 3% APR |
| 9000-10000 | $20,000 | 2.5% APR |
| 10000+ | $50,000 | 2% APR |

## 🔍 Testing the Deployment

### 1. Check Contract Status

```bash
# Get contract statistics
cast call <LOAN_CONTRACT_ADDRESS> "getContractStats()" --rpc-url horizon_testnet

# Check USD token balance
cast call <USD_TOKEN_ADDRESS> "balanceOf(address)" <LOAN_CONTRACT_ADDRESS> --rpc-url horizon_testnet
```

### 2. Test Loan Application

```solidity
// 1. Verify salary document
bytes memory publicValues = abi.encode("3000-4000", true, documentCommitment, publicKeyHash);
bytes memory proof = "your_salary_proof_data";
loanContract.verifySalaryProof(publicValues, proof);

// 2. Apply for loan
uint256 loanId = loanContract.applyForLoan(
    2000 * 1e18,              // $2,000 USD loan
    12,                       // 12 months term
    documentCommitment        // From step 1
);

// 3. Check loan status
Loan memory loan = loanContract.getLoanDetails(loanId);
bool isApproved = loan.isActive;
```

## 🛠️ Troubleshooting

### Common Issues

1. **Insufficient Gas**: Increase gas limit
2. **RPC Connection**: Check Horizon Testnet RPC URL
3. **Private Key**: Ensure correct private key format
4. **Verification**: Check Etherscan API key

### Debug Commands

```bash
# Check account balance
cast balance <YOUR_ADDRESS> --rpc-url horizon_testnet

# Check transaction status
cast tx <TX_HASH> --rpc-url horizon_testnet

# Check contract code
cast code <CONTRACT_ADDRESS> --rpc-url horizon_testnet
```

## 📱 Integration

### Frontend Integration

```javascript
// Contract addresses (replace with actual deployed addresses)
const LOAN_CONTRACT_ADDRESS = "0x...";
const USD_TOKEN_ADDRESS = "0x...";

// Contract ABI (import from artifacts)
const loanContractABI = [...];
const usdTokenABI = [...];

// Initialize contracts
const loanContract = new ethers.Contract(LOAN_CONTRACT_ADDRESS, loanContractABI, signer);
const usdToken = new ethers.Contract(USD_TOKEN_ADDRESS, usdTokenABI, signer);
```

### Example Usage

```javascript
// Apply for loan
const loanId = await loanContract.applyForLoan(
    ethers.parseEther("2000"),  // $2,000 USD
    12,                         // 12 months
    documentCommitment
);

// Check loan status
const loan = await loanContract.getLoanDetails(loanId);
const isApproved = loan.isActive;
```

## 🔗 Useful Links

- **Horizon Testnet Explorer**: https://horizen-explorer-testnet.appchain.base.org/
- **Horizon Testnet RPC**: https://horizen-rpc-testnet.appchain.base.org
- **Chain ID**: 845320009
- **Native Token**: ETH
- **Block Time**: ~2 seconds

## 📞 Support

If you encounter any issues:

1. Check the Horizon Testnet explorer for transaction status
2. Verify your private key and RPC URL
3. Ensure you have sufficient ETH for gas fees
4. Check contract deployment logs for errors

## 🎯 Next Steps

After successful deployment:

1. **Fund the contract** with additional USD tokens if needed
2. **Test loan applications** with sample data
3. **Integrate with frontend** for user interface
4. **Monitor loan performance** and adjust parameters
5. **Scale to mainnet** when ready

Happy deploying! 🚀
