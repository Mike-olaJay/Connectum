# Connectum DAO - Community Mesh Network Smart Contract

A decentralized autonomous organization (DAO) smart contract for managing a community-owned internet mesh network on the Stacks blockchain. This contract handles node registration, member subscriptions, and revenue distribution to node operators based on their network uptime contributions.

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Architecture](#architecture)
- [Installation](#installation)
- [Usage](#usage)
- [API Reference](#api-reference)
- [Security Considerations](#security-considerations)
- [Contributing](#contributing)
- [License](#license)

## 🌐 Overview

Connectum DAO enables the creation and management of a decentralized mesh network where:
- Node operators register their network infrastructure
- Users subscribe to network services with STX payments
- Revenue is distributed proportionally to node operators based on uptime
- The network is governed by transparent smart contract rules

## ✨ Features

### Core Functionality
- **Node Management**: Register, activate, and deactivate mesh network nodes
- **Subscription System**: Users can subscribe to network services for defined cycles
- **Reward Distribution**: Automatic revenue sharing based on node uptime performance
- **Treasury Management**: Configurable treasury fees and addresses
- **Cycle Management**: Admin-controlled billing and reward cycles

### Security Features
- Input validation for all user interactions
- Bounds checking to prevent overflow attacks
- Zero-address protection
- Owner-only administrative functions
- Comprehensive error handling

### Optimization Features
- Gas-efficient state management
- Active node counting for performance
- Basis points system for precise fee calculations
- Minimal storage footprint

## 🏗️ Architecture

### Data Structures

#### Nodes Map
```clarity
{
  owner: principal,
  location: (string-ascii 128),
  is-active: bool,
  uptime-points: uint
}
```

#### Members Map
```clarity
{
  is-active: bool,
  subscription-paid-until-cycle: uint
}
```

### Key Variables
- `current-cycle`: Current billing/reward cycle
- `subscription-fee-ustx`: Cost to subscribe (default: 5 STX)
- `revenue-pool-ustx`: Accumulated subscription fees for distribution
- `treasury-address`: Address receiving treasury fees (10%)

## 🚀 Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) v0.31.1 or later
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/overview)

### Setup

1. **Clone the repository**
```bash
git clone https://github.com/your-org/connectum-dao
cd connectum-dao
```

2. **Initialize Clarinet project** (if not already done)
```bash
clarinet new connectum-dao
cd connectum-dao
```

3. **Add the contract**
```bash
# Copy the contract file to contracts/connectum-dao.clar
```

4. **Check the contract**
```bash
clarinet check
```

5. **Run tests**
```bash
clarinet test
```

## 📖 Usage

### For Node Operators

#### 1. Register a Node
```clarity
(contract-call? .connectum-dao register-node "New York, NY")
```

#### 2. Check Node Status
```clarity
(contract-call? .connectum-dao get-node-info tx-sender)
```

#### 3. Claim Rewards
```clarity
(contract-call? .connectum-dao claim-rewards)
```

#### 4. Preview Claimable Rewards
```clarity
(contract-call? .connectum-dao get-claimable-rewards tx-sender)
```

### For Network Users

#### 1. Subscribe to Network
```clarity
(contract-call? .connectum-dao subscribe)
```

#### 2. Check Subscription Status
```clarity
(contract-call? .connectum-dao get-member-info tx-sender)
```

### For Administrators

#### 1. Log Node Uptime
```clarity
(contract-call? .connectum-dao log-uptime 'SP1234... u100)
```

#### 2. Start Next Cycle
```clarity
(contract-call? .connectum-dao start-next-cycle)
```

#### 3. Update Subscription Fee
```clarity
(contract-call? .connectum-dao set-subscription-fee u10000000) ;; 10 STX
```

## 📚 API Reference

### Public Functions

#### Node Management
- `register-node(location)` - Register a new mesh network node
- `deactivate-node()` - Deactivate your node
- `reactivate-node()` - Reactivate a previously deactivated node

#### Subscription Management
- `subscribe()` - Subscribe to network services for one cycle

#### Rewards
- `claim-rewards()` - Claim accumulated rewards for node operators

#### Administrative
- `log-uptime(node-principal, points)` - Log uptime points for a node (admin only)
- `start-next-cycle()` - Begin new billing cycle and process rewards (admin only)
- `set-subscription-fee(new-fee-ustx)` - Update subscription fee (admin only)
- `set-treasury-address(new-address)` - Update treasury address (admin only)

### Read-Only Functions

- `get-node-info(who)` - Get node information
- `get-member-info(who)` - Get member subscription status
- `get-contract-state()` - Get overall contract state
- `get-claimable-rewards(node-principal)` - Preview claimable rewards

### Constants

| Constant | Value | Description |
|----------|-------|-------------|
| `MIN_SUBSCRIPTION_FEE` | 1,000,000 μSTX | Minimum subscription fee (1 STX) |
| `MAX_SUBSCRIPTION_FEE` | 100,000,000 μSTX | Maximum subscription fee (100 STX) |
| `MAX_POINTS_PER_LOG` | 1,000 | Maximum uptime points per log entry |
| `TREASURY_FEE_BASIS_POINTS` | 1,000 | Treasury fee (10% in basis points) |

## 🔒 Security Considerations

### Input Validation
- All user inputs are validated before processing
- Location strings must be 1-128 characters
- Uptime points are capped to prevent overflow
- Subscription fees have defined min/max bounds

### Access Control
- Administrative functions are restricted to contract owner
- Node operations are restricted to node owners
- Treasury address cannot be set to zero address

### Economic Security
- Treasury fee ensures sustainable operations
- Proportional reward distribution prevents gaming
- Cycle-based operations provide predictable economics

### Best Practices
- Always check return values when calling functions
- Validate user permissions before state changes
- Use the latest Clarinet version for development
- Test thoroughly before mainnet deployment

## 🧪 Testing

### Unit Tests
Create comprehensive tests in `tests/connectum-dao_test.ts`:

```typescript
// Example test structure
describe("Connectum DAO Tests", () => {
  it("should register node successfully", () => {
    // Test node registration
  });

  it("should handle subscription payments", () => {
    // Test subscription flow
  });

  it("should distribute rewards correctly", () => {
    // Test reward calculation and distribution
  });
});
```

### Test Coverage Areas
- Node registration and management
- Subscription workflows
- Reward calculations
- Administrative functions
- Error conditions
- Edge cases

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass (`clarinet test`)
6. Commit your changes (`git commit -m 'Add amazing feature'`)
7. Push to the branch (`git push origin feature/amazing-feature`)
8. Open a Pull Request

### Development Guidelines
- Follow Clarity best practices
- Add comprehensive tests
- Update documentation
- Maintain backwards compatibility
- Use semantic versioning

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙋 Support

- **Documentation**: [Stacks Documentation](https://docs.stacks.co/)
- **Community**: [Stacks Discord](https://discord.gg/stacks)
- **Issues**: [GitHub Issues](https://github.com/your-org/connectum-dao/issues)

## 🚨 Disclaimer

This smart contract is provided as-is for educational and development purposes. Thoroughly audit and test before deploying to mainnet with real funds. The authors are not responsible for any loss of funds or other damages.

---

**Version**: 1.1.0  
**Stacks Blockchain**: Compatible  
**Clarinet**: v0.31.1+  
**Last Updated**: September 2025