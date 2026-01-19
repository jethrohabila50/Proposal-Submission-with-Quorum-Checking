# GitHub Commit Information

## Commit Message (One-Line)

```
feat: enable time-locked voting power delegation with automatic reclamation
```

## Pull Request Title

```
Enable Time-Locked Voting Power Delegation with Automatic Reclamation
```

## Pull Request Description

```markdown
## Overview

This PR introduces time-locked voting power delegation, enabling governance participants to temporarily delegate their voting power to another principal for a specific duration with automatic reclamation after expiry.

## What's New

### Features
- **Time-Locked Delegation**: Delegate voting power for a specified number of blocks
- **Automatic Reclamation**: Voting power automatically becomes available for reclamation after lock period expires
- **Delegation Tracking**: Query active delegations and their expiry blocks
- **Self-Delegation Prevention**: Built-in validation prevents delegating to self
- **Flexible Governance**: Enables participation even when unavailable during voting periods

### New Functions

**Public Functions:**
- `delegate-voting-power-timed`: Create a time-locked delegation
- `reclaim-delegated-voting-power`: Reclaim delegated power after expiry

**Read-Only Functions:**
- `get-delegation`: Query delegation details
- `is-delegation-active`: Check if delegation is currently active

### New Error Codes
- `ERR-DELEGATION-EXPIRED (u110)`: Delegation period has not yet expired
- `ERR-INVALID-DELEGATION-PERIOD (u111)`: Duration must be greater than zero
- `ERR-SELF-DELEGATION (u112)`: Cannot delegate to self

## Technical Details

- **Data Structure**: New `voting-delegations` map stores delegator, delegate, amount, and expiry block
- **Validation**: Comprehensive input validation prevents edge cases
- **Integration**: Seamlessly integrates with existing voting and delegation logic
- **Backward Compatible**: No breaking changes to existing functions

## Testing

✅ Contract compiles successfully with `clarinet check`
✅ No compilation errors
✅ All validations in place

## Use Cases

1. **Temporary Absence**: Delegate power while unavailable, reclaim automatically
2. **Multi-Sig Governance**: Temporary delegation for specific voting periods
3. **DAO Operations**: Enable participation without permanent power transfer
4. **Governance Flexibility**: Support various delegation patterns

## Example Usage

```clarity
(delegate-voting-power-timed 'SP2EXAMPLE u1000 u1440)
```

Delegates 1000 voting power for 1440 blocks (~10 days).

After expiry:

```clarity
(reclaim-delegated-voting-power 'SP2EXAMPLE)
```

## Impact

- Enhances governance flexibility
- Improves developer experience for DAO implementations
- Maintains security with comprehensive validation
- Zero impact on existing functionality
```

## Commit Type

`feat` - New feature that enhances governance capabilities

## Related Issues

None (new feature)

## Breaking Changes

None - fully backward compatible

