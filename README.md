# EventTicketRewards

A token reward distribution smart contract for concert and event attendance built on the Stacks blockchain using Clarity.

## Overview

EventTicketRewards is a comprehensive smart contract system that enables event organizers to distribute reward tokens to attendees. The contract implements the SIP-010 fungible token standard and provides a secure, transparent way to manage event-based token rewards.

## Features

- **SIP-010 Compliant Token**: Implements the standard fungible token interface
- **Event Management**: Create and manage events with customizable reward amounts and expiry dates
- **Organizer Authorization**: Role-based access control for event organizers
- **Reward Distribution**: Batch distribute rewards to multiple attendees
- **Claim Prevention**: Prevents double-claiming of rewards
- **Time-based Expiry**: Events expire after specified block heights
- **Mint Control**: Admin-controlled token minting
- **Balance Tracking**: Complete balance and supply tracking

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Token Standard**: SIP-010 Fungible Token
- **Token Name**: EventRewardToken (ERT)
- **Decimals**: 6
- **Max Attendees per Distribution**: 200

## Installation

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet) - Stacks smart contract development tool
- [Node.js](https://nodejs.org/) (v16 or higher)
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd EventTicketRewards
```

2. Install dependencies:
```bash
cd EventTicketRewards_contract
npm install
```

3. Run tests:
```bash
npm test
```

## Usage Examples

### Deploy Contract

```bash
clarinet deploy --network=testnet
```

### Create an Event

```clarity
;; Only contract owner or approved organizers can create events
(contract-call? .EventTicketRewards create-event 
  u1000000  ;; 1 token reward (6 decimals)
  u1000     ;; expires in 1000 blocks
)
```

### Add an Organizer

```clarity
;; Only contract owner can add organizers
(contract-call? .EventTicketRewards add-organizer 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Distribute Rewards

```clarity
;; Distribute rewards to a list of attendees
(contract-call? .EventTicketRewards distribute-rewards 
  u1  ;; event-id
  (list 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 'SP3K8BC0PPEVCV7NZ6QSRWPQ2JE9E5B6N3PA0KBR9)
)
```

### Claim Reward (Self-Service)

```clarity
;; Attendees can claim their own rewards
(contract-call? .EventTicketRewards claim-reward u1)
```

## Contract Functions

### Public Functions

#### SIP-010 Standard Functions

- `transfer(amount, sender, recipient, memo)` - Transfer tokens between addresses
- `get-name()` - Returns token name
- `get-symbol()` - Returns token symbol  
- `get-decimals()` - Returns token decimals
- `get-balance(who)` - Returns balance for an address
- `get-total-supply()` - Returns total token supply
- `get-token-uri()` - Returns token metadata URI

#### Admin Functions

- `add-organizer(organizer)` - Add approved event organizer (owner only)
- `remove-organizer(organizer)` - Remove event organizer (owner only)
- `mint-tokens(amount, recipient)` - Mint new tokens (owner only)

#### Event Management

- `create-event(reward-amount, expiry-block)` - Create new event (organizers only)
- `deactivate-event(event-id)` - Deactivate an event (organizer/owner only)

#### Reward Distribution

- `distribute-rewards(event-id, attendees)` - Distribute rewards to attendee list
- `claim-reward(event-id)` - Self-service reward claiming

### Read-Only Functions

- `get-event(event-id)` - Get event details
- `has-claimed(event-id, attendee)` - Check if attendee has claimed
- `is-organizer(user)` - Check if user is approved organizer
- `get-next-event-id()` - Get next available event ID

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 400 | ERR-INVALID-AMOUNT | Invalid amount provided |
| 401 | ERR-NOT-AUTHORIZED | Caller not authorized |
| 402 | ERR-INSUFFICIENT-BALANCE | Insufficient token balance |
| 404 | ERR-EVENT-NOT-FOUND | Event does not exist |
| 409 | ERR-ALREADY-CLAIMED | Reward already claimed |
| 410 | ERR-EVENT-EXPIRED | Event has expired |

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deploy --network=testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`
2. Ensure you have sufficient STX for deployment
3. Deploy using Clarinet:
```bash
clarinet deploy --network=mainnet
```

## Security Considerations

### Access Control
- **Contract Owner**: Has full admin privileges including organizer management and token minting
- **Approved Organizers**: Can create and manage their own events
- **Event-Specific Authorization**: Only event organizers can distribute rewards for their events

### Protection Mechanisms
- **Double-Claim Prevention**: Each attendee can only claim rewards once per event
- **Time-based Expiry**: Events automatically expire after specified block heights
- **Input Validation**: All functions validate inputs and check authorization
- **Overflow Protection**: Uses safe arithmetic operations

### Best Practices
- Keep organizer list minimal and trusted
- Set reasonable expiry blocks for events
- Monitor token distribution to prevent abuse
- Regularly audit event creation and reward distribution

## Development

### Testing

Run the test suite:
```bash
npm test
```

Generate coverage report:
```bash
npm run test:report
```

Watch mode for development:
```bash
npm run test:watch
```

### Project Structure

```
EventTicketRewards/
├── EventTicketRewards_contract/
│   ├── contracts/
│   │   └── EventTicketRewards.clar
│   ├── tests/
│   │   └── EventTicketRewards.test.ts
│   ├── settings/
│   │   ├── Devnet.toml
│   │   ├── Testnet.toml
│   │   └── Mainnet.toml
│   ├── Clarinet.toml
│   └── package.json
└── README.md
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the ISC License.

## Support

For questions and support, please open an issue in the repository or contact the development team.