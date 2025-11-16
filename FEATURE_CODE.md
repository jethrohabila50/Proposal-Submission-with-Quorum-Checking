# Complete Feature Code - Time-Locked Voting Power Delegation

## Data Structures Added

```clarity
(define-map voting-delegations
  {delegator: principal, delegate: principal}
  {amount: uint, expiry-block: uint})
```

## Error Constants Added

```clarity
(define-constant ERR-DELEGATION-EXPIRED (err u110))
(define-constant ERR-INVALID-DELEGATION-PERIOD (err u111))
(define-constant ERR-SELF-DELEGATION (err u112))
```

## Public Functions Added

### 1. delegate-voting-power-timed

```clarity
(define-public (delegate-voting-power-timed (delegate principal) (amount uint) (duration-blocks uint))
  (let 
    (
      (delegator-power (get-voting-power tx-sender))
      (expiry-block (+ stacks-block-height duration-blocks))
    )
    (asserts! (not (is-eq tx-sender delegate)) ERR-SELF-DELEGATION)
    (asserts! (> duration-blocks u0) ERR-INVALID-DELEGATION-PERIOD)
    (asserts! (>= delegator-power amount) ERR-INSUFFICIENT-STAKE)
    (asserts! (> amount u0) ERR-INSUFFICIENT-STAKE)
    
    (map-set voting-delegations 
      {delegator: tx-sender, delegate: delegate}
      {amount: amount, expiry-block: expiry-block})
    
    (map-set member-voting-power tx-sender (- delegator-power amount))
    (map-set member-voting-power delegate (+ (get-voting-power delegate) amount))
    
    (ok {delegator: tx-sender, delegate: delegate, amount: amount, expiry-block: expiry-block})))
```

### 2. reclaim-delegated-voting-power

```clarity
(define-public (reclaim-delegated-voting-power (delegate principal))
  (let 
    (
      (delegation (map-get? voting-delegations {delegator: tx-sender, delegate: delegate}))
    )
    (asserts! (is-some delegation) ERR-NO-VOTE-TO-MODIFY)
    
    (let 
      (
        (delegation-data (unwrap-panic delegation))
        (amount (get amount delegation-data))
        (expiry-block (get expiry-block delegation-data))
        (current-block stacks-block-height)
      )
      (asserts! (>= current-block expiry-block) ERR-DELEGATION-EXPIRED)
      
      (map-delete voting-delegations {delegator: tx-sender, delegate: delegate})
      
      (map-set member-voting-power tx-sender (+ (get-voting-power tx-sender) amount))
      (map-set member-voting-power delegate (- (get-voting-power delegate) amount))
      
      (ok {delegator: tx-sender, delegate: delegate, amount: amount, reclaimed-at-block: current-block}))))
```

## Read-Only Functions Added

### 1. get-delegation

```clarity
(define-read-only (get-delegation (delegator principal) (delegate principal))
  (map-get? voting-delegations {delegator: delegator, delegate: delegate}))
```

### 2. is-delegation-active

```clarity
(define-read-only (is-delegation-active (delegator principal) (delegate principal))
  (match (get-delegation delegator delegate)
    delegation-data
      (< stacks-block-height (get expiry-block delegation-data))
    false))
```

## Total Lines Added: ~65 lines

## Compilation Result

✅ **No compilation errors**
✅ **Contract verified with `clarinet check`**

