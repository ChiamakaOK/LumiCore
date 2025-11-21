# LumiCore

A Bitcoin-native reputation and reward ecosystem built on the Stacks blockchain that incentivizes contributions, recognizes achievements, and distributes real economic value to community members.

## Overview

LumiCore is a Web3 community engagement protocol that enables contributors to complete meaningful milestones, build verifiable reputation, earn achievement points, and claim Bitcoin-backed rewards. The platform leverages Stacks' settlement on Bitcoin to provide true Bitcoin-native asset security and transparent, immutable achievement verification.

## Features

- **Reputation System**: Build verifiable on-chain reputation through completed milestones
- **Achievement Tracking**: Earn achievement points as you contribute to the ecosystem
- **Milestone Management**: Create, pursue, and complete community-driven milestones
- **Reward Distribution**: Claim STX tokens for successfully completing contributions
- **Transparent Verification**: All achievements are recorded and verified on-chain
- **Bitcoin Settlement**: All rewards ultimately settle on Bitcoin through Stacks

## How It Works

1. **Register Profile**: New contributors call `initialize-contributor` to join the ecosystem
2. **Browse Milestones**: Ecosystem lead publishes milestones with reward values and difficulty levels
3. **Begin Milestone**: Start working toward a milestone that aligns with your goals
4. **Complete Work**: Submit proof of completion to unlock achievement and earn rewards
5. **Claim Rewards**: Withdraw accumulated rewards to your wallet

## Smart Contract Architecture

### Data Maps

- **contributors**: Stores contributor stats (reputation-score, achievement-points, reward-pool, milestones-completed)
- **milestones**: Contains milestone metadata (description, reward-value, difficulty-score, is-available)
- **contributor-milestone-log**: Tracks individual milestone completions and achievements per contributor

### Key Functions

#### Public Functions

- `initialize-contributor`: Register as a new community contributor
- `create-milestone(description, reward-value, difficulty-score)`: Create a new milestone (lead only)
- `begin-milestone(milestone-id)`: Start pursuing a milestone
- `complete-milestone(milestone-id, contribution-level)`: Finish a milestone and claim rewards
- `claim-rewards()`: Withdraw accumulated reward pool

#### Read-Only Functions

- `get-contributor-profile(contributor)`: View a contributor's reputation and achievement history
- `get-milestone-details(milestone-id)`: Get milestone information and requirements
- `get-contributor-milestone-log(contributor, milestone-id)`: Check milestone completion records
- `get-total-rewards-earned()`: View total rewards distributed across all contributors

## Getting Started

### Prerequisites

- Stacks wallet (Hiro Wallet recommended)
- STX testnet tokens for transactions
- Clarity contract deployment tool (Clarinet)

### Deployment

```bash
# Install Clarinet
npm install -g clarinet

# Create a new project
clarinet create lumicore

# Deploy to testnet
clarinet deploy --testnet
```

### Usage Example

```clarity
;; Register as a contributor
(contract-call? .lumicore initialize-contributor)

;; Begin a milestone (assuming milestone-id 0 exists)
(contract-call? .lumicore begin-milestone u0)

;; Complete the milestone
(contract-call? .lumicore complete-milestone u0 u87)

;; Check your contributor profile
(contract-call? .lumicore get-contributor-profile tx-sender)
```

## Roadmap

- Phase 1: Core milestone and reward system (Current)
- Phase 2: Community governance and milestone voting
- Phase 3: Reputation-based tier system with exclusive benefits
- Phase 4: Cross-community collaboration features
- Phase 5: Decentralized achievement marketplace

## Technical Stack

- **Smart Contracts**: Clarity (Stacks)
- **Settlement Layer**: Bitcoin
- **Blockchain Platform**: Stacks 2.0

## Security Considerations

- Lead-only functions are protected with authorization checks
- Milestone validation prevents invalid achievement claims
- Completion verification prevents duplicate reward distributions
- Error codes provide clear feedback for all interactions
- All state changes are atomic and verifiable on-chain

## Contributing

We welcome contributions! Please open an issue or submit a pull request with improvements.