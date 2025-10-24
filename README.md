Charity Donation Tracking Smart Contract
Contract Overview
The charity-donation.clar smart contract, built for the Stacks blockchain using Clarity, implements a decentralized system for tracking charitable donations. It ensures transparency by recording donations, managing fund allocation to specific projects, and releasing funds to charities only upon verified outcomes (e.g., delivery of supplies) via oracles. The contract leverages Stacks’ Bitcoin anchoring for secure, auditable, and low-cost transactions.
Purpose
The contract addresses mistrust in charitable donations by:

Recording donations with donor details and project IDs on a transparent ledger.
Allowing charities to create projects with funding goals.
Using oracles to verify project outcomes (e.g., receipts for supplies).
Releasing funds only to verified projects, ensuring accountability.

Data Structures
Maps

donations:

Key: { donor: principal, project-id: uint }
Value:{
  amount: uint,        ;; Donation amount in STX
  timestamp: uint      ;; Block height of donation
}


Tracks donations per donor and project.


projects:

Key: { project-id: uint }
Value:{
  charity: principal,  ;; Charity receiving funds
  goal: uint,          ;; Funding goal in STX
  funds-allocated: uint, ;; Total donations allocated
  funds-released: uint, ;; Funds released to charity
  verified: bool       ;; Whether outcome is verified
}


Stores project details.



Variables

project-counter: uint: Tracks the number of projects created.
oracle-address: principal: Address of the trusted oracle verifying outcomes.
CONTRACT_OWNER: principal: Contract deployer, with administrative privileges.

Constants

Error codes: ERR_NOT_AUTHORIZED, ERR_ALREADY_DONATED, ERR_NOT_FOUND, ERR_INSUFFICIENT_FUNDS, ERR_NOT_VERIFIED, ERR_ALREADY_ALLOCATED.

Functions
Public Functions

(donate (project-id uint) (amount uint))

Purpose: Records a donation to a project.
Behavior: Transfers amount STX to the contract, records the donation, and updates the project’s allocated funds.
Errors: Returns ERR_NOT_FOUND (invalid project), ERR_INSUFFICIENT_FUNDS (zero amount), or ERR_ALREADY_DONATED (donor already contributed).
Example: (donate u0 u500) donates 500 STX to project 0.


(create-project (goal uint) (charity principal))

Purpose: Creates a new project (contract owner only).
Behavior: Initializes a project with a funding goal and charity principal, increments project-counter.
Errors: Returns ERR_NOT_AUTHORIZED if not called by the owner.
Example: (create-project u1000 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6EEG4G0D0SL).


(verify-project (project-id uint))

Purpose: Oracle verifies a project’s outcome (e.g., supplies delivered).
Behavior: Marks the project as verified.
Errors: Returns ERR_NOT_AUTHORIZED (non-oracle caller) or ERR_NOT_FOUND (invalid project).
Example: (verify-project u0).


(release-funds (project-id uint))

Purpose: Releases allocated funds to the charity (owner only, post-verification).
Behavior: Transfers funds to the charity’s principal if verified.
Errors: Returns ERR_NOT_AUTHORIZED (non-owner), ERR_NOT_FOUND (invalid project), or ERR_NOT_VERIFIED (unverified project).
Example: (release-funds u0).


(set-oracle-address (new-oracle principal))

Purpose: Updates the oracle address (owner only).
Behavior: Sets oracle-address to new-oracle.
Errors: Returns ERR_NOT_AUTHORIZED if not called by the owner.
Example: (set-oracle-address 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6EEG4G0D0SL).



Read-Only Functions

(get-donation (donor principal) (project-id uint))

Purpose: Retrieves donation details.
Returns: The donation map entry or none.
Example: (get-donation 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u0).


(get-project (project-id uint))

Purpose: Retrieves project details.
Returns: The project map entry or none.
Example: (get-project u0).



Security and Design Notes

Access Control: Only the contract owner can create projects or release funds; only the oracle can verify outcomes.
Fund Safety: Donations are held in the contract until verified, with funds only released to the designated charity.
Transparency: All donations and allocations are recorded on-chain, auditable via Stacks’ blockchain.
Limitations: Assumes a trusted oracle. In production, integrate a decentralized oracle for trustless verification.
Stacks Benefits: Bitcoin anchoring ensures immutability, and low-cost transactions make donation tracking affordable.

Future Enhancements

Support multiple donations per donor to the same project.
Add refund mechanisms for unverified projects.
Integrate decentralized oracles (e.g., Chainlink on Stacks, if available).
Include donation categories (e.g., disaster relief, education).

License
MIT License. See LICENSE file for details.