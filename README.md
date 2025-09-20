# ResidentChoice

ResidentChoice is a transparent voting system for community improvement projects and local initiatives built on the Stacks blockchain. This smart contract enables residents to propose community projects, vote on them democratically, and track implementation status with full transparency.

## Features

- **Decentralized Proposal System**: Authorized residents can create proposals for community projects
- **Democratic Voting**: Transparent voting mechanism with configurable voting periods
- **Voter Authorization**: Contract owner can authorize and revoke voting privileges for residents
- **Proposal Lifecycle Management**: Complete tracking from proposal creation to execution
- **Vote Privacy**: Individual votes are recorded but voting patterns remain transparent
- **Time-bounded Voting**: Automatic voting period enforcement (7 days by default)
- **Result Finalization**: Automatic determination of proposal outcomes based on vote counts
- **Execution Tracking**: Mark proposals as executed when implemented in real life

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Epoch**: 2.5
- **Contract Name**: ResidentChoice
- **Version**: 1.0.0

### Key Constants

- `VOTING_DURATION`: 1008 blocks (approximately 7 days)
- Contract supports up to 100 character proposal titles
- Proposal descriptions limited to 500 characters
- Four proposal statuses: "active", "passed", "failed", "executed"

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) CLI tool
- Node.js (for running tests)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ResidentChoice
```

2. Navigate to the contract directory:
```bash
cd ResidentChoice_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Initialize the Contract

```clarity
(contract-call? .ResidentChoice initialize)
```

### Authorize a New Voter

Only the contract owner can authorize voters:

```clarity
(contract-call? .ResidentChoice authorize-voter 'SP1ABCDEFGHIJKLMNOPQRSTUVWXYZ123456789)
```

### Create a Proposal

Authorized voters can create proposals:

```clarity
(contract-call? .ResidentChoice create-proposal
  "New Community Park"
  "Build a new park on the vacant lot at Main St and 5th Ave with playground equipment and walking paths")
```

### Vote on a Proposal

```clarity
;; Vote yes on proposal ID 1
(contract-call? .ResidentChoice vote u1 true)

;; Vote no on proposal ID 1
(contract-call? .ResidentChoice vote u1 false)
```

### Finalize a Proposal

After voting period ends, anyone can finalize:

```clarity
(contract-call? .ResidentChoice finalize-proposal u1)
```

### Mark Proposal as Executed

Only contract owner can mark proposals as executed:

```clarity
(contract-call? .ResidentChoice mark-executed u1)
```

## Contract Functions Documentation

### Public Functions

#### `initialize()`
- **Purpose**: Initialize the contract and authorize the deployer
- **Access**: Contract owner only
- **Returns**: `(ok true)` on success

#### `authorize-voter(voter: principal)`
- **Purpose**: Grant voting privileges to a resident
- **Access**: Contract owner only
- **Parameters**: `voter` - Principal to authorize
- **Returns**: `(ok true)` on success

#### `revoke-voter(voter: principal)`
- **Purpose**: Remove voting privileges from a resident
- **Access**: Contract owner only
- **Parameters**: `voter` - Principal to revoke
- **Returns**: `(ok true)` on success

#### `create-proposal(title: string-ascii, description: string-ascii)`
- **Purpose**: Create a new community proposal
- **Access**: Authorized voters only
- **Parameters**:
  - `title` - Proposal title (max 100 chars)
  - `description` - Detailed description (max 500 chars)
- **Returns**: `(ok proposal-id)` with the new proposal ID

#### `vote(proposal-id: uint, vote-yes: bool)`
- **Purpose**: Cast a vote on an active proposal
- **Access**: Authorized voters only
- **Parameters**:
  - `proposal-id` - ID of the proposal to vote on
  - `vote-yes` - true for yes, false for no
- **Returns**: `(ok true)` on success

#### `finalize-proposal(proposal-id: uint)`
- **Purpose**: Finalize voting results after voting period ends
- **Access**: Public
- **Parameters**: `proposal-id` - ID of the proposal to finalize
- **Returns**: `(ok status)` where status is "passed" or "failed"

#### `mark-executed(proposal-id: uint)`
- **Purpose**: Mark a passed proposal as executed
- **Access**: Contract owner only
- **Parameters**: `proposal-id` - ID of the executed proposal
- **Returns**: `(ok true)` on success

### Read-Only Functions

#### `is-authorized-voter(voter: principal)`
- **Purpose**: Check if a principal is authorized to vote
- **Returns**: `true` if authorized, `false` otherwise

#### `get-proposal(proposal-id: uint)`
- **Purpose**: Get complete proposal details
- **Returns**: Proposal data or `none` if not found

#### `get-proposal-count()`
- **Purpose**: Get the total number of proposals created
- **Returns**: Current proposal counter

#### `has-voted(proposal-id: uint, voter: principal)`
- **Purpose**: Check if a voter has already voted on a proposal
- **Returns**: `true` if voted, `false` otherwise

#### `get-vote(proposal-id: uint, voter: principal)`
- **Purpose**: Get specific vote details for a voter and proposal
- **Returns**: Vote data or `none` if no vote exists

#### `get-voting-results(proposal-id: uint)`
- **Purpose**: Get current voting statistics for a proposal
- **Returns**: Vote counts, status, and timing information

#### `is-voting-active(proposal-id: uint)`
- **Purpose**: Check if voting is currently active for a proposal
- **Returns**: `true` if voting is active, `false` otherwise

## Deployment Guide

### Local Deployment (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contracts
```

3. Initialize the contract:
```clarity
(contract-call? .ResidentChoice initialize)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply --devnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

## Security Notes

### Access Control
- Only the contract owner can authorize/revoke voters
- Only the contract owner can mark proposals as executed
- Only authorized voters can create proposals and vote

### Voting Integrity
- Each voter can only vote once per proposal
- Votes cannot be changed after submission
- Voting is only allowed during the active voting period
- Results are automatically calculated based on simple majority

### Potential Considerations
- The contract owner has significant control over voter authorization
- No minimum quorum requirement for proposal passage
- Simple majority rule without weighted voting
- No mechanism for proposal amendments

### Error Codes
- `u100`: Unauthorized access
- `u101`: Proposal not found
- `u102`: Voting period has ended
- `u103`: User has already voted
- `u104`: Voting period has not ended
- `u105`: Proposal already exists
- `u106`: Invalid vote

## Testing

Run the test suite:

```bash
npm test
```

For detailed coverage and cost analysis:

```bash
npm run test:report
```

For continuous testing during development:

```bash
npm run test:watch
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

ISC License

## Support

For questions, issues, or contributions, please open an issue in the repository or contact the development team.