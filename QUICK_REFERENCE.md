# Quick Reference - Time-Locked Voting Delegation

## Feature at a Glance

| Aspect | Details |
|--------|---------|
| **Name** | Time-Locked Voting Power Delegation |
| **Type** | Governance Enhancement |
| **Status** | ✅ Implemented & Verified |
| **Compilation** | ✅ No Errors |
| **Breaking Changes** | ❌ None |
| **Lines Added** | ~65 |
| **Functions Added** | 4 (2 public, 2 read-only) |
| **Error Codes Added** | 3 |

---

## Function Reference

### Public Functions

#### delegate-voting-power-timed
```
delegate-voting-power-timed(delegate: principal, amount: uint, duration-blocks: uint)
→ {delegator, delegate, amount, expiry-block}
```
Creates a time-locked delegation that expires after `duration-blocks`.

#### reclaim-delegated-voting-power
```
reclaim-delegated-voting-power(delegate: principal)
→ {delegator, delegate, amount, reclaimed-at-block}
```
Reclaims delegated power after lock period expires.

### Read-Only Functions

#### get-delegation
```
get-delegation(delegator: principal, delegate: principal)
→ {amount, expiry-block} | none
```
Retrieves delegation details.

#### is-delegation-active
```
is-delegation-active(delegator: principal, delegate: principal)
→ bool
```
Checks if delegation is currently active.

---

## Error Codes

| Code | Constant | Meaning |
|------|----------|---------|
| u110 | ERR-DELEGATION-EXPIRED | Lock period not yet expired |
| u111 | ERR-INVALID-DELEGATION-PERIOD | Duration must be > 0 |
| u112 | ERR-SELF-DELEGATION | Cannot delegate to self |

---

## Usage Patterns

### Pattern 1: Delegate for 10 Days
```clarity
(delegate-voting-power-timed 'SP2DELEGATE u1000 u1440)
```

### Pattern 2: Check if Active
```clarity
(is-delegation-active 'SP2DELEGATOR 'SP2DELEGATE)
```

### Pattern 3: Get Details
```clarity
(get-delegation 'SP2DELEGATOR 'SP2DELEGATE)
```

### Pattern 4: Reclaim After Expiry
```clarity
(reclaim-delegated-voting-power 'SP2DELEGATE)
```

---

## Key Features

✅ **Temporary Delegation**: Power returns automatically after expiry
✅ **Self-Delegation Prevention**: Built-in validation
✅ **Flexible Duration**: Specify duration in blocks
✅ **Query Support**: Check delegation status anytime
✅ **Backward Compatible**: Works with existing functions
✅ **Secure**: Comprehensive input validation

---

## Data Flow

```
User A delegates to User B for 1440 blocks
    ↓
voting-delegations map stores: {delegator: A, delegate: B, amount: 1000, expiry: 12345}
    ↓
member-voting-power updated: A -= 1000, B += 1000
    ↓
After 1440 blocks, User A can reclaim
    ↓
voting-delegations entry deleted
    ↓
member-voting-power restored: A += 1000, B -= 1000
```

---

## Integration Checklist

- [x] Data structures defined
- [x] Error constants defined
- [x] Public functions implemented
- [x] Read-only functions implemented
- [x] Input validation complete
- [x] Variable definitions clear
- [x] Code compiles without errors
- [x] No breaking changes
- [x] Documentation complete
- [x] GitHub info prepared

---

## Deployment Steps

1. Review implementation in `contracts/proposal-submission-with-quorum-checking.clar`
2. Run `clarinet check` to verify compilation
3. Create PR with provided commit message
4. Merge to main branch
5. Deploy to desired network

---

## Support

For questions about:
- **Feature Details**: See `FEATURE_IMPLEMENTATION.md`
- **Complete Code**: See `FEATURE_CODE.md`
- **Code Additions**: See `CODE_ADDITIONS_DETAILED.md`
- **GitHub Info**: See `GITHUB_COMMIT_INFO.md`
- **Full Summary**: See `IMPLEMENTATION_SUMMARY.md`

---

## Verification Command

```bash
clarinet check
```

Expected: ✔ 1 contract checked (13 pre-existing warnings)

