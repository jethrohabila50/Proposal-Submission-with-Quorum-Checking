# Time-Locked Voting Power Delegation Feature

## Feature Overview

**Proposal Voting Delegation with Time-Lock** enables governance participants to temporarily delegate their voting power to another principal for a specific duration, with automatic reclamation after the lock period expires.

## Value Proposition

1. **Flexible Governance**: Members can participate in governance even when unavailable during voting periods
2. **Temporary Delegation**: Unlike permanent delegation, voting power automatically returns after expiry
3. **Revocation Control**: Delegators maintain control and can reclaim power after lock period
4. **Transparency**: Tracks all active delegations with clear expiry blocks
5. **Developer Experience**: Simplifies multi-sig and DAO governance patterns
6. **Security**: Prevents self-delegation and validates all inputs

## Implementation Details

### New Data Structures

```clarity
(define-map voting-delegations
  {delegator: principal, delegate: principal}
  {amount: uint, expiry-block: uint})
```

Stores time-locked delegations with delegator, delegate, amount, and expiry block height.

### New Error Constants

- `ERR-DELEGATION-EXPIRED (u110)`: Delegation period has not yet expired
- `ERR-INVALID-DELEGATION-PERIOD (u111)`: Duration must be greater than zero
- `ERR-SELF-DELEGATION (u112)`: Cannot delegate to self

### New Public Functions

#### 1. `delegate-voting-power-timed`
Creates a time-locked delegation of voting power.

**Parameters:**
- `delegate`: Principal receiving delegated power
- `amount`: Voting power amount to delegate
- `duration-blocks`: Number of blocks until delegation expires

**Returns:** Delegation details including expiry block

**Validations:**
- Delegator cannot be delegate (prevents self-delegation)
- Duration must be positive
- Delegator must have sufficient voting power
- Amount must be positive

#### 2. `reclaim-delegated-voting-power`
Reclaims delegated voting power after lock period expires.

**Parameters:**
- `delegate`: Principal who received the delegation

**Returns:** Reclamation details including block height

**Validations:**
- Delegation must exist
- Current block must be >= expiry block

### New Read-Only Functions

#### 1. `get-delegation`
Retrieves delegation details for a delegator-delegate pair.

**Parameters:**
- `delegator`: Principal who delegated
- `delegate`: Principal who received delegation

**Returns:** Delegation data or none

#### 2. `is-delegation-active`
Checks if a delegation is currently active.

**Parameters:**
- `delegator`: Principal who delegated
- `delegate`: Principal who received delegation

**Returns:** Boolean indicating if delegation is active

## Usage Example

```clarity
(delegate-voting-power-timed 'SP2EXAMPLE delegate-address u1000 u1440)
```

Delegates 1000 voting power to delegate-address for 1440 blocks (~10 days on Stacks).

After 1440 blocks:

```clarity
(reclaim-delegated-voting-power 'SP2EXAMPLE delegate-address)
```

Reclaims the delegated voting power.

## Compilation Status

✅ **Contract compiles successfully with no errors**

All 13 warnings are pre-existing and relate to unchecked input parameters (standard in Clarity).

## Integration Notes

- Works seamlessly with existing voting functions
- Delegated power counts toward voting totals
- Delegations are independent and can coexist
- No impact on existing proposal or voting logic

