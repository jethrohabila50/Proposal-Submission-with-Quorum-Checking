# 🗳️ Proposal Submission with Quorum Checking

A governance smart contract for decentralized proposal submission and voting with built-in quorum enforcement mechanisms.

## 🚀 Features

- 📝 **Proposal Submission**: Members can submit governance proposals with stake requirements
- 🗳️ **Flexible Voting**: Vote with customizable voting power, change votes, or withdraw during active periods
- 🎯 **Quorum Enforcement**: Automatic quorum checking to ensure legitimate governance
- ⚖️ **Approval Thresholds**: Configurable minimum approval percentages
- 🔄 **Delegation**: Transfer voting power between members
- 🛡️ **Emergency Controls**: Admin functions for emergency proposal management
- 📊 **Comprehensive Metrics**: Real-time governance statistics and analytics

## 🏗️ Contract Architecture

### Core Components

- **Proposals**: Structured governance proposals with metadata and voting data
- **Voting System**: Weighted voting with duplicate vote prevention
- **Quorum Logic**: Dynamic quorum calculation based on eligible voters
- **Stake Requirements**: Economic commitment for proposal submission
- **Member Management**: Voting power allocation and delegation

## 📋 Usage Instructions

### 🔧 Setup

1. Deploy the contract to Stacks testnet/mainnet
2. Initialize member voting powers using `set-voting-power`
3. Configure governance parameters with `update-governance-parameters`

### 👥 Member Management

```clarity
;; Set voting power for a member (admin only)
(contract-call? .proposal-submission-with-quorum-checking set-voting-power 'SP1QK1AZ24R132C0D84EEQ8Y2JDAB4TF5ARB3B5YZ u5000)

;; Check member eligibility
(contract-call? .proposal-submission-with-quorum-checking get-voter-eligibility 'SP1QK1AZ24R132C0D84EEQ8Y2JDAB4TF5ARB3B5YZ)

;; Delegate voting power
(contract-call? .proposal-submission-with-quorum-checking delegate-voting-power 'SP2QK1AZ24R132C0D84EEQ8Y2JDAB4TF5ARB3B5YZ u1000)
```

### 📝 Creating Proposals

```clarity
;; Submit a new proposal
(contract-call? .proposal-submission-with-quorum-checking submit-proposal 
  u"Increase Block Rewards" 
  u"Proposal to increase mining rewards by 15% to incentivize network security")
```

### 🗳️ Voting Process

```clarity
;; Vote FOR a proposal
(contract-call? .proposal-submission-with-quorum-checking vote-on-proposal u1 true)

;; Vote AGAINST a proposal  
(contract-call? .proposal-submission-with-quorum-checking vote-on-proposal u1 false)

;; Change your vote (from FOR to AGAINST or vice versa)
(contract-call? .proposal-submission-with-quorum-checking change-vote u1 false)

;; Withdraw your vote completely
(contract-call? .proposal-submission-with-quorum-checking withdraw-vote u1)

;; Check if someone has voted
(contract-call? .proposal-submission-with-quorum-checking has-voted u1 'SP1QK1AZ24R132C0D84EEQ8Y2JDAB4TF5ARB3B5YZ)

;; Check if someone can modify their vote
(contract-call? .proposal-submission-with-quorum-checking can-modify-vote u1 'SP1QK1AZ24R132C0D84EEQ8Y2JDAB4TF5ARB3B5YZ)

;; Check voting status
(contract-call? .proposal-submission-with-quorum-checking get-vote u1 'SP1QK1AZ24R132C0D84EEQ8Y2JDAB4TF5ARB3B5YZ)
```

### 📊 Proposal Management

```clarity
;; Get proposal details
(contract-call? .proposal-submission-with-quorum-checking get-proposal u1)

;; Get proposal summary with metrics
(contract-call? .proposal-submission-with-quorum-checking get-proposal-summary u1)

;; Finalize proposal after voting period
(contract-call? .proposal-submission-with-quorum-checking finalize-proposal u1)

;; Execute approved proposal
(contract-call? .proposal-submission-with-quorum-checking execute-proposal u1)
```

### ⚙️ Administrative Functions

```clarity
;; Update governance parameters (admin only)
(contract-call? .proposal-submission-with-quorum-checking update-governance-parameters 
  u1500000  ;; min-proposal-stake
  u2880     ;; voting-period (blocks)
  u25       ;; quorum-threshold (%)
  u60)      ;; min-approval-threshold (%)

;; Emergency halt proposal (admin only)
(contract-call? .proposal-submission-with-quorum-checking emergency-halt-proposal u1)
```

## 🎛️ Default Configuration

| Parameter | Default Value | Description |
|-----------|---------------|-------------|
| **Min Proposal Stake** | 1,000,000 | Minimum voting power required to submit proposals |
| **Voting Period** | 1,440 blocks | Duration of voting period (~1 week) |
| **Quorum Threshold** | 20% | Minimum voter participation required |
| **Approval Threshold** | 51% | Minimum approval percentage for passage |

## 📈 Governance Metrics

```clarity
;; Get comprehensive governance metrics
(contract-call? .proposal-submission-with-quorum-checking get-proposal-metrics)
```

Returns:
- Total proposals submitted
- Total eligible voters
- Current quorum requirements
- Active governance parameters

## 🔒 Security Features

- ✅ **Stake Requirements**: Economic commitment prevents spam proposals
- ✅ **Duplicate Vote Prevention**: One vote per member per proposal
- ✅ **Time-bound Voting**: Proposals have fixed voting windows
- ✅ **Admin Controls**: Emergency functions for governance security
- ✅ **Power Validation**: All actions require sufficient voting power

## 🏛️ Governance Flow

1. **Proposal Submission** 📝
   - Member submits proposal with stake
   - Voting period begins automatically

2. **Voting Phase** 🗳️
   - Eligible members cast weighted votes
   - Real-time vote tallying and quorum tracking

3. **Finalization** ✅
   - After voting period ends, proposal is finalized
   - Quorum and approval thresholds determine outcome

4. **Execution** ⚡
   - Approved proposals can be executed
   - Implementation depends on proposal type

## 🛠️ Development

### Testing with Clarinet

```bash
# Run contract tests
clarinet test

# Check contract syntax
clarinet check

# Deploy to testnet
clarinet deploy --testnet
```

### 🧪 Example Test Scenarios

- Proposal submission with insufficient stake
- Voting with various power levels
- Quorum achievement and failure cases
- Proposal finalization and execution
- Emergency halt functionality

## 🤝 Contributing

1. Fork the repository
2. Create feature branch
3. Add comprehensive tests
4. Submit pull request with clear description

## 📄 License

MIT License - see LICENSE file for details

---

*Built with ❤️ on Stacks blockchain using Clarity smart contracts*
