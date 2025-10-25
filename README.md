# EnergyTradeFlow

A blockchain-based platform for tokenizing and trading renewable energy Power Purchase Agreement (PPA) invoices on the Stacks blockchain using Clarity smart contracts.

## Overview

EnergyTradeFlow enables renewable energy producers to tokenize their PPA invoices as non-fungible tokens (NFTs), creating a liquid marketplace for renewable energy receivables. This platform bridges traditional energy markets with decentralized finance, allowing producers to access working capital while maintaining transparency and security through blockchain technology.

## Features

- **Invoice Tokenization**: Convert PPA invoices into tradeable NFT assets
- **Producer Registration**: Onboard renewable energy producers with verification
- **Buyer Management**: Register and manage energy buyers on the platform
- **Secondary Market Trading**: Transfer tokenized invoices between parties
- **Automated Settlement**: Facilitate payment settlement through smart contracts
- **Comprehensive Metadata**: Track energy type, facility location, and PPA references
- **Producer Administration**: Admin controls for producer activation/deactivation
- **Transparent Tracking**: Immutable record of all invoice transactions and settlements

## Technical Specifications

### Blockchain Platform
- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity 3
- **Token Standard**: Non-Fungible Token (NFT)
- **Network Support**: Mainnet, Testnet, Devnet

### Contract Details
- **Contract Name**: EnergyTradeFlow
- **Version**: 1.0.0
- **Token**: invoice-nft (Non-Fungible Token)

### Data Structures

#### Invoice
- `producer`: Principal address of the energy producer
- `buyer`: Principal address of the energy buyer
- `energy-amount`: Energy quantity in kWh (uint)
- `invoice-amount`: Payment amount in micro-STX (uint)
- `issue-date`: Block height when invoice was created
- `due-date`: Block height when payment is due
- `settled`: Boolean settlement status
- `settlement-date`: Optional block height of settlement

#### Invoice Metadata
- `ppa-reference`: PPA agreement reference (string, max 100 chars)
- `facility-location`: Energy production facility location (string, max 100 chars)
- `energy-type`: Type of renewable energy (solar, wind, hydro, etc., max 20 chars)

#### Producer Registry
- `name`: Producer name (string, max 50 chars)
- `registered-date`: Registration block height
- `total-invoices`: Total number of invoices created
- `active`: Account activation status

#### Buyer Registry
- `name`: Buyer name (string, max 50 chars)
- `registered-date`: Registration block height
- `active`: Account activation status

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) >= 2.0.0
- [Node.js](https://nodejs.org/) >= 16.0.0 (optional, for testing)
- [Stacks Wallet](https://www.hiro.so/wallet) (for deployment and interaction)

### Setup

1. Clone the repository:
```bash
git clone https://github.com/yourusername/EnergyTradeFlow.git
cd EnergyTradeFlow
```

2. Navigate to the contract directory:
```bash
cd EnergyTradeFlow_contract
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

### Register as a Producer

```clarity
(contract-call? .EnergyTradeFlow register-producer "GreenEnergy Solutions")
```

### Register as a Buyer

```clarity
(contract-call? .EnergyTradeFlow register-buyer "Utility Company LLC")
```

### Create and Tokenize an Invoice

```clarity
(contract-call? .EnergyTradeFlow create-invoice
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; buyer address
    u50000                                        ;; 50,000 kWh
    u10000000                                     ;; 10 STX (in micro-STX)
    u5000                                         ;; due at block 5000
    "PPA-2024-001"                               ;; PPA reference
    "Solar Farm, California"                      ;; facility location
    "solar"                                       ;; energy type
)
```

### Transfer Invoice Ownership

```clarity
(contract-call? .EnergyTradeFlow transfer-invoice
    u1                                            ;; invoice ID
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG  ;; recipient address
)
```

### Settle an Invoice

```clarity
(contract-call? .EnergyTradeFlow settle-invoice u1)
```

### Query Invoice Information

```clarity
;; Get invoice details
(contract-call? .EnergyTradeFlow get-invoice u1)

;; Get invoice metadata
(contract-call? .EnergyTradeFlow get-invoice-metadata u1)

;; Get current owner
(contract-call? .EnergyTradeFlow get-invoice-owner u1)

;; Check settlement status
(contract-call? .EnergyTradeFlow is-invoice-settled u1)
```

### Query Producer Information

```clarity
(contract-call? .EnergyTradeFlow get-producer-info 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Query Buyer Information

```clarity
(contract-call? .EnergyTradeFlow get-buyer-info 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

## Contract Functions Documentation

### Public Functions

#### register-producer
Registers a renewable energy producer on the platform.

**Parameters:**
- `name` (string-ascii 50): Producer's name

**Returns:** `(response bool uint)`

**Error Codes:**
- `u103`: Producer already registered

---

#### register-buyer
Registers an energy buyer on the platform.

**Parameters:**
- `name` (string-ascii 50): Buyer's name

**Returns:** `(response bool uint)`

**Error Codes:**
- `u103`: Buyer already registered

---

#### create-invoice
Creates and tokenizes a new PPA invoice as an NFT.

**Parameters:**
- `buyer` (principal): Buyer's wallet address
- `energy-amount` (uint): Energy quantity in kWh
- `invoice-amount` (uint): Payment amount in micro-STX
- `due-date` (uint): Payment due block height
- `ppa-reference` (string-ascii 100): PPA agreement reference
- `facility-location` (string-ascii 100): Production facility location
- `energy-type` (string-ascii 20): Type of renewable energy

**Returns:** `(response uint uint)` - Invoice ID on success

**Error Codes:**
- `u102`: Producer not authorized (not registered or inactive)
- `u104`: Invalid amount (must be greater than 0)

---

#### transfer-invoice
Transfers invoice NFT ownership to another party.

**Parameters:**
- `invoice-id` (uint): Invoice identifier
- `recipient` (principal): Recipient's wallet address

**Returns:** `(response bool uint)`

**Error Codes:**
- `u101`: Invoice not found
- `u105`: Invoice already settled (cannot transfer)
- `u107`: Transfer failed

---

#### settle-invoice
Settles an invoice by transferring payment from buyer to current owner.

**Parameters:**
- `invoice-id` (uint): Invoice identifier

**Returns:** `(response bool uint)`

**Error Codes:**
- `u101`: Invoice not found
- `u102`: Unauthorized (caller is not the buyer)
- `u105`: Invoice already settled

---

#### deactivate-producer
Deactivates a producer account (admin only).

**Parameters:**
- `producer` (principal): Producer's wallet address

**Returns:** `(response bool uint)`

**Error Codes:**
- `u100`: Owner only operation
- `u101`: Producer not found

---

#### reactivate-producer
Reactivates a previously deactivated producer (admin only).

**Parameters:**
- `producer` (principal): Producer's wallet address

**Returns:** `(response bool uint)`

**Error Codes:**
- `u100`: Owner only operation
- `u101`: Producer not found

---

### Read-Only Functions

#### get-invoice
Retrieves invoice details.

**Parameters:**
- `invoice-id` (uint): Invoice identifier

**Returns:** `(response (optional invoice-data) uint)`

---

#### get-invoice-metadata
Retrieves invoice metadata.

**Parameters:**
- `invoice-id` (uint): Invoice identifier

**Returns:** `(response (optional metadata) uint)`

---

#### get-producer-info
Retrieves producer information.

**Parameters:**
- `producer` (principal): Producer's wallet address

**Returns:** `(response (optional producer-data) uint)`

---

#### get-buyer-info
Retrieves buyer information.

**Parameters:**
- `buyer` (principal): Buyer's wallet address

**Returns:** `(response (optional buyer-data) uint)`

---

#### get-invoice-owner
Gets the current owner of an invoice NFT.

**Parameters:**
- `invoice-id` (uint): Invoice identifier

**Returns:** `(response (optional principal) uint)`

---

#### is-invoice-settled
Checks if an invoice has been settled.

**Parameters:**
- `invoice-id` (uint): Invoice identifier

**Returns:** `(response bool uint)`

---

#### get-next-invoice-id
Returns the next invoice ID that will be assigned.

**Returns:** `(response uint uint)`

---

#### get-contract-owner
Returns the contract owner's principal.

**Returns:** `(response principal uint)`

---

## Deployment Guide

### Testnet Deployment

1. Configure your deployment settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Configure your deployment settings in `settings/Mainnet.toml`

2. Review and test thoroughly on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify the contract on the Stacks Explorer

### Post-Deployment

After deployment, note the following:
- Contract principal address
- Contract owner address
- Transaction ID

Update your frontend application or integration with the deployed contract address.

## Security Notes

### Access Control
- Only registered and active producers can create invoices
- Only the designated buyer can settle an invoice
- Only the contract owner can deactivate/reactivate producers
- Invoice transfers are restricted to the current NFT owner

### Settlement Protection
- Invoices cannot be transferred after settlement
- Double settlement is prevented through boolean flag checking
- Payment is transferred directly from buyer to current owner

### Validation
- Energy amounts and invoice amounts must be greater than zero
- Producer must be registered and active to create invoices
- Caller must be the buyer to settle an invoice
- NFT ownership is verified before transfers

### Best Practices
1. **Verify Identities**: Ensure producers and buyers are properly verified before registration
2. **Monitor Activity**: Regularly review invoice creation and settlement patterns
3. **Secure Keys**: Protect private keys and use hardware wallets for high-value transactions
4. **Test Thoroughly**: Always test on testnet before mainnet deployment
5. **Audit Regularly**: Consider third-party smart contract audits
6. **Rate Limiting**: Implement off-chain rate limiting for registration functions
7. **Due Diligence**: Verify PPA agreements and energy delivery before tokenization

### Known Limitations
- No built-in dispute resolution mechanism
- Invoice amounts are in micro-STX only (no multi-currency support)
- No automated payment enforcement at due date
- Producer statistics cannot be decreased (only incremented)
- No invoice cancellation mechanism after creation

### Recommended Enhancements
Consider implementing these features for production use:
- Multi-signature requirement for large invoice amounts
- Oracle integration for real-time energy delivery verification
- Dispute resolution mechanism
- Invoice cancellation with multi-party approval
- Support for partial settlements
- Time-based interest calculations for overdue invoices

## Error Codes Reference

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-found | Resource not found |
| u102 | err-unauthorized | Caller not authorized for operation |
| u103 | err-already-exists | Resource already exists |
| u104 | err-invalid-amount | Invalid amount (must be > 0) |
| u105 | err-invoice-settled | Invoice already settled |
| u106 | err-invoice-not-settled | Invoice not yet settled |
| u107 | err-transfer-failed | NFT transfer failed |

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Write tests for new functionality
4. Ensure all tests pass (`clarinet test`)
5. Commit your changes (`git commit -m 'Add amazing feature'`)
6. Push to the branch (`git push origin feature/amazing-feature`)
7. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions, issues, or suggestions:
- Open an issue on GitHub
- Contact the development team
- Review the Clarity documentation: https://docs.stacks.co/clarity

## Acknowledgments

- Built on the Stacks blockchain
- Developed with Clarity smart contract language
- Powered by the Stacks community

---

**Disclaimer**: This smart contract is provided as-is. Users should conduct their own security audits and legal reviews before using in production environments. The developers assume no liability for any losses incurred through the use of this software.
