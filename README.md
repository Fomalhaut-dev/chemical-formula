# Chemical Formula IP Registry

A smart contract for registering and managing chemical compound and formula intellectual property on the Stacks blockchain. This contract provides a decentralized registry system for chemical formulas, enabling ownership tracking, transfer of rights, and duplicate prevention.

## Overview

The Chemical Formula IP Registry allows scientists, researchers, and organizations to register their chemical formulas on-chain, establishing provable ownership and preventing duplicate registrations. The contract maintains an immutable record of formula registrations while providing flexibility for ownership transfers and metadata updates.

## Features

- **Formula Registration**: Register chemical formulas with name, formula string, and description
- **Duplicate Prevention**: Automatic prevention of duplicate formula registrations using hash-based lookups
- **Ownership Management**: Track and transfer formula ownership between principals
- **Soft Delete**: Deactivate and reactivate formulas without permanent deletion
- **Owner Tracking**: Maintain lists of formulas owned by each principal (up to 100 per owner)
- **Metadata Updates**: Update formula descriptions while preserving original registration data
- **Read-Only Queries**: Comprehensive query functions for formula lookup and verification

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Name**: chemical-formula

### Data Structures

#### Formula Record
```clarity
{
  name: (string-ascii 100),           // Formula name
  formula: (string-ascii 200),        // Chemical formula string
  owner: principal,                    // Current owner address
  description: (string-utf8 500),     // UTF-8 description
  registered-at: uint,                 // Block height at registration
  is-active: bool                      // Active/deactivated status
}
```

### Limits

- Maximum formula name length: 100 ASCII characters
- Maximum formula string length: 200 ASCII characters
- Maximum description length: 500 UTF-8 characters
- Maximum formulas per owner: 100

### Error Codes

- `u100`: Owner-only operation
- `u101`: Formula not found
- `u102`: Formula already exists
- `u103`: Unauthorized operation
- `u104`: Invalid input

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Node.js (for additional tooling)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd chemical-formula
```

2. Navigate to the contract directory:
```bash
cd chemical-formula_contract
```

3. Install dependencies (if using Node.js tools):
```bash
npm install
```

4. Test the contract:
```bash
clarinet test
```

5. Check the contract:
```bash
clarinet check
```

## Usage Examples

### Register a Formula

```clarity
(contract-call? .chemical-formula register-formula
  "Aspirin"
  "C9H8O4"
  u"Acetylsalicylic acid, commonly known as aspirin, is a medication used to reduce pain, fever, or inflammation."
)
;; Returns: (ok u1) - formula ID
```

### Get Formula Details

```clarity
(contract-call? .chemical-formula get-formula u1)
;; Returns: (ok (some {name: "Aspirin", formula: "C9H8O4", owner: <principal>, ...}))
```

### Transfer Formula Ownership

```clarity
(contract-call? .chemical-formula transfer-formula
  u1
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
)
;; Returns: (ok true)
```

### Update Formula Description

```clarity
(contract-call? .chemical-formula update-description
  u1
  u"Updated description with additional research findings."
)
;; Returns: (ok true)
```

### Check if Formula is Registered

```clarity
(contract-call? .chemical-formula is-formula-registered "C9H8O4")
;; Returns: (ok true)
```

### Get Formula ID by Formula String

```clarity
(contract-call? .chemical-formula get-formula-id-by-hash "C9H8O4")
;; Returns: (ok (some u1))
```

### Deactivate a Formula

```clarity
(contract-call? .chemical-formula deactivate-formula u1)
;; Returns: (ok true)
```

### Reactivate a Formula

```clarity
(contract-call? .chemical-formula reactivate-formula u1)
;; Returns: (ok true)
```

### Get All Formulas Owned by an Address

```clarity
(contract-call? .chemical-formula get-owner-formulas tx-sender)
;; Returns: (ok (some [u1, u2, u3]))
```

### Get Total Formula Count

```clarity
(contract-call? .chemical-formula get-formula-count)
;; Returns: (ok u5)
```

### Check if Formula is Active

```clarity
(contract-call? .chemical-formula is-formula-active u1)
;; Returns: (ok true)
```

## Contract Functions Documentation

### Public Functions

#### `register-formula`
Registers a new chemical formula in the registry.

**Parameters:**
- `name` (string-ascii 100): Name of the chemical compound
- `formula` (string-ascii 200): Chemical formula string
- `description` (string-utf8 500): Detailed description

**Returns:** `(response uint uint)`
- Success: Formula ID
- Error: Error code if validation fails or formula exists

**Requirements:**
- Name must not be empty
- Formula must not be empty
- Formula must not already be registered

#### `transfer-formula`
Transfers ownership of a formula to a new principal.

**Parameters:**
- `formula-id` (uint): ID of the formula to transfer
- `new-owner` (principal): Address of the new owner

**Returns:** `(response bool uint)`
- Success: `true`
- Error: Error code if unauthorized or formula not found

**Requirements:**
- Caller must be the current owner
- Formula must exist

#### `update-description`
Updates the description of an existing formula.

**Parameters:**
- `formula-id` (uint): ID of the formula to update
- `new-description` (string-utf8 500): New description text

**Returns:** `(response bool uint)`
- Success: `true`
- Error: Error code if unauthorized or formula not found

**Requirements:**
- Caller must be the formula owner
- Formula must exist

#### `deactivate-formula`
Marks a formula as inactive (soft delete).

**Parameters:**
- `formula-id` (uint): ID of the formula to deactivate

**Returns:** `(response bool uint)`
- Success: `true`
- Error: Error code if unauthorized or formula not found

**Requirements:**
- Caller must be the formula owner
- Formula must exist

#### `reactivate-formula`
Reactivates a previously deactivated formula.

**Parameters:**
- `formula-id` (uint): ID of the formula to reactivate

**Returns:** `(response bool uint)`
- Success: `true`
- Error: Error code if unauthorized or formula not found

**Requirements:**
- Caller must be the formula owner
- Formula must exist

### Read-Only Functions

#### `get-formula`
Retrieves complete formula details by ID.

**Parameters:**
- `formula-id` (uint): ID of the formula

**Returns:** `(response (optional formula-record) uint)`

#### `get-formula-id-by-hash`
Finds formula ID by formula string.

**Parameters:**
- `formula` (string-ascii 200): Chemical formula string

**Returns:** `(response (optional uint) uint)`

#### `get-formula-count`
Returns the total number of registered formulas.

**Returns:** `(response uint uint)`

#### `get-owner-formulas`
Gets list of formula IDs owned by a principal.

**Parameters:**
- `owner` (principal): Owner address

**Returns:** `(response (optional (list 100 uint)) uint)`

#### `is-formula-registered`
Checks if a formula string is already registered.

**Parameters:**
- `formula` (string-ascii 200): Chemical formula string

**Returns:** `(response bool uint)`

#### `get-formula-owner`
Gets the owner of a specific formula.

**Parameters:**
- `formula-id` (uint): ID of the formula

**Returns:** `(response (optional principal) uint)`

#### `is-formula-active`
Checks if a formula is currently active.

**Parameters:**
- `formula-id` (uint): ID of the formula

**Returns:** `(response bool uint)`

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

3. Verify deployment:
```bash
clarinet console
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully

4. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

### Manual Deployment

You can also deploy manually using the Stacks CLI:

```bash
stx deploy_contract chemical-formula contracts/chemical-formula.clar --testnet
```

## Security Notes

### Access Control
- Only formula owners can transfer ownership, update descriptions, or activate/deactivate their formulas
- No administrative override functions exist - owners have exclusive control
- The `contract-owner` constant is defined but not actively used in current implementation

### Data Integrity
- Formula strings are used as unique identifiers through hash mapping
- Duplicate registrations are prevented at the contract level
- Block height is recorded at registration for immutable timestamping
- Soft delete mechanism preserves historical data

### Limitations and Considerations

1. **Owner List Limit**: Each principal can own up to 100 formulas. Attempting to exceed this limit will result in an error.

2. **Formula Uniqueness**: Formulas are checked for uniqueness based on exact string matching. Variations in formatting (spacing, capitalization) are treated as different formulas.

3. **No Ownership Removal**: When formulas are transferred, they remain in the original owner's list. Only new ownership additions are tracked.

4. **Immutable Core Data**: Formula name and formula string cannot be modified after registration, ensuring data integrity.

5. **No Batch Operations**: All operations are performed on individual formulas. There are no batch registration or transfer functions.

### Best Practices

- Validate formula strings off-chain before registration to ensure consistent formatting
- Store comprehensive descriptions as they can be updated later
- Use descriptive names that clearly identify the chemical compound
- Verify formula ownership before initiating transfers
- Keep track of formula IDs off-chain for easier reference
- Consider implementing off-chain indexing for better query performance
- Test thoroughly on testnet before mainnet deployment

### Audit Considerations

This contract has not been formally audited. Before using in production:
- Conduct thorough security review
- Test all functions extensively
- Verify gas costs and performance
- Consider edge cases in ownership transfers
- Review data structure limits and scalability

## Development

### Running Tests

```bash
cd chemical-formula_contract
clarinet test
```

### Local Console

```bash
clarinet console
```

### Type Checking

```bash
clarinet check
```

## License

Please refer to the LICENSE file in the repository.

## Contributing

Contributions are welcome. Please submit pull requests or open issues for bugs and feature requests.

## Support

For questions and support, please open an issue in the repository.
