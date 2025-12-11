# mdcoin

A Stacks smart contract project for **MD Coin (MD)**, a fungible token implemented
with [Clarinet](https://github.com/hirosystems/clarinet) and the Clarity
smart contract language.

This repository contains:

- A Clarinet project in `mdcoin-project/`
- The `mdcoin` fungible token smart contract
- Basic project scaffolding for tests and future extensions

## Project structure

- `mdcoin-project/`
  - `Clarinet.toml` – Clarinet project configuration
  - `contracts/`
    - `mdcoin.clar` – MD Coin fungible token contract
  - `tests/`
    - `mdcoin.test.ts` – placeholder for unit tests
  - `settings/` – network configuration templates (Mainnet, Testnet, Devnet)
  - `.vscode/` – optional VS Code helpers

## Requirements

- [Node.js](https://nodejs.org/) (LTS recommended)
- [Clarinet](https://docs.hiro.so/clarinet) CLI (already initialized here)

You can verify Clarinet is available by running:

```bash path=null start=null
clarinet --version
```

## Getting started

1. **Clone and open the repository**

   ```bash path=null start=null
   git clone <your-fork-or-repo-url>
   cd mdcoin
   ```

2. **Navigate to the Clarinet project**

   ```bash path=null start=null
   cd mdcoin-project
   ```

3. **(Optional) Install JavaScript test dependencies**

   ```bash path=null start=null
   npm install
   ```

4. **Check the contracts**

   ```bash path=null start=null
   clarinet check
   ```

If `clarinet check` succeeds, the Clarity code is syntactically valid and
passes basic analysis.

## MD Coin smart contract

The MD Coin contract is implemented in `mdcoin-project/contracts/mdcoin.clar`.
It defines a fungible token named **"MD Coin"** with symbol **"MD"**.

Key features:

- SIP-010-style fungible token interface
- Fixed total supply, minted once by the contract owner
- Standard token metadata (name, symbol, decimals)
- Balance and total-supply read-only functions
- Allowance-based spending (`approve`, `transfer-from`)
- Owner-only initial mint (`mint-initial`)

### Core functions

- `mint-initial(amount)` – Owner-only, mints the initial supply once and assigns
  it to the contract owner (the deployer).
- `transfer(amount, sender, recipient, memo)` – Transfers tokens from `sender`
  to `recipient`.
- `transfer-from(amount, owner, recipient, memo)` – Spender-initiated transfer
  using an existing allowance.
- `approve(spender, amount)` – Set an allowance for `spender` to spend tokens
  on behalf of the caller.

### Read-only functions

- `get-name()` – Returns the token name.
- `get-symbol()` – Returns the token symbol.
- `get-decimals()` – Returns the number of decimal places.
- `get-balance(who)` – Returns the balance of `who`.
- `get-total-supply()` – Returns the total supply.
- `get-allowance(owner, spender)` – Returns the current allowance.

## Example workflow

From the `mdcoin-project` directory:

1. **Mint the initial supply** (once, by the deployer account):

   ```clarity path=null start=null
   (contract-call? .mdcoin mint-initial u1000000000000)
   ```

2. **Transfer tokens** from the deployer to another principal:

   ```clarity path=null start=null
   (contract-call? .mdcoin transfer u100000 tx-sender 'ST3J2GVMMM2R07ZFBJDWTYEYAR8FZH5WKDTFJ9AHA none)
   ```

3. **Approve and use allowance**:

   ```clarity path=null start=null
   (contract-call? .mdcoin approve 'ST3J2...SPENDER u5000)
   (contract-call? .mdcoin transfer-from u1000 tx-sender 'ST3J2...RECIPIENT none)
   ```

> Replace example principals with real ones from your Clarinet console or
> Stacks wallet.

## Running checks and tests

From within `mdcoin-project/`:

- **Static checks**:

  ```bash path=null start=null
  clarinet check
  ```

- **Unit tests (TypeScript)**:

  ```bash path=null start=null
  npm test
  ```

Writing tests in `tests/mdcoin.test.ts` is recommended to validate
transfer logic, allowances, and edge cases.

## License

This project is licensed under the terms in `LICENSE`.
