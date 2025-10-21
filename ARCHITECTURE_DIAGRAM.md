# Architecture & Flow Diagrams

## Feature Architecture

```
┌─────────────────────────────────────────────────────────────┐
│         Time-Locked Voting Power Delegation                 │
└─────────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────────┐
│                    Data Structures                           │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│  voting-delegations Map:                                    │
│  ┌─────────────────────────────────────────────────────┐   │
│  │ Key: {delegator, delegate}                          │   │
│  │ Value: {amount, expiry-block}                       │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                              │
│  member-voting-power Map (existing):                        │
│  ┌─────────────────────────────────────────────────────┐   │
│  │ Key: principal                                      │   │
│  │ Value: uint (voting power)                          │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                              │
└──────────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────────┐
│                    Public Functions                          │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│  1. delegate-voting-power-timed                             │
│     Input: delegate, amount, duration-blocks                │
│     Output: {delegator, delegate, amount, expiry-block}     │
│                                                              │
│  2. reclaim-delegated-voting-power                          │
│     Input: delegate                                         │
│     Output: {delegator, delegate, amount, reclaimed-at}     │
│                                                              │
└──────────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────────┐
│                  Read-Only Functions                         │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│  1. get-delegation                                          │
│     Input: delegator, delegate                              │
│     Output: {amount, expiry-block} | none                   │
│                                                              │
│  2. is-delegation-active                                    │
│     Input: delegator, delegate                              │
│     Output: bool                                            │
│                                                              │
└──────────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────────┐
│                   Error Constants                            │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│  ERR-DELEGATION-EXPIRED (u110)                              │
│  ERR-INVALID-DELEGATION-PERIOD (u111)                       │
│  ERR-SELF-DELEGATION (u112)                                 │
│                                                              │
└──────────────────────────────────────────────────────────────┘
```

---

## Delegation Lifecycle

```
┌─────────────────────────────────────────────────────────────┐
│                  DELEGATION LIFECYCLE                        │
└─────────────────────────────────────────────────────────────┘

STEP 1: CREATION
┌──────────────────────────────────────────────────────────────┐
│ User A calls: delegate-voting-power-timed(B, 1000, 1440)    │
│                                                              │
│ Validations:                                                │
│ ✓ A ≠ B (no self-delegation)                               │
│ ✓ 1440 > 0 (positive duration)                             │
│ ✓ A's power ≥ 1000 (sufficient power)                       │
│ ✓ 1000 > 0 (positive amount)                               │
│                                                              │
│ Actions:                                                    │
│ 1. Store in voting-delegations:                            │
│    {delegator: A, delegate: B} → {amount: 1000, expiry: X} │
│ 2. Update member-voting-power:                             │
│    A: power - 1000                                         │
│    B: power + 1000                                         │
│ 3. Return delegation details                               │
└──────────────────────────────────────────────────────────────┘

STEP 2: ACTIVE PERIOD
┌──────────────────────────────────────────────────────────────┐
│ Blocks: current_block < expiry_block                        │
│                                                              │
│ Status: ACTIVE                                              │
│ - B can vote with delegated power                           │
│ - A cannot reclaim yet                                      │
│ - Delegation is queryable                                   │
│ - is-delegation-active returns true                         │
└──────────────────────────────────────────────────────────────┘

STEP 3: EXPIRY
┌──────────────────────────────────────────────────────────────┐
│ Blocks: current_block ≥ expiry_block                        │
│                                                              │
│ Status: EXPIRED                                             │
│ - A can now reclaim power                                   │
│ - is-delegation-active returns false                        │
│ - Delegation still queryable                                │
└──────────────────────────────────────────────────────────────┘

STEP 4: RECLAMATION
┌──────────────────────────────────────────────────────────────┐
│ User A calls: reclaim-delegated-voting-power(B)             │
│                                                              │
│ Validations:                                                │
│ ✓ Delegation exists                                         │
│ ✓ current_block ≥ expiry_block (expired)                    │
│                                                              │
│ Actions:                                                    │
│ 1. Delete from voting-delegations                           │
│ 2. Update member-voting-power:                             │
│    A: power + 1000                                         │
│    B: power - 1000                                         │
│ 3. Return reclamation details                              │
└──────────────────────────────────────────────────────────────┘

STEP 5: COMPLETED
┌──────────────────────────────────────────────────────────────┐
│ Status: RECLAIMED                                            │
│ - A has full voting power back                              │
│ - B no longer has delegated power                           │
│ - Delegation no longer exists                               │
│ - get-delegation returns none                               │
└──────────────────────────────────────────────────────────────┘
```

---

## State Transitions

```
                    ┌─────────────────┐
                    │   INITIAL       │
                    │ (No Delegation) │
                    └────────┬────────┘
                             │
                             │ delegate-voting-power-timed()
                             ↓
                    ┌─────────────────┐
                    │    ACTIVE       │
                    │ (Delegated)     │
                    │ current < expiry│
                    └────────┬────────┘
                             │
                             │ (time passes)
                             ↓
                    ┌─────────────────┐
                    │    EXPIRED      │
                    │ (Can Reclaim)   │
                    │ current ≥ expiry│
                    └────────┬────────┘
                             │
                             │ reclaim-delegated-voting-power()
                             ↓
                    ┌─────────────────┐
                    │   RECLAIMED     │
                    │ (No Delegation) │
                    └─────────────────┘
```

---

## Function Call Flow

```
delegate-voting-power-timed(delegate, amount, duration)
│
├─ Get delegator's current power
├─ Calculate expiry block
├─ Validate: no self-delegation
├─ Validate: positive duration
├─ Validate: sufficient power
├─ Validate: positive amount
├─ Store delegation in map
├─ Reduce delegator's power
├─ Increase delegate's power
└─ Return delegation details

reclaim-delegated-voting-power(delegate)
│
├─ Look up delegation
├─ Validate: delegation exists
├─ Extract delegation data
├─ Validate: lock period expired
├─ Delete delegation from map
├─ Restore delegator's power
├─ Reduce delegate's power
└─ Return reclamation details

get-delegation(delegator, delegate)
│
└─ Return delegation data or none

is-delegation-active(delegator, delegate)
│
├─ Get delegation
├─ Check: current_block < expiry_block
└─ Return boolean
```

---

## Integration Points

```
┌──────────────────────────────────────────────────────────────┐
│              EXISTING CONTRACT COMPONENTS                    │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│  ✓ Uses: get-voting-power()                                 │
│  ✓ Uses: member-voting-power map                            │
│  ✓ Uses: ERR-NO-VOTE-TO-MODIFY                              │
│  ✓ Uses: ERR-INSUFFICIENT-STAKE                             │
│  ✓ Uses: stacks-block-height                                │
│  ✓ Uses: tx-sender                                          │
│                                                              │
│  ✗ Does NOT modify: proposals                               │
│  ✗ Does NOT modify: votes                                   │
│  ✗ Does NOT modify: voting logic                            │
│  ✗ Does NOT modify: proposal creation                       │
│                                                              │
└──────────────────────────────────────────────────────────────┘
```

---

## Backward Compatibility

```
┌──────────────────────────────────────────────────────────────┐
│           BACKWARD COMPATIBILITY MATRIX                      │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│ Existing Function          │ Impact                         │
│ ─────────────────────────────────────────────────────────── │
│ submit-proposal            │ ✓ No change                    │
│ vote-on-proposal           │ ✓ Works with delegated power   │
│ change-vote                │ ✓ Works with delegated power   │
│ withdraw-vote              │ ✓ Works with delegated power   │
│ finalize-proposal          │ ✓ No change                    │
│ execute-proposal           │ ✓ No change                    │
│ withdraw-proposal          │ ✓ No change                    │
│ delegate-voting-power      │ ✓ No change                    │
│ set-voting-power           │ ✓ No change                    │
│ emergency-halt-proposal    │ ✓ No change                    │
│                                                              │
└──────────────────────────────────────────────────────────────┘
```

---

## Compilation Status

```
┌──────────────────────────────────────────────────────────────┐
│                  COMPILATION RESULTS                         │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│ Status: ✅ SUCCESS                                           │
│ Errors: 0                                                   │
│ Warnings: 13 (pre-existing)                                 │
│ Contracts Checked: 1                                        │
│                                                              │
│ New Errors: 0                                               │
│ New Warnings: 0                                             │
│                                                              │
└──────────────────────────────────────────────────────────────┘
```

---

*Diagrams show the complete architecture and flow of the Time-Locked Voting Power Delegation feature.*

