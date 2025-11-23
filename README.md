# BioSource

A Clarity smart contract for the Stacks blockchain that enables minting of NFTs representing biomaterial sourcing data, ensuring transparent on-chain verification of sustainability and ethical practices in biomaterial supply chains.

## Overview

BioSource provides a decentralized solution for tracking and verifying biomaterial sourcing information. Each NFT token represents a unique biomaterial batch with comprehensive metadata including source location, sustainability metrics, carbon footprint, and ethical verification status. The contract implements a certifier-based authorization system to ensure data integrity and trustworthiness.

## Features

- **NFT-Based Biomaterial Tokens**: Each biomaterial batch is represented as a unique non-fungible token
- **Comprehensive Metadata Tracking**: Store detailed information including material type, source location, harvest date, sustainability scores, and carbon footprint
- **Authorization System**: Role-based access control with authorized certifiers who can mint and update tokens
- **Certification History**: Complete audit trail of all certifications and updates with block height timestamps
- **Sustainability Verification**: On-chain verification of sustainability scores and ethical practices
- **Contract Pause Functionality**: Emergency pause mechanism for contract owner
- **Transfer and Burn Capabilities**: Standard NFT transfer and burn functions for token management
- **Read-Only Query Functions**: Public access to biomaterial data and verification status

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 3
- **Contract Version**: 1.0.0
- **Token Standard**: Non-fungible tokens (NFT)
- **Clarity Version**: 3 (Latest Epoch)

### Data Structure

Each biomaterial token stores the following information:

```clarity
{
  material-type: (string-ascii 50),        // Type of biomaterial
  source-location: (string-ascii 100),     // Geographic origin
  harvest-date: uint,                      // Timestamp of harvest
  certifier: principal,                    // Address of certifying entity
  sustainability-score: uint,              // Sustainability rating (0-100)
  ethical-verified: bool,                  // Ethical practices verified
  carbon-footprint: uint,                  // Carbon footprint measurement
  metadata-uri: (string-ascii 256)         // URI to additional metadata
}
```

### Error Codes

- `u100`: Owner-only operation attempted by non-owner
- `u101`: Not token owner
- `u102`: Token already exists
- `u103`: Token not found
- `u104`: Invalid certification
- `u105`: Not authorized certifier
- `u106`: Contract is paused

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (v1.0.0 or higher)
- [Node.js](https://nodejs.org/) (v16 or higher)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd BioSource
```

2. Navigate to the contract directory:
```bash
cd BioSource_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Initialize Certifiers

The contract owner must authorize certifiers before they can mint tokens:

```clarity
;; Add an authorized certifier (owner only)
(contract-call? .BioSource set-certifier 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM true)
```

### Mint a Biomaterial Token

Authorized certifiers can mint tokens with biomaterial data:

```clarity
(contract-call? .BioSource mint-biomaterial
  "Organic Cotton"                           ;; material-type
  "Karnataka, India"                         ;; source-location
  u1700000000                                ;; harvest-date (timestamp)
  u85                                        ;; sustainability-score
  true                                       ;; ethical-verified
  u120                                       ;; carbon-footprint
  "ipfs://QmX...metadata"                    ;; metadata-uri
  'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC  ;; recipient
)
```

### Query Biomaterial Data

Retrieve data for a specific token:

```clarity
(contract-call? .BioSource get-biomaterial-data u1)
```

### Check Sustainability

Verify if a token meets a sustainability threshold:

```clarity
(contract-call? .BioSource is-sustainable u1 u75)
```

### Update Biomaterial Data

Original certifier or owner can update sustainability metrics:

```clarity
(contract-call? .BioSource update-biomaterial-data
  u1                                         ;; token-id
  u90                                        ;; new sustainability-score
  true                                       ;; ethical-verified
  u100                                       ;; new carbon-footprint
  "Updated after re-certification"           ;; notes
)
```

### Transfer Token

Token owner can transfer to another address:

```clarity
(contract-call? .BioSource transfer
  u1                                         ;; token-id
  tx-sender                                  ;; sender
  'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC  ;; recipient
)
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions

**`set-certifier`**
- **Description**: Add or remove authorized certifiers
- **Access**: Contract owner only
- **Parameters**:
  - `certifier` (principal): Address to authorize/unauthorize
  - `authorized` (bool): Authorization status
- **Returns**: `(response bool uint)`

**`set-contract-paused`**
- **Description**: Pause or unpause contract operations
- **Access**: Contract owner only
- **Parameters**:
  - `paused` (bool): Pause status
- **Returns**: `(response bool uint)`

#### Token Management Functions

**`mint-biomaterial`**
- **Description**: Mint a new biomaterial token with sourcing data
- **Access**: Authorized certifiers only
- **Parameters**:
  - `material-type` (string-ascii 50): Type of biomaterial
  - `source-location` (string-ascii 100): Geographic origin
  - `harvest-date` (uint): Harvest timestamp
  - `sustainability-score` (uint): Sustainability rating
  - `ethical-verified` (bool): Ethical verification status
  - `carbon-footprint` (uint): Carbon footprint value
  - `metadata-uri` (string-ascii 256): URI for additional metadata
  - `recipient` (principal): Token recipient address
- **Returns**: `(response uint uint)` - Returns token ID on success

**`update-biomaterial-data`**
- **Description**: Update sustainability metrics for existing token
- **Access**: Original certifier or contract owner
- **Parameters**:
  - `token-id` (uint): Token to update
  - `sustainability-score` (uint): New sustainability score
  - `ethical-verified` (bool): Updated ethical status
  - `carbon-footprint` (uint): Updated carbon footprint
  - `notes` (string-ascii 256): Update notes for audit trail
- **Returns**: `(response bool uint)`

**`transfer`**
- **Description**: Transfer token ownership
- **Access**: Token owner only
- **Parameters**:
  - `token-id` (uint): Token to transfer
  - `sender` (principal): Current owner
  - `recipient` (principal): New owner
- **Returns**: `(response bool uint)`

**`burn`**
- **Description**: Permanently burn a token
- **Access**: Token owner only
- **Parameters**:
  - `token-id` (uint): Token to burn
- **Returns**: `(response bool uint)`

### Read-Only Functions

**`get-biomaterial-data`**
- **Description**: Retrieve all biomaterial data for a token
- **Parameters**: `token-id` (uint)
- **Returns**: Optional biomaterial data object

**`get-owner`**
- **Description**: Get current owner of a token
- **Parameters**: `token-id` (uint)
- **Returns**: `(response (optional principal) uint)`

**`get-last-token-id`**
- **Description**: Get the last minted token ID
- **Returns**: `(response uint uint)`

**`is-authorized-certifier`**
- **Description**: Check if address is an authorized certifier
- **Parameters**: `certifier` (principal)
- **Returns**: `bool`

**`get-certification-history`**
- **Description**: Retrieve certification history for a token
- **Parameters**:
  - `token-id` (uint)
  - `certifier` (principal)
- **Returns**: Optional certification history object

**`is-paused`**
- **Description**: Check if contract is paused
- **Returns**: `(response bool uint)`

**`get-contract-owner`**
- **Description**: Get contract owner address
- **Returns**: `(response principal uint)`

**`is-sustainable`**
- **Description**: Check if token meets sustainability threshold
- **Parameters**:
  - `token-id` (uint)
  - `threshold` (uint)
- **Returns**: `(response bool uint)`

**`is-ethically-verified`**
- **Description**: Check if token is ethically verified
- **Parameters**: `token-id` (uint)
- **Returns**: `(response bool uint)`

## Deployment Guide

### Devnet Deployment

1. Start local Clarinet devnet:
```bash
clarinet integrate
```

2. Deploy contract in console:
```clarity
(contract-call? .BioSource get-contract-owner)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments apply -n testnet
```

3. Verify deployment:
```bash
clarinet deployments check -n testnet
```

### Mainnet Deployment

1. Review and update mainnet configuration in `settings/Mainnet.toml`

2. Ensure thorough testing on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deployments apply -n mainnet
```

4. Verify contract deployment on Stacks explorer

## Security Notes

### Access Control

- **Contract Owner**: Has exclusive rights to add/remove certifiers and pause the contract
- **Authorized Certifiers**: Can mint tokens and update data for their own certifications
- **Token Owners**: Can transfer and burn their tokens

### Best Practices

1. **Certifier Management**: Only authorize trusted entities as certifiers. Regularly audit certifier list.

2. **Data Immutability**: Core data fields (material-type, source-location, harvest-date, certifier) cannot be modified after minting to ensure data integrity.

3. **Emergency Controls**: Contract owner can pause operations in case of security issues or required upgrades.

4. **Audit Trail**: All certifications and updates are recorded with block height timestamps for complete traceability.

5. **Input Validation**: Always validate input data before minting. Consider implementing additional validation logic in your application layer.

6. **Sustainability Scores**: Define clear criteria for sustainability scoring (0-100 scale) and ensure consistent application across all certifiers.

7. **Carbon Footprint**: Establish standardized units for carbon footprint measurement (e.g., kg CO2 equivalent).

### Known Limitations

- String fields have fixed maximum lengths (material-type: 50, source-location: 100, metadata-uri: 256)
- Once minted, core identification fields cannot be updated
- No built-in dispute resolution mechanism for contested certifications
- Certifier authorization is binary (authorized/not authorized) without granular permissions

### Recommendations

- Implement off-chain validation and verification processes before minting
- Use IPFS or similar decentralized storage for extended metadata referenced by metadata-uri
- Consider implementing a multi-signature scheme for high-value certifications
- Maintain detailed documentation of certification standards and processes
- Regular security audits recommended before mainnet deployment

## License

This project's license should be specified by the project maintainer.

## Contributing

Please ensure all contributions maintain the security and integrity standards of the contract. All code changes should be thoroughly tested on devnet and testnet before mainnet deployment.

## Support

For issues, questions, or contributions, please refer to the project repository or contact the project maintainers.
