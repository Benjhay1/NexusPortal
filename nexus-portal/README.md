# NexusPortal Framework

A decentralized cross-chain interoperability bridge smart contract built on Stacks blockchain using Clarity language. NexusPortal Framework enables secure asset transfers and message passing between Stacks and external blockchain networks through multi-signature validation and automated relay mechanisms.

## 🌉 Overview

NexusPortal Framework solves the critical challenge of blockchain interoperability by providing a secure, trustless bridge for cross-chain asset transfers. The framework supports multiple blockchain networks and uses a decentralized validator network to ensure transfer security and reliability.

## ⚡ Features

- **Multi-Chain Support**: Bridge assets between Stacks, Ethereum, Bitcoin, and Polygon
- **Validator Network**: Decentralized multi-signature validation system
- **Bidirectional Transfers**: Support for both outbound and inbound asset movements
- **Security First**: Multi-layer validation with configurable confirmation thresholds
- **Automated Processing**: Smart contract automation with manual oversight capabilities
- **Fee Management**: Built-in bridge fees and transfer limits for sustainability
- **Emergency Controls**: Admin pause functionality and validator management
- **Comprehensive Tracking**: Complete audit trail for all cross-chain transfers

## 📁 Project Structure

```
nexus-portal/
├── contracts/
│   └── bridge-gateway.clar            # Main interoperability bridge contract
├── tests/
│   ├── bridge-gateway_test.ts         # Comprehensive contract test suite
│   ├── integration_test.ts            # Cross-chain integration tests
│   └── validator_test.ts              # Validator network tests
├── scripts/
│   ├── deploy.js                      # Deployment automation script
│   ├── validator-manager.js           # Validator management utilities
│   ├── transfer-monitor.js            # Transfer monitoring service
│   └── network-config.js              # Network configuration management
├── relayers/
│   ├── ethereum-relayer.js            # Ethereum network relayer
│   ├── bitcoin-relayer.js             # Bitcoin network relayer
│   └── polygon-relayer.js             # Polygon network relayer
├── settings/
│   ├── Devnet.toml                    # Development network configuration
│   ├── Testnet.toml                   # Testnet configuration
│   └── Mainnet.toml                   # Mainnet configuration
├── docs/
│   ├── API.md                         # Contract API documentation
│   ├── VALIDATOR_GUIDE.md             # Validator setup and operation guide
│   ├── INTEGRATION.md                 # Integration guide for developers
│   └── SECURITY.md                    # Security model and best practices
├── Clarinet.toml                      # Project configuration
├── README.md                          # This file
└── .gitignore                         # Git ignore rules
```

## 🔧 Smart Contract Details

### Contract Name: `bridge-gateway`

### Supported Networks

| Network | Network ID | Status | Transfer Limit |
|---------|------------|--------|----------------|
| Ethereum | 1 | ✅ Active | 100,000 STX |
| Bitcoin | 2 | ✅ Active | 100,000 STX |
| Polygon | 3 | 🔄 Coming Soon | 100,000 STX |

### Core Functions

#### Public Functions

**`initiate-transfer`**
- Start cross-chain asset transfer with automatic asset locking
- Validates recipient format and enforces transfer limits
- Parameters: `amount` (uint), `recipient` (string-ascii 64), `target-network` (uint)
- Returns: Transfer ID for tracking

**`validate-transfer`**
- Validator confirms cross-chain transfer completion
- Records signature and increments confirmation count
- Parameters: `transfer-id` (uint), `signature-hash` (string-ascii 128), `target-tx-hash` (string-ascii 64)
- Requires: Active validator status for target network

**`complete-transfer`**
- Finalize transfer after reaching confirmation threshold
- Marks transfer as processed and completes cross-chain operation
- Parameters: `transfer-id` (uint)
- Requires: Minimum validator confirmations

**`process-inbound-transfer`**
- Handle incoming transfers from external networks
- Automatically transfers assets to recipient on Stacks
- Parameters: `amount` (uint), `recipient` (principal), `source-network` (uint), `source-tx-hash` (string-ascii 64)

**`add-validator`** (Admin Only)
- Add authorized validator for specific network
- Parameters: `validator` (principal), `network` (uint)

**`set-bridge-status`** (Admin Only)
- Pause/unpause bridge operations for maintenance or emergencies
- Parameters: `paused` (bool)

#### Read-Only Functions

**`get-transfer`**
- Retrieve complete transfer information and status
- Parameters: `transfer-id` (uint)
- Returns: Transfer details including confirmations and processing status

**`get-validator`**
- Get validator information for specific network
- Parameters: `validator` (principal), `network` (uint)
- Returns: Validator status, reputation, and validation count

**`is-transfer-confirmed`**
- Check if transfer has sufficient confirmations
- Parameters: `transfer-id` (uint)
- Returns: Boolean confirmation status

**`get-bridge-stats`**
- Get comprehensive bridge statistics and metrics
- Returns: Total transfers, volume, status, and contract balance

### Data Maps

**`bridge-transfers`**
- Complete transfer records with full audit trail
- Key: `{ transfer-id: uint }`
- Value: Sender, recipient, amounts, confirmations, timestamps, processing status

**`network-validators`**
- Validator registry with network-specific permissions
- Key: `{ validator: principal, network: uint }`
- Value: Active status, reputation score, validation statistics

**`transfer-signatures`**
- Individual validator signatures for transfers
- Key: `{ transfer-id: uint, validator: principal }`
- Value: Signature hash and timestamp

**`network-config`**
- Network-specific configuration and limits
- Key: `{ network: uint }`
- Value: Enabled status, validator requirements, transfer limits, fee rates

**`locked-assets`**
- Asset locking records for pending transfers
- Key: `{ user: principal, network: uint }`
- Value: Locked amounts and unlock conditions

## 🔒 Security Model

### Multi-Layer Validation
- **Validator Threshold**: Minimum 3 validator confirmations required
- **Signature Verification**: Cryptographic proof of transfer completion
- **Asset Locking**: Funds locked until transfer completion or timeout
- **Network Validation**: Only authorized networks supported

### Risk Mitigation
- **Transfer Limits**: Maximum transfer amounts to limit exposure
- **Emergency Pause**: Admin can halt operations if issues detected
- **Validator Reputation**: Track validator performance and reliability
- **Timeout Mechanisms**: Automatic unlock for failed transfers

### Access Controls
- **Admin Functions**: Limited to contract deployer
- **Validator Permissions**: Network-specific authorization
- **User Validation**: Input sanitization and format checking

## 💰 Economic Model

### Fee Structure
- **Bridge Fee**: 0.1 STX per transfer
- **Network Fees**: Variable based on target network
- **Validator Incentives**: Fee distribution to active validators
- **Treasury Management**: Accumulated fees for bridge maintenance

### Transfer Limits
- **Maximum Transfer**: 100,000 STX per transaction
- **Daily Limits**: Network-specific daily transfer caps
- **Emergency Limits**: Reduced limits during high-risk periods

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js 16+ and npm/yarn
- Stacks wallet with STX tokens
- Understanding of cross-chain concepts

### Installation

1. Clone the repository:
```bash
git clone https://github.com/your-org/nexus-portal
cd nexus-portal
```

2. Install dependencies:
```bash
clarinet install
npm install
```

3. Run tests:
```bash
clarinet test
```

4. Check contract syntax:
```bash
clarinet check
```

### Quick Start Guide

#### 1. Initialize Bridge Transfer
```bash
clarinet console
>> (contract-call? .bridge-gateway initiate-transfer u1000000 "0x742..." u1)
```

#### 2. Monitor Transfer Status
```bash
>> (contract-call? .bridge-gateway get-transfer u1)
```

#### 3. Complete Transfer (after confirmations)
```bash
>> (contract-call? .bridge-gateway complete-transfer u1)
```

### Running Relayers

Start network-specific relayers for automated monitoring:

```bash
# Ethereum relayer
npm run relayer:ethereum

# Bitcoin relayer  
npm run relayer:bitcoin

# All relayers
npm run relayers:start
```

### Deployment

#### Devnet
```bash
npm run deploy:devnet
```

#### Testnet
```bash
npm run deploy:testnet
npm run setup:validators:testnet
```

#### Mainnet
```bash
npm run deploy:mainnet
npm run setup:validators:mainnet
```

## 🧪 Testing

### Contract Testing
```bash
# Run all contract tests
clarinet test

# Run specific test suites
clarinet test tests/bridge-gateway_test.ts
clarinet test tests/validator_test.ts

# Integration testing
npm run test:integration

# Performance testing
npm run test:performance
```

### Cross-Chain Testing
```bash
# Test Ethereum bridge
npm run test:ethereum-bridge

# Test Bitcoin bridge
npm run test:bitcoin-bridge

# End-to-end testing
npm run test:e2e
```

## 📝 Usage Examples

### Basic Bridge Transfer Workflow

```clarity
;; 1. Initiate transfer to Ethereum
(contract-call? .bridge-gateway initiate-transfer 
  u5000000     ;; 5 STX
  "0x742d35Cc6541C8C23f8C1B3A72b6d4b3fC7E36E8" 
  u1)          ;; Ethereum network

;; 2. Check transfer status
(contract-call? .bridge-gateway get-transfer u1)

;; 3. Validator confirms (called by validator)
(contract-call? .bridge-gateway validate-transfer 
  u1 
  "signature123..." 
  "0xabc123...")

;; 4. Complete transfer after confirmations
(contract-call? .bridge-gateway complete-transfer u1)
```

### Validator Operations

```clarity
;; Add validator (admin only)
(contract-call? .bridge-gateway add-validator 'SP1ABC... u1)

;; Check validator status
(contract-call? .bridge-gateway get-validator 'SP1ABC... u1)

;; Validate transfer (validator only)
(contract-call? .bridge-gateway validate-transfer u1 "sig..." "hash...")
```

### Bridge Administration

```clarity
;; Pause bridge operations
(contract-call? .bridge-gateway set-bridge-status true)

;; Check bridge statistics
(contract-call? .bridge-gateway get-bridge-stats)
```

## 🎯 Use Cases

### DeFi Applications
- **Cross-Chain Yield Farming**: Access yield opportunities across networks
- **Liquidity Provision**: Provide liquidity on multiple DEXs simultaneously
- **Arbitrage Trading**: Exploit price differences between networks
- **Portfolio Diversification**: Spread assets across multiple chains

### Business Solutions
- **Payment Processing**: Accept payments on multiple networks
- **Treasury Management**: Manage corporate treasuries across chains
- **Supply Chain Finance**: Track assets across network boundaries
- **Remittances**: Low-cost cross-border transfers

### Developer Tools
- **dApp Integration**: Build multi-chain applications
- **Wallet Integration**: Support multiple network assets
- **Exchange Integration**: Enable cross-chain trading
- **Analytics Platforms**: Track cross-chain asset flows

## 🤝 Contributing

### Development Process
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/bridge-enhancement`)
3. Implement changes with comprehensive tests
4. Ensure all tests pass (`clarinet test && npm test`)
5. Submit pull request with detailed description

### Validator Network
Join the validator network to help secure cross-chain transfers:

1. Review [Validator Guide](docs/VALIDATOR_GUIDE.md)
2. Set up validator infrastructure
3. Apply for validator status
4. Stake required collateral
5. Begin validating transfers

### Bug Bounty Program
We offer rewards for security vulnerabilities:
- **Critical**: $10,000 - $50,000
- **High**: $5,000 - $10,000  
- **Medium**: $1,000 - $5,000
- **Low**: $100 - $1,000

## 📊 Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | ERR-NOT-AUTHORIZED | Unauthorized access or invalid permissions |
| 101 | ERR-INVALID-NETWORK | Unsupported or disabled network |
| 102 | ERR-INSUFFICIENT-BALANCE | Insufficient STX balance for transfer |
| 103 | ERR-TRANSFER-ALREADY-PROCESSED | Transfer already completed |
| 104 | ERR-INVALID-SIGNATURE-COUNT | Insufficient validator confirmations |
| 105 | ERR-TRANSFER-NOT-FOUND | Transfer ID not found |
| 106 | ERR-BRIDGE-PAUSED | Bridge operations are paused |

## 🗺️ Roadmap

### Phase 1: Core Bridge (Q1 2024) ✅
- Multi-signature validation system
- Ethereum and Bitcoin support
- Basic transfer functionality
- Security audit completion

### Phase 2: Enhanced Features (Q2 2024) 🚧
- Polygon network integration
- Advanced validator incentives
- Automated relayer network
- Mobile SDK development

### Phase 3: Ecosystem Integration (Q3 2024) 📋
- DeFi protocol integrations
- Wallet partnerships
- Exchange listings
- Developer tooling

### Phase 4: Advanced Capabilities (Q4 2024) 🌟
- Cross-chain smart contract calls
- NFT bridge support
- Institutional features
- Governance token launch

## 🔮 Future Enhancements

- **Cross-Chain Smart Contracts**: Execute contracts across networks
- **NFT Bridge**: Transfer NFTs between supported networks  
- **Atomic Swaps**: Direct peer-to-peer cross-chain swaps
- **Layer 2 Integration**: Support for Lightning Network and L2 solutions
- **Governance System**: Decentralized bridge parameter management
- **Insurance Fund**: Protect users against bridge failures

## ⚖️ Legal & Compliance

**Important**: Cross-chain bridges involve complex regulatory considerations. Users are responsible for compliance with applicable laws in their jurisdiction. The bridge may be subject to regulatory restrictions in certain regions.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Stacks Foundation for blockchain infrastructure
- Clarity language documentation and community
- Cross-chain bridge research and security communities
- Validator network operators and contributors
- Open-source blockchain interoperability projects

## 📞 Support

- **Documentation**: [Comprehensive Docs](docs/)
- **Validator Guide**: [Setup Instructions](docs/VALIDATOR_GUIDE.md)
- **Integration Help**: [Developer Resources](docs/INTEGRATION.md)
- **Security**: [Security Model](docs/SECURITY.md)
- **Community**: [Discord Server](https://discord.gg/nexus-portal)
- **Issues**: Create an issue on GitHub
- **Professional**: bridge-support@nexusportal.io

## 🚨 Security Notices

- **Beta Software**: This bridge is in active development
- **Security Audits**: Regular third-party security audits conducted
- **Bug Bounty**: Active bug bounty program for security issues
- **Risk Warning**: Cross-chain bridges carry inherent risks
- **Insurance**: Consider using bridge insurance for large transfers