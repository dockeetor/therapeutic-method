# Therapeutic Method IP Registry

A Clarity smart contract for the Stacks blockchain that provides a decentralized registry for medical treatment and therapeutic method patents. This contract enables secure registration, ownership tracking, and management of intellectual property rights for therapeutic innovations.

## Overview

The Therapeutic Method IP Registry allows patent holders to register their therapeutic method patents on the blockchain, providing immutable proof of ownership, transparent transfer mechanisms, and comprehensive metadata storage. The contract is designed to facilitate the management of medical intellectual property in a decentralized, trustless environment.

## Features

- **Patent Registration**: Register therapeutic method patents with comprehensive metadata including title, description, filing date, expiration date, and patent number
- **Ownership Tracking**: Maintain immutable records of patent ownership with complete audit trails
- **Patent Transfer**: Transfer patent ownership between principals with proper authorization checks
- **Status Management**: Update patent status (e.g., active, expired, revoked) with owner-only permissions
- **Metadata Updates**: Modify patent descriptions while maintaining ownership integrity
- **Unique Patent Numbers**: Enforce uniqueness of patent numbers to prevent duplicate registrations
- **User Patent Lists**: Track all patents owned by each user for easy portfolio management
- **Query Capabilities**: Retrieve patent information by ID or patent number

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2
- **Epoch**: 2.5
- **Contract Version**: 1.0.0
- **Maximum Patents per User**: 100

### Data Structures

#### Patent Record
```clarity
{
  owner: principal,
  title: (string-ascii 256),
  description: (string-utf8 1024),
  filing-date: uint,
  expiration-date: uint,
  patent-number: (string-ascii 64),
  status: (string-ascii 20),
  registered-at: uint
}
```

#### Error Codes
- `ERR_UNAUTHORIZED (u100)`: Unauthorized access attempt
- `ERR_NOT_FOUND (u101)`: Patent not found
- `ERR_ALREADY_EXISTS (u102)`: Patent number already registered
- `ERR_INVALID_PARAMS (u103)`: Invalid input parameters
- `ERR_NOT_OWNER (u104)`: Caller is not the patent owner

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Node.js (v14 or higher)
- npm or yarn

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd therapeutic-method
```

2. Navigate to the contract directory:
```bash
cd therapeutic-method_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract compilation:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Register a Patent

```clarity
(contract-call? .therapeutic-method register-patent
  "Novel Cancer Treatment Method"
  u"A therapeutic method for treating specific cancer types using combination therapy with reduced side effects."
  u1704067200  ;; Filing date (block height or timestamp)
  u1893456000  ;; Expiration date (block height or timestamp)
  "US-2024-12345678"
)
;; Returns: (ok u1) - Patent ID
```

### Transfer Patent Ownership

```clarity
(contract-call? .therapeutic-method transfer-patent
  u1  ;; Patent ID
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; New owner principal
)
;; Returns: (ok true)
```

### Update Patent Status

```clarity
(contract-call? .therapeutic-method update-patent-status
  u1  ;; Patent ID
  "expired"
)
;; Returns: (ok true)
```

### Update Patent Description

```clarity
(contract-call? .therapeutic-method update-patent-description
  u1  ;; Patent ID
  u"Updated description with additional clinical trial results and efficacy data."
)
;; Returns: (ok true)
```

### Query Patent Information

```clarity
;; Get patent by ID
(contract-call? .therapeutic-method get-patent u1)

;; Get patent by patent number
(contract-call? .therapeutic-method get-patent-by-number "US-2024-12345678")

;; Get user's patents
(contract-call? .therapeutic-method get-user-patents 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get total patent count
(contract-call? .therapeutic-method get-patent-count)

;; Check if patent number is registered
(contract-call? .therapeutic-method is-patent-registered "US-2024-12345678")

;; Get patent owner
(contract-call? .therapeutic-method get-patent-owner u1)
```

## Contract Functions Documentation

### Public Functions

#### `register-patent`
Registers a new therapeutic method patent in the registry.

**Parameters:**
- `title` (string-ascii 256): Patent title
- `description` (string-utf8 1024): Detailed patent description
- `filing-date` (uint): Patent filing date
- `expiration-date` (uint): Patent expiration date
- `patent-number` (string-ascii 64): Unique patent number

**Returns:** `(ok uint)` - The newly created patent ID

**Validations:**
- Title must not be empty
- Description must not be empty
- Patent number must not be empty
- Filing date must be before expiration date
- Patent number must be unique

**Example:**
```clarity
(register-patent "Treatment Method" u"Description" u100 u200 "PAT-001")
```

#### `transfer-patent`
Transfers patent ownership from current owner to a new owner.

**Parameters:**
- `patent-id` (uint): ID of the patent to transfer
- `new-owner` (principal): Principal address of the new owner

**Returns:** `(ok true)` on success

**Authorization:** Only the current patent owner can execute this function

**Validations:**
- Patent must exist
- Caller must be the current owner
- New owner must be different from current owner

#### `update-patent-status`
Updates the status of a patent (e.g., "active", "expired", "revoked").

**Parameters:**
- `patent-id` (uint): ID of the patent
- `new-status` (string-ascii 20): New status value

**Returns:** `(ok true)` on success

**Authorization:** Only the patent owner can update status

**Validations:**
- Patent must exist
- Caller must be the patent owner
- Status must not be empty

#### `update-patent-description`
Updates the description of an existing patent.

**Parameters:**
- `patent-id` (uint): ID of the patent
- `new-description` (string-utf8 1024): New description text

**Returns:** `(ok true)` on success

**Authorization:** Only the patent owner can update description

**Validations:**
- Patent must exist
- Caller must be the patent owner
- Description must not be empty

### Read-Only Functions

#### `get-patent`
Retrieves complete patent information by patent ID.

**Parameters:**
- `patent-id` (uint): The patent ID to query

**Returns:** `(ok (optional patent-data))`

#### `get-patent-by-number`
Retrieves patent information using the patent number.

**Parameters:**
- `patent-number` (string-ascii 64): The patent number to query

**Returns:** `(ok (optional patent-data))`

#### `get-user-patents`
Retrieves all patent IDs owned by a specific user.

**Parameters:**
- `user` (principal): The user's principal address

**Returns:** `(ok (optional { patent-ids: (list 100 uint) }))`

#### `get-patent-count`
Returns the total number of registered patents.

**Returns:** `(ok uint)` - Total count of patents

#### `is-patent-registered`
Checks whether a patent number is already registered.

**Parameters:**
- `patent-number` (string-ascii 64): Patent number to check

**Returns:** `(ok bool)` - true if registered, false otherwise

#### `get-patent-owner`
Retrieves the owner of a specific patent.

**Parameters:**
- `patent-id` (uint): The patent ID to query

**Returns:** `(ok (optional principal))` - Owner's principal address if patent exists

## Deployment Guide

### Local Deployment (Devnet)

1. Start the local Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .therapeutic-method ...)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p testnet
```

3. Verify deployment:
```bash
clarinet deployments check -p testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Review and audit the contract thoroughly before deployment

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply -p mainnet
```

4. Verify the deployment on a Stacks explorer

**IMPORTANT:** Always test thoroughly on devnet and testnet before deploying to mainnet. Ensure proper security audits have been completed.

## Security Notes

### Best Practices

1. **Ownership Verification**: All state-changing functions verify ownership before execution
2. **Input Validation**: Contract validates all inputs to prevent invalid data entry
3. **Unique Constraints**: Patent numbers are enforced as unique to prevent duplicates
4. **Immutable Registration**: Once registered, core patent data (filing date, patent number) cannot be altered
5. **Access Control**: Only patent owners can modify their patents

### Known Limitations

1. **Patent List Size**: Each user can hold a maximum of 100 patents. Consider this limitation for high-volume users
2. **Removal Function**: The `remove-patent-from-user` private function uses a simplified filter that requires enhancement for production use
3. **No Bulk Operations**: The contract does not currently support bulk registration or transfer operations
4. **Status Values**: Status field is free-form text; consider implementing an enum-like validation for stricter control

### Recommendations

1. **Audit**: Conduct a comprehensive security audit before mainnet deployment
2. **Testing**: Implement extensive unit and integration tests covering all edge cases
3. **Monitoring**: Set up monitoring for contract interactions and anomalies
4. **Upgrade Path**: Consider implementing a contract upgrade mechanism or migration strategy
5. **Enhanced Filtering**: Improve the `remove-patent-from-user` function to properly filter patent IDs
6. **Gas Optimization**: Review and optimize gas costs for frequently called functions
7. **Event Logging**: Consider adding print statements for important events to facilitate off-chain indexing

## License

Specify your license here (e.g., MIT, Apache 2.0, etc.)

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with a clear description

## Support

For questions, issues, or feature requests, please open an issue on the project repository.

## Version History

- **1.0.0**: Initial release with core patent registration and management functionality
