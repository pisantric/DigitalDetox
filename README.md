# DigitalDetox

A comprehensive smart contract solution for digital wellness and screen time management built on the Stacks blockchain. DigitalDetox enables users to set wellness goals, track digital habits, and earn rewards for achieving healthy screen time milestones.

## Overview

DigitalDetox is a synthetic assets smart contract that gamifies digital wellness by providing a decentralized platform for tracking screen time, setting wellness goals, and earning wellness tokens as rewards. The contract promotes healthier digital habits through blockchain-based incentives and transparent progress tracking.

## Features

### Core Functionality
- **User Profile Management**: Register and manage personalized wellness profiles with customizable screen time limits
- **Wellness Goal Creation**: Set various types of wellness goals including screen time limits, app usage targets, and digital break requirements
- **Daily Activity Logging**: Track screen time, app usage, and break sessions with blockchain-verified logs
- **Progress Tracking**: Monitor goal progress with automatic completion detection
- **Reward System**: Earn wellness tokens for achieving daily goals and completing wellness milestones
- **Achievement System**: Unlock achievements for reaching wellness milestones

### Goal Types
1. **Screen Time Goals** (`goal-type-screen-time`): Limit daily screen time usage
2. **App Usage Goals** (`goal-type-app-usage`): Control specific application usage patterns
3. **Digital Break Goals** (`goal-type-digital-break`): Encourage regular breaks from digital devices

### Token Economics
- **Wellness Tokens**: Native fungible tokens earned through goal completion
- **Daily Rewards**: 10 wellness tokens for meeting daily screen time limits
- **Goal Rewards**: Customizable token rewards for completing specific wellness goals
- **Token Transfer**: Peer-to-peer transfer capabilities for wellness tokens

## Technical Specifications

### Blockchain Details
- **Platform**: Stacks Blockchain
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Token Standard**: SIP-010 Fungible Token

### Contract Architecture
- **Fungible Token**: `wellness-token` for reward distribution
- **Data Maps**: Efficient storage for user profiles, goals, logs, and achievements
- **Access Control**: User-specific data with appropriate permission checks
- **Error Handling**: Comprehensive error codes for robust operation

### Key Constants
```clarity
(define-constant goal-type-screen-time u1)
(define-constant goal-type-app-usage u2)
(define-constant goal-type-digital-break u3)
```

### Error Codes
- `u100`: Owner-only access violation
- `u101`: Resource not found
- `u102`: Resource already exists
- `u103`: Invalid amount specified
- `u104`: Insufficient balance
- `u105`: Goal not active

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) CLI tool
- Node.js v16+ and npm
- Stacks wallet for testnet/mainnet deployment

### Setup
1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd DigitalDetox
   ```

2. Navigate to the contract directory:
   ```bash
   cd DigitalDetox_contract
   ```

3. Install dependencies:
   ```bash
   npm install
   ```

4. Run tests:
   ```bash
   npm test
   ```

## Usage Examples

### User Registration
```clarity
;; Register a new user with a daily screen time limit of 480 minutes (8 hours)
(contract-call? .DigitalDetox register-user u480)
```

### Creating Wellness Goals
```clarity
;; Create a screen time goal: max 360 minutes for 30 days, 50 token reward
(contract-call? .DigitalDetox create-wellness-goal u1 u360 u4320 u50)

;; Create a digital break goal: 5 breaks per day for 14 days, 25 token reward
(contract-call? .DigitalDetox create-wellness-goal u3 u5 u2016 u25)
```

### Daily Activity Logging
```clarity
;; Log 420 minutes screen time, 15 app opens, 3 break sessions
(contract-call? .DigitalDetox log-screen-time u420 u15 u3)
```

### Goal Management
```clarity
;; Update progress for goal ID 1 by 1 unit
(contract-call? .DigitalDetox update-goal-progress u1 u1)

;; Claim rewards for completed goal ID 1
(contract-call? .DigitalDetox claim-goal-reward u1)
```

### Token Operations
```clarity
;; Check wellness token balance
(contract-call? .DigitalDetox get-wellness-token-balance 'SP1234...)

;; Transfer 25 wellness tokens to another user
(contract-call? .DigitalDetox transfer-wellness-tokens 'SP5678... u25)
```

## Contract Functions Documentation

### Public Functions

#### User Management
- `register-user(daily-limit: uint)`: Register a new user profile with daily screen time limit
- `get-user-profile(user: principal)`: Retrieve user profile information

#### Goal Management
- `create-wellness-goal(goal-type: uint, target-value: uint, duration-blocks: uint, reward-amount: uint)`: Create a new wellness goal
- `update-goal-progress(goal-id: uint, progress: uint)`: Update progress towards a goal
- `claim-goal-reward(goal-id: uint)`: Claim rewards for completed goals
- `get-wellness-goal(user: principal, goal-id: uint)`: Retrieve goal details

#### Activity Tracking
- `log-screen-time(screen-time-minutes: uint, app-usage-count: uint, break-sessions: uint)`: Log daily digital activity
- `get-daily-log(user: principal, day: uint)`: Retrieve daily activity logs

#### Token Functions
- `mint-wellness-tokens(recipient: principal, amount: uint)`: Mint wellness tokens (transparent internal function)
- `transfer-wellness-tokens(recipient: principal, amount: uint)`: Transfer tokens between users
- `get-wellness-token-balance(user: principal)`: Check user's token balance
- `get-total-wellness-token-supply()`: Get total token supply

#### Analytics Functions
- `get-total-users()`: Get total registered users count
- `get-user-goal-counter(user: principal)`: Get user's goal counter
- `get-user-active-goals(user: principal)`: Check active goals count

### Read-Only Functions
All getter functions are read-only and don't modify contract state, making them efficient for data queries.

### Private Functions
- `calculate-wellness-score()`: Internal function for computing wellness scores based on screen time and breaks

## Deployment Guide

### Local Development (Devnet)
```bash
# Start Clarinet console
clarinet console

# Deploy contract
::deploy_contracts

# Test contract functions
(contract-call? .DigitalDetox register-user u480)
```

### Testnet Deployment
1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
   ```bash
   clarinet deployments generate --testnet
   clarinet deployments apply --testnet
   ```

### Mainnet Deployment
1. Configure mainnet settings in `settings/Mainnet.toml`
2. Ensure thorough testing on testnet
3. Deploy using Clarinet:
   ```bash
   clarinet deployments generate --mainnet
   clarinet deployments apply --mainnet
   ```

## Security Considerations

### Access Control
- User-specific data isolation through principal-based mapping keys
- Goal ownership verification before modifications
- Balance checks before token transfers

### Input Validation
- Positive value validation for amounts and durations
- Goal type validation against defined constants
- Active status checks before operations

### Token Security
- Standard SIP-010 fungible token implementation
- Supply tracking for transparency
- Transfer validation and error handling

### Best Practices
- Always verify user registration before goal creation
- Check goal expiration before claiming rewards
- Validate input parameters in all public functions
- Monitor token supply and distribution

## Testing

The contract includes comprehensive test coverage using Vitest and Clarinet SDK:

```bash
# Run all tests
npm test

# Run tests with coverage and cost analysis
npm run test:report

# Watch mode for development
npm run test:watch
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write comprehensive tests for new functionality
4. Ensure all existing tests pass
5. Submit a pull request with detailed description

## License

This project is licensed under the ISC License.

## Support

For questions, issues, or contributions, please refer to the project's issue tracker or documentation.