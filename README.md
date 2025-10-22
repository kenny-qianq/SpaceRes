# SpaceRes

A comprehensive Clarity smart contract for managing space resource ventures, including asteroid mining operations, orbital manufacturing facilities, and extraterrestrial extraction projects on the Stacks blockchain.

## Overview

SpaceRes provides a decentralized registry system for tracking and managing space resource ventures. The contract enables users to register ventures, claim resources, log extraction activities, and transfer ownership while maintaining a transparent and verifiable record of all space resource operations.

## Features

- **Venture Registration**: Create and manage space resource ventures with detailed metadata
- **Resource Claims**: Register individual resource deposits with quantity, quality scores, and verification status
- **Multi-Type Support**: Support for asteroid mining, orbital manufacturing, and extraterrestrial extraction
- **Status Tracking**: Track venture lifecycle from proposed to active, completed, or suspended
- **Extraction Logging**: Record resource extraction activities with timestamps and operator information
- **Ownership Management**: Transfer venture ownership with indexed tracking
- **Verification System**: Contract owner can verify resource claims for authenticity
- **Query Functions**: Comprehensive read-only functions for data retrieval

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Version**: 1.0.0

### Resource Types

- `RESOURCE-TYPE-ASTEROID` (1): Asteroid mining operations
- `RESOURCE-TYPE-ORBITAL` (2): Orbital manufacturing facilities
- `RESOURCE-TYPE-EXTRATERRESTRIAL` (3): Extraterrestrial extraction projects

### Venture Status Codes

- `STATUS-PROPOSED` (1): Venture is in proposal stage
- `STATUS-ACTIVE` (2): Venture is actively operating
- `STATUS-COMPLETED` (3): Venture has completed operations
- `STATUS-SUSPENDED` (4): Venture operations are suspended

### Error Codes

- `err-owner-only` (100): Operation requires contract owner privileges
- `err-not-found` (101): Requested entity does not exist
- `err-already-exists` (102): Entity already exists
- `err-unauthorized` (103): Caller lacks required permissions
- `err-invalid-input` (104): Input validation failed

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime and development tool
- [Node.js](https://nodejs.org/) (v14 or higher)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd SpaceRes
```

2. Navigate to the contract directory:
```bash
cd SpaceRes_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify installation:
```bash
clarinet check
```

## Usage Examples

### Register a New Venture

```clarity
(contract-call? .SpaceRes register-venture
  "Ceres Mining Venture"
  u1  ;; RESOURCE-TYPE-ASTEROID
  "Main Belt - Ceres")
```

Returns: `(ok u1)` - The venture ID

### Register a Resource Claim

```clarity
(contract-call? .SpaceRes register-resource-claim
  u1                ;; venture-id
  "Platinum"        ;; resource-name
  u50000           ;; quantity
  "kg"             ;; unit
  u85)             ;; quality-score (0-100)
```

Returns: `(ok u1)` - The resource claim ID

### Update Venture Status

```clarity
(contract-call? .SpaceRes update-venture-status
  u1    ;; venture-id
  u2)   ;; STATUS-ACTIVE
```

Returns: `(ok true)`

### Log Resource Extraction

```clarity
(contract-call? .SpaceRes log-extraction
  u1       ;; venture-id
  u1       ;; resource-id
  u1000    ;; amount-extracted
  u1)      ;; log-id
```

Returns: `(ok true)`

### Transfer Venture Ownership

```clarity
(contract-call? .SpaceRes transfer-venture
  u1                                    ;; venture-id
  'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC)  ;; new-owner
```

Returns: `(ok true)`

### Query Venture Information

```clarity
(contract-call? .SpaceRes get-venture u1)
```

Returns venture details including owner, name, resource type, location, status, and total resources.

### Query Resource Claim

```clarity
(contract-call? .SpaceRes get-resource-claim u1)
```

Returns resource claim details including venture ID, resource name, quantity, unit, quality score, and verification status.

### Check Venture Ownership

```clarity
(contract-call? .SpaceRes is-venture-owner
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  u1)
```

Returns: `true` or `false`

## Contract Functions Documentation

### Public Functions

#### register-venture
Registers a new space resource venture.

**Parameters:**
- `name` (string-ascii 50): Venture name
- `resource-type` (uint): Type of resource operation (1=asteroid, 2=orbital, 3=extraterrestrial)
- `location` (string-ascii 100): Location description

**Returns:** `(ok venture-id)` or error

**Access:** Any user

#### register-resource-claim
Registers a resource claim for an existing venture.

**Parameters:**
- `venture-id` (uint): ID of the venture
- `resource-name` (string-ascii 50): Name of the resource
- `quantity` (uint): Quantity of resource
- `unit` (string-ascii 20): Unit of measurement
- `quality-score` (uint): Quality score (0-100)

**Returns:** `(ok resource-id)` or error

**Access:** Venture owner only

#### update-venture-status
Updates the operational status of a venture.

**Parameters:**
- `venture-id` (uint): ID of the venture
- `new-status` (uint): New status code (1-4)

**Returns:** `(ok true)` or error

**Access:** Venture owner only

#### verify-resource-claim
Verifies a resource claim as authentic.

**Parameters:**
- `resource-id` (uint): ID of the resource claim

**Returns:** `(ok true)` or error

**Access:** Contract owner only

#### log-extraction
Logs a resource extraction event.

**Parameters:**
- `venture-id` (uint): ID of the venture
- `resource-id` (uint): ID of the resource
- `amount-extracted` (uint): Amount extracted
- `log-id` (uint): Unique log identifier

**Returns:** `(ok true)` or error

**Access:** Venture owner only

#### transfer-venture
Transfers venture ownership to a new principal.

**Parameters:**
- `venture-id` (uint): ID of the venture
- `new-owner` (principal): Address of the new owner

**Returns:** `(ok true)` or error

**Access:** Current venture owner only

### Read-Only Functions

#### get-venture
Retrieves venture information by ID.

**Parameters:**
- `venture-id` (uint): ID of the venture

**Returns:** `(ok (some venture-data))` or `(ok none)`

#### get-resource-claim
Retrieves resource claim information by ID.

**Parameters:**
- `resource-id` (uint): ID of the resource claim

**Returns:** `(ok (some resource-data))` or `(ok none)`

#### get-extraction-log
Retrieves extraction log information.

**Parameters:**
- `venture-id` (uint): ID of the venture
- `log-id` (uint): ID of the log entry

**Returns:** `(ok (some log-data))` or `(ok none)`

#### is-venture-owner
Checks if a principal owns a specific venture.

**Parameters:**
- `owner` (principal): Address to check
- `venture-id` (uint): ID of the venture

**Returns:** `true` or `false`

#### get-venture-nonce
Returns the current venture nonce (total ventures created).

**Returns:** `(ok uint)`

#### get-resource-nonce
Returns the current resource nonce (total resources claimed).

**Returns:** `(ok uint)`

#### get-contract-owner
Returns the contract owner principal.

**Returns:** `(ok principal)`

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy and test in the REPL:
```clarity
(contract-call? .SpaceRes register-venture "Test Venture" u1 "Test Location")
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Review and test thoroughly on testnet

2. Configure mainnet settings in `settings/Mainnet.toml`

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

**Warning:** Ensure all security audits are complete before mainnet deployment.

## Security Notes

### Access Control

- **Venture Operations**: Only venture owners can register resources, update status, and log extractions
- **Resource Verification**: Only the contract owner can verify resource claims
- **Ownership Transfer**: Only current owners can transfer venture ownership
- **Immutable Owner**: Contract owner is set at deployment and cannot be changed

### Input Validation

- Resource types are validated to ensure they match defined constants
- Status codes are validated against allowed values
- Quality scores are capped at 100
- All entities must exist before operations can be performed on them

### Best Practices

1. **Quality Scores**: Implement off-chain verification before setting high quality scores
2. **Log IDs**: Use sequential or unique log IDs to prevent collision
3. **Extraction Amounts**: Validate extraction amounts against claimed quantities in application logic
4. **Ownership Transfers**: Verify recipient addresses before transferring ventures
5. **Resource Claims**: Document evidence supporting claims before verification requests

### Known Considerations

- The contract does not enforce limits on extraction amounts versus claimed quantities
- Log IDs must be managed by the caller to prevent overwrites
- No built-in dispute resolution mechanism
- Verification is centralized to the contract owner
- No automatic status transitions based on time or conditions

## Testing

Run the test suite:

```bash
clarinet test
```

Check contract syntax and types:

```bash
clarinet check
```

## Project Structure

```
SpaceRes/
├── README.md
└── SpaceRes_contract/
    ├── contracts/
    │   └── SpaceRes.clar          # Main contract
    ├── settings/
    │   ├── Devnet.toml            # Local development config
    │   ├── Testnet.toml           # Testnet config
    │   └── Mainnet.toml           # Mainnet config
    ├── Clarinet.toml              # Project configuration
    ├── package.json
    └── tsconfig.json
```

## License

This project is provided as-is for space resource management use cases.

## Contributing

Contributions are welcome. Please ensure all tests pass and follow Clarity best practices when submitting pull requests.

## Support

For issues, questions, or contributions, please open an issue in the project repository.
