# DevPriority Smart Contract

## Overview
DevPriority is a decentralized roadmap governance framework that enables stakeholders to propose features, vote on priorities, and track implementation status on the Stacks blockchain.

## Key Features

### Stakeholder Management
- **Register as Stakeholder**: Users can register with a stake amount to gain voting power
- **Stake-Weighted Voting**: Voting power is proportional to stake amount
- **Reputation Tracking**: System tracks stakeholder contributions and proposals created

### Proposal Management
- **Create Proposals**: Stakeholders with minimum stake (1 STX) can create roadmap proposals
- **Proposal Details**: Each proposal includes title, description, status, and vote counts
- **Status Tracking**: Proposals progress through states: Active → Approved/Rejected → In Progress → Completed
- **Time-Bound Voting**: Default 10-day voting period (configurable)

### Voting System
- **Weighted Voting**: Each vote carries weight based on stakeholder's stake
- **Vote Protection**: Prevents double voting on the same proposal
- **Automatic Tallying**: Votes are counted automatically
- **Finalization**: Anyone can finalize a proposal after voting ends

### Community Engagement
- **Comments**: Stakeholders can add comments to proposals for discussion
- **Comment Threading**: Comments are tracked per proposal with timestamps
- **Transparent Results**: All votes and results are publicly readable

## Contract Functions

### Public Functions
1. `register-stakeholder` - Register with initial stake
2. `create-proposal` - Submit a new roadmap proposal
3. `vote-on-proposal` - Cast a weighted vote (for/against)
4. `add-comment` - Add feedback to a proposal
5. `update-proposal-status` - Update proposal status (owner/proposer only)
6. `finalize-proposal` - Close voting and determine outcome
7. `set-voting-period` - Update voting period duration (owner only)

### Read-Only Functions
1. `get-proposal` - Retrieve proposal details
2. `get-stakeholder` - Get stakeholder information
3. `get-vote` - Check how someone voted
4. `get-comment` - Retrieve a specific comment
5. `get-comment-count` - Get number of comments on proposal
6. `get-proposal-count` - Get total number of proposals
7. `get-voting-period` - Get current voting period
8. `is-voting-open` - Check if proposal voting is active
9. `get-vote-results` - Get vote tallies for a proposal

## Proposal Lifecycle
1. **Creation**: Stakeholder creates proposal (requires min 1 STX stake)
2. **Active Voting**: Community votes for ~10 days
3. **Finalization**: Voting closes, outcome determined
4. **Implementation**: Approved proposals move to "In Progress"
5. **Completion**: Implemented features marked "Completed"

## Error Codes
- `u100`: Owner-only function
- `u101`: Proposal not found
- `u102`: Unauthorized action
- `u103`: Already voted
- `u104`: Invalid status
- `u105`: Voting closed
- `u106`: Insufficient stake

## Technical Details
- **Blockchain**: Stacks
- **Language**: Clarity v3
- **Minimum Stake**: 1,000,000 microSTX (1 STX)
- **Default Voting Period**: 1,440 blocks (~10 days)

## Compilation Status
✅ Contract successfully compiles with no errors
⚠️ Contains standard warnings about unchecked user inputs (expected behavior)
