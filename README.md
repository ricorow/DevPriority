# DevPriority

A decentralized roadmap governance framework built on Stacks blockchain that enables stakeholder-driven prioritization of project features and development initiatives.

## Overview

DevPriority is a smart contract-based governance system that allows project stakeholders to propose features, vote on development priorities, and track implementation progress. The framework uses stake-weighted voting to ensure that participants with higher investment have proportional influence while maintaining transparency and democratic decision-making.

## Features

- **Stakeholder Registration**: Register with an initial stake to gain voting power and proposal rights
- **Proposal Creation**: Submit feature requests and roadmap items with detailed descriptions
- **Stake-Weighted Voting**: Vote on proposals with influence proportional to your stake
- **Comment System**: Provide feedback and discuss proposals with the community
- **Status Tracking**: Monitor proposals through their lifecycle from submission to completion
- **Time-Limited Voting**: Automatic voting periods with configurable duration
- **Proposal Finalization**: Automatic outcome determination based on vote tallies
- **Minimum Stake Requirement**: Prevents spam by requiring minimum stake for proposal creation

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Smart Contract**: DevPriority.clar
- **Minimum Stake**: 1,000,000 microSTX (1 STX)
- **Default Voting Period**: 1,440 blocks (~10 days)
- **Block Time**: ~10 minutes (Stacks network)

### Proposal Status Codes

| Status | Code | Description |
|--------|------|-------------|
| Proposed | 0 | Initial state (unused in current implementation) |
| Active | 1 | Currently accepting votes |
| Approved | 2 | Voting completed, proposal approved |
| In Progress | 3 | Implementation underway |
| Completed | 4 | Implementation finished |
| Rejected | 5 | Voting completed, proposal rejected |

### Error Codes

| Error | Code | Description |
|-------|------|-------------|
| err-owner-only | u100 | Action requires contract owner privileges |
| err-not-found | u101 | Proposal or resource not found |
| err-unauthorized | u102 | User lacks required permissions |
| err-already-voted | u103 | User has already voted on this proposal |
| err-invalid-status | u104 | Invalid status transition attempted |
| err-proposal-closed | u105 | Voting period has ended |
| err-insufficient-stake | u106 | User stake below minimum requirement |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v16.0.0 or higher (optional, for testing)
- [Stacks CLI](https://docs.stacks.co/references/stacks-cli) (for deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd DevPriority
```

2. Navigate to the contract directory:
```bash
cd DevPriority_contract
```

3. Verify contract syntax:
```bash
clarinet check
```

4. Run the test console:
```bash
clarinet console
```

## Usage Examples

### Register as a Stakeholder

Register with an initial stake to participate in governance:

```clarity
(contract-call? .DevPriority register-stakeholder u5000000)
```

This registers you with a stake of 5 STX (5,000,000 microSTX).

### Create a Proposal

Submit a new feature proposal (requires minimum 1 STX stake):

```clarity
(contract-call? .DevPriority create-proposal
    "Add dark mode support"
    u"Implement a dark mode theme option for better user experience in low-light environments. This would include UI updates and user preference storage.")
```

### Vote on a Proposal

Cast your vote on an active proposal:

```clarity
;; Vote in favor (true)
(contract-call? .DevPriority vote-on-proposal u1 true)

;; Vote against (false)
(contract-call? .DevPriority vote-on-proposal u1 false)
```

Your vote weight equals your registered stake amount.

### Add a Comment

Provide feedback on a proposal:

```clarity
(contract-call? .DevPriority add-comment u1
    u"Great idea! This would significantly improve accessibility.")
```

### Update Proposal Status

Contract owner or proposer can update status:

```clarity
;; Mark as in-progress (status code 3)
(contract-call? .DevPriority update-proposal-status u1 u3)

;; Mark as completed (status code 4)
(contract-call? .DevPriority update-proposal-status u1 u4)
```

### Finalize Voting

After voting period ends, finalize the proposal:

```clarity
(contract-call? .DevPriority finalize-proposal u1)
```

This automatically approves or rejects based on vote tallies.

### Query Functions

Retrieve proposal information:

```clarity
;; Get proposal details
(contract-call? .DevPriority get-proposal u1)

;; Get stakeholder information
(contract-call? .DevPriority get-stakeholder 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get vote results
(contract-call? .DevPriority get-vote-results u1)

;; Check if voting is still open
(contract-call? .DevPriority is-voting-open u1)

;; Get total proposal count
(contract-call? .DevPriority get-proposal-count)

;; Get comment count for a proposal
(contract-call? .DevPriority get-comment-count u1)
```

## Contract Functions Documentation

### Public Functions

#### `register-stakeholder`
```clarity
(register-stakeholder (stake-amount uint)) -> (response bool uint)
```
Register as a stakeholder or increase existing stake. Returns success confirmation.

**Parameters:**
- `stake-amount`: Amount of microSTX to add to your stake

**Returns:** `(ok true)` on success

#### `create-proposal`
```clarity
(create-proposal (title (string-ascii 100)) (description (string-utf8 500))) -> (response uint uint)
```
Create a new roadmap proposal. Requires minimum stake of 1 STX.

**Parameters:**
- `title`: Proposal title (max 100 ASCII characters)
- `description`: Detailed description (max 500 UTF-8 characters)

**Returns:** `(ok proposal-id)` on success

**Errors:** `err-insufficient-stake` if caller lacks minimum stake

#### `vote-on-proposal`
```clarity
(vote-on-proposal (proposal-id uint) (vote-for bool)) -> (response bool uint)
```
Cast a vote on an active proposal. Vote weight equals your stake.

**Parameters:**
- `proposal-id`: ID of the proposal to vote on
- `vote-for`: `true` to vote in favor, `false` to vote against

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-found` if proposal doesn't exist
- `err-unauthorized` if not a registered stakeholder
- `err-already-voted` if already voted on this proposal
- `err-proposal-closed` if voting period ended
- `err-invalid-status` if proposal not in active status

#### `add-comment`
```clarity
(add-comment (proposal-id uint) (comment (string-utf8 280))) -> (response uint uint)
```
Add a comment to a proposal. Requires stakeholder registration.

**Parameters:**
- `proposal-id`: ID of the proposal to comment on
- `comment`: Comment text (max 280 UTF-8 characters)

**Returns:** `(ok comment-id)` on success

**Errors:**
- `err-not-found` if proposal doesn't exist
- `err-unauthorized` if not a registered stakeholder

#### `update-proposal-status`
```clarity
(update-proposal-status (proposal-id uint) (new-status uint)) -> (response bool uint)
```
Update proposal status. Only callable by contract owner or proposer.

**Parameters:**
- `proposal-id`: ID of the proposal to update
- `new-status`: New status code (0-5)

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-found` if proposal doesn't exist
- `err-unauthorized` if caller is neither owner nor proposer
- `err-invalid-status` if status code is invalid

#### `finalize-proposal`
```clarity
(finalize-proposal (proposal-id uint)) -> (response uint uint)
```
Finalize voting and determine outcome. Can only be called after voting period ends.

**Parameters:**
- `proposal-id`: ID of the proposal to finalize

**Returns:** `(ok new-status)` - returns status code (2 for approved, 5 for rejected)

**Errors:**
- `err-not-found` if proposal doesn't exist
- `err-proposal-closed` if voting period hasn't ended yet
- `err-invalid-status` if proposal not in active status

#### `set-voting-period`
```clarity
(set-voting-period (new-period uint)) -> (response bool uint)
```
Update the default voting period. Owner only.

**Parameters:**
- `new-period`: New voting period in blocks

**Returns:** `(ok true)` on success

**Errors:** `err-owner-only` if caller is not contract owner

### Read-Only Functions

#### `get-proposal`
```clarity
(get-proposal (proposal-id uint)) -> (response (optional proposal-data) uint)
```
Retrieve complete proposal details including vote counts and timestamps.

#### `get-stakeholder`
```clarity
(get-stakeholder (stakeholder principal)) -> (response (optional stakeholder-data) uint)
```
Get stakeholder information including stake amount, reputation, and proposal count.

#### `get-vote`
```clarity
(get-vote (proposal-id uint) (voter principal)) -> (response (optional vote-data) uint)
```
Retrieve a specific vote record.

#### `get-comment`
```clarity
(get-comment (proposal-id uint) (comment-id uint)) -> (response (optional comment-data) uint)
```
Retrieve a specific comment.

#### `get-comment-count`
```clarity
(get-comment-count (proposal-id uint)) -> (response {count: uint} uint)
```
Get the total number of comments on a proposal.

#### `get-proposal-count`
```clarity
(get-proposal-count) -> (response uint uint)
```
Get the total number of proposals created.

#### `get-voting-period`
```clarity
(get-voting-period) -> (response uint uint)
```
Get the current default voting period in blocks.

#### `is-voting-open`
```clarity
(is-voting-open (proposal-id uint)) -> (response bool uint)
```
Check if a proposal is currently accepting votes.

#### `get-vote-results`
```clarity
(get-vote-results (proposal-id uint)) -> (response {votes-for: uint, votes-against: uint, total-votes: uint} uint)
```
Get aggregated voting results for a proposal.

## Deployment Guide

### Local Deployment (Devnet)

1. Start the Clarinet devnet:
```bash
clarinet integrate
```

2. Deploy the contract:
```bash
clarinet deployments apply --devnet
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Generate a deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Ensure you have sufficient STX for deployment costs

3. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

4. Review the deployment plan carefully

5. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

**Warning**: Mainnet deployments are permanent and irreversible. Thoroughly test on devnet and testnet first.

## Security Notes

### Access Control

- **Contract Owner**: The deployer becomes the contract owner with special privileges (updating voting period)
- **Proposers**: Can update status of their own proposals
- **Stakeholders**: Must register before participating in governance
- **Minimum Stake**: 1 STX required to create proposals, preventing spam attacks

### Important Considerations

1. **Stake Management**: Stakes are recorded but not locked in the contract. Consider implementing stake locking mechanisms for production use.

2. **Vote Finality**: Votes are permanent and cannot be changed once cast. Users should carefully consider their votes.

3. **Proposal Finalization**: Only proposals with `status-active` can be finalized. Ensure voting period has ended before finalizing.

4. **Principal Verification**: All user interactions are tied to the `tx-sender` principal, ensuring authentic identity.

5. **Integer Overflow**: Clarity prevents integer overflow/underflow by design, ensuring safe arithmetic operations.

6. **Reputation System**: The reputation field in stakeholder data is defined but not currently utilized. Future implementations could incorporate reputation-based voting weights.

7. **No Token Transfers**: This contract does not handle actual STX transfers. Stakes are recorded as metadata only. Production implementations should integrate with staking mechanisms.

### Recommendations for Production

- Implement stake locking to prevent voting with unstaked tokens
- Add proposal editing within grace period
- Implement delegation mechanisms for proxy voting
- Add quorum requirements for proposal approval
- Consider time-locked stake withdrawals
- Implement reputation calculation algorithms
- Add comprehensive event logging for off-chain indexing
- Consider multi-sig requirements for critical operations

## Testing

Run contract tests using Clarinet:

```bash
# Check contract syntax
clarinet check

# Run test suite
clarinet test

# Interactive console for manual testing
clarinet console
```

Example test scenario:

```clarity
;; In clarinet console
(contract-call? .DevPriority register-stakeholder u5000000)
(contract-call? .DevPriority create-proposal "Test Feature" u"This is a test proposal")
(contract-call? .DevPriority vote-on-proposal u1 true)
(contract-call? .DevPriority get-proposal u1)
```

## License

[Add your license information here]

## Contributing

[Add contribution guidelines here]

## Support

[Add support/contact information here]

## Acknowledgments

Built with Clarity on the Stacks blockchain for transparent and decentralized project governance.
