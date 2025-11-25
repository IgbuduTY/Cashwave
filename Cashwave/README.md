# Cashwave

**Digital payment flow management on Stacks blockchain**

Cashwave is a decentralized payment protocol that enables efficient claim submission, processing, and tracking using Bitcoin-backed smart contracts. Submit payment claims, process settlements, and maintain transparent financial flows—all secured by the Stacks blockchain.

## 🚀 Features

- **Submit Claims**: Create payment claims with amounts, labels, and expiry dates
- **Bitcoin Security**: Built on Stacks Layer 2 with Bitcoin's security foundation
- **Instant Processing**: Fast claim settlement with smart contract automation
- **Contributor Assignment**: Optional contributor specification for targeted claims
- **Claim Tracking**: Monitor open, processed, and withdrawn claims in real-time
- **Expiry Management**: Automatic enforcement with extension capabilities
- **Withdraw Support**: Holders can withdraw outstanding claims as needed

## 📋 Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development toolkit
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for blockchain operations

## 🛠️ Installation

```bash
# Clone the repository
git clone https://github.com/IgbuduTY/cashwave.git
cd cashwave

# Verify Clarinet installation
clarinet --version
```

## 🧪 Testing

```bash
# Run test suite
clarinet test

# Validate contract syntax
clarinet check

# Launch interactive console
clarinet console
```

## 📝 Smart Contract Functions

### Public Functions

#### `submit-claim`
Submit a new payment claim with specified parameters.

```clarity
(contract-call? .cashwave submit-claim 
  u9000000  ;; sum in microSTX (9 STX = 9,000,000 microSTX)
  "Refund request - Transaction #7890"  ;; label
  u3500  ;; expiry (block height)
  (some 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM))  ;; optional contributor
```

#### `process-claim`
Process an open claim by transferring STX to the holder.

```clarity
(contract-call? .cashwave process-claim u1)  ;; claim-id
```

#### `withdraw-claim`
Withdraw an open claim (holder only).

```clarity
(contract-call? .cashwave withdraw-claim u1)  ;; claim-id
```

#### `extend-expiry`
Extend the expiry date of an open claim (holder only).

```clarity
(contract-call? .cashwave extend-expiry u1 u4000)  ;; claim-id, new-expiry
```

### Read-Only Functions

#### `query-claim`
Retrieve complete claim information by ID.

```clarity
(contract-call? .cashwave query-claim u1)
```

#### `is-processed`
Check processing status of a claim.

```clarity
(contract-call? .cashwave is-processed u1)
```

#### `is-elapsed`
Verify if a claim has exceeded its expiry date.

```clarity
(contract-call? .cashwave is-elapsed u1)
```

## 🏗️ Architecture

Cashwave is structured around three core layers:

1. **Smart Contract Core** (`cashwave.clar`) - On-chain claim logic and state management
2. **Web Dashboard** (Coming Soon) - User-friendly interface for claim management
3. **Backend Platform** (Coming Soon) - Notification engine and analytics system

### Data Model

Each payment claim contains:
- Holder address (principal)
- Optional contributor address (principal)
- Sum in microSTX (uint)
- Claim label (string)
- Status (open/processed/withdrawn)
- Initialization timestamp
- Expiry date
- Processing details (timestamp, processor)

## 🌐 Deployment

### Testnet Deployment

```bash
# Generate testnet deployment configuration
clarinet deployments generate --testnet

# Deploy to testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

```bash
# Generate mainnet deployment configuration
clarinet deployments generate --mainnet

# Deploy to mainnet (ensure sufficient STX balance)
clarinet deployments apply --mainnet
```

## 💡 Use Cases

- **Refund Management**: Process customer refund claims efficiently
- **Expense Reimbursement**: Submit and track business expense claims
- **Insurance Claims**: Handle insurance payment claims on-chain
- **Reward Distribution**: Manage promotional reward claims
- **Vendor Payments**: Process supplier payment claims
- **Rebate Programs**: Automate rebate claim handling
- **Commission Payments**: Distribute affiliate commissions
- **Grant Disbursements**: Manage grant payment claims

## 🔐 Security

- Smart contract automation eliminates payment intermediaries
- Atomic STX transfers ensure secure fund movement
- Authorization controls restrict claim modifications
- Expiry enforcement prevents processing of outdated claims
- Immutable blockchain audit trail for all transactions
- Non-custodial architecture—direct peer-to-peer transfers

## 🗺️ Roadmap

- [x] Core smart contract implementation
- [ ] Modern web dashboard for claim management
- [ ] Real-time notifications for claim events
- [ ] Document attachment support
- [ ] Multi-currency display and conversion
- [ ] sBTC integration for native Bitcoin payments
- [ ] Mobile applications (iOS and Android)
- [ ] API for enterprise system integrations
- [ ] Bulk claim submission
- [ ] Advanced analytics and reporting dashboard
- [ ] Automated claim approval workflows
- [ ] Partial payment support
- [ ] Multi-signature claim processing
- [ ] Claim dispute resolution mechanism
