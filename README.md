# InsectProtein Smart Contract

InsectProtein is a synthetic assets smart contract built on the Stacks blockchain that tracks the growth and performance of the alternative protein and insect farming industry. The contract allows users to invest in industry growth through tokenized assets whose value fluctuates based on real-world industry metrics.

## Overview

The InsectProtein contract creates fungible tokens backed by STX deposits, with token pricing dynamically adjusted based on industry performance metrics including farming capacity, production volume, market adoption, and sustainability scores. This creates a decentralized financial instrument that provides exposure to the alternative protein sector.

## Features

- **Synthetic Asset Tokens**: Mint fungible tokens representing industry exposure
- **Dynamic Pricing**: Token values adjust based on industry growth metrics
- **Industry Metrics Tracking**: Monitor farming capacity, production volume, market adoption, and sustainability
- **Position Management**: Track user investments, average purchase prices, and profit/loss
- **Secure Operations**: Owner-controlled metric updates with comprehensive error handling
- **Transparent Pricing**: Real-time price calculation based on growth multipliers

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Token Standard**: Fungible Token (SIP-010 compatible)

## Architecture

### Core Components

1. **Fungible Token**: `insect-protein-token` representing synthetic industry exposure
2. **Industry Metrics**: Four-dimensional scoring system for industry growth
3. **User Positions**: Comprehensive tracking of individual investments
4. **Dynamic Pricing**: Growth multiplier-based price adjustments

### Data Structures

#### Industry Metrics
```clarity
{
  farming-capacity: uint,      // Industry farming infrastructure capacity
  production-volume: uint,     // Total production output
  market-adoption: uint,       // Market penetration and adoption rate
  sustainability-score: uint,  // Environmental and sustainability metrics
  timestamp: uint             // Block height of metric update
}
```

#### User Positions
```clarity
{
  tokens-held: uint,          // Number of tokens owned
  avg-purchase-price: uint,   // Average price paid per token
  total-invested: uint,       // Total STX invested
  last-activity: uint         // Block height of last transaction
}
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) for local development
- [Stacks CLI](https://docs.stacks.co/stacks-cli) for deployment
- Node.js and npm (optional, for additional tooling)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd InsectProtein
```

2. Install Clarinet (if not already installed):
```bash
curl --proto '=https' --tlsv1.2 -sSf https://raw.githubusercontent.com/hirosystems/clarinet/main/install.sh | sh
```

3. Initialize the project:
```bash
cd InsectProtein_contract
clarinet check
```

## Usage Examples

### Initialize Contract (Owner Only)

```clarity
(contract-call? .InsectProtein initialize-contract)
```

### Mint Tokens

Deposit STX to mint synthetic asset tokens:

```clarity
;; Deposit 5 STX to mint tokens
(contract-call? .InsectProtein mint-tokens u5000000)
```

### Update Industry Metrics (Owner Only)

```clarity
;; Update all four industry metrics (scale 0-200 each)
(contract-call? .InsectProtein update-industry-metrics
  u150    ;; farming-capacity
  u120    ;; production-volume
  u180    ;; market-adoption
  u140)   ;; sustainability-score
```

### Burn Tokens

Burn tokens to withdraw STX:

```clarity
;; Burn 1000 tokens to receive STX
(contract-call? .InsectProtein burn-tokens u1000)
```

### Transfer Tokens

```clarity
;; Transfer 500 tokens to another user
(contract-call? .InsectProtein transfer-tokens u500 'SP2EXAMPLE...)
```

## Contract Functions

### Public Functions

| Function | Parameters | Description |
|----------|------------|-------------|
| `initialize-contract` | None | Initialize contract with baseline metrics (owner only) |
| `update-industry-metrics` | `farming-capacity`, `production-volume`, `market-adoption`, `sustainability-score` | Update industry performance metrics (owner only) |
| `mint-tokens` | `stx-amount` | Deposit STX and mint synthetic asset tokens |
| `burn-tokens` | `token-amount` | Burn tokens and withdraw proportional STX |
| `transfer-tokens` | `amount`, `recipient` | Transfer tokens between users |

### Read-Only Functions

| Function | Parameters | Description |
|----------|------------|-------------|
| `get-current-token-price` | None | Get current token price in microSTX |
| `get-latest-metrics` | None | Retrieve most recent industry metrics |
| `get-user-position` | `user` | Get user's investment position details |
| `get-user-balance` | `user` | Get user's token balance |
| `get-total-supply` | None | Get total token supply |
| `get-contract-balance` | None | Get contract's STX balance |
| `calculate-user-pnl` | `user` | Calculate user's profit/loss |
| `get-industry-growth-score` | None | Get combined industry growth score (0-800) |

## Pricing Mechanism

Token prices are determined by the growth multiplier formula:

```
current_price = base_price * growth_multiplier / 1,000,000
growth_multiplier = total_industry_score * 1,000,000 / 400
```

Where:
- `base_price`: 1,000,000 microSTX (1 STX)
- `total_industry_score`: Sum of all four metrics (0-800 scale)
- Score of 400 maintains 1.0x multiplier (baseline)
- Score of 800 creates 2.0x multiplier (double price)

## Deployment Guide

### Local Testing

1. Run contract checks:
```bash
clarinet check
```

2. Start local development environment:
```bash
clarinet console
```

3. Test contract functions in the console:
```clarity
::advance_chain_tip 1
(contract-call? .InsectProtein initialize-contract)
(contract-call? .InsectProtein mint-tokens u1000000)
```

### Testnet Deployment

1. Configure your deployment account in `Clarinet.toml`
2. Deploy to testnet:
```bash
clarinet publish --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet
2. Deploy to mainnet:
```bash
clarinet publish --mainnet
```

## Security Considerations

### Access Controls
- Only contract owner can initialize and update industry metrics
- All user operations (mint/burn/transfer) are permissionless
- Contract owner is set at deployment and cannot be changed

### Economic Security
- STX deposits are held in contract escrow
- Token minting/burning maintains 1:1 collateral backing
- Price updates are rate-limited to prevent manipulation

### Input Validation
- All functions validate input parameters
- Sufficient balance checks before token burns
- Overflow protection in calculations

### Potential Risks
- **Oracle Dependency**: Metric updates rely on trusted owner input
- **Price Manipulation**: Owner controls metric updates affecting token price
- **Liquidity Risk**: Large burns may impact token price significantly

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `ERR_UNAUTHORIZED` | Caller lacks required permissions |
| u101 | `ERR_INVALID_AMOUNT` | Invalid or zero amount provided |
| u102 | `ERR_INSUFFICIENT_BALANCE` | Insufficient token balance for operation |
| u103 | `ERR_ASSET_NOT_FOUND` | User position not found |
| u104 | `ERR_INVALID_MULTIPLIER` | Invalid growth multiplier value |
| u105 | `ERR_PRICE_TOO_OLD` | Price data is stale (unused in current implementation) |

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License

This project is licensed under the MIT License. See LICENSE file for details.

## Disclaimer

This smart contract is experimental software. Users should understand the risks involved in synthetic asset investments. The contract owner has significant control over token pricing through metric updates. Always conduct thorough testing and auditing before mainnet deployment.