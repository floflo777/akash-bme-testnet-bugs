# Bug 04: All active leases have contradictory state

## Summary

Every active lease on the testnet has `reason: lease_closed_invalid` while simultaneously having `state: active`. These two fields contradict each other: a lease cannot be both active and have a closure reason.

## Severity

High. 100% of active leases (16 out of 16 at the time of testing) exhibit this inconsistency. The state machine allows a lease to be in a logically impossible state.

## Steps to reproduce

```bash
NODE="https://testnetrpc.akashnet.net:443"

# Query all active leases
akash query market lease list --state active --node "$NODE"

# Check how many have the invalid reason
akash query market lease list --state active --node "$NODE" 2>&1 | \
  grep -c "lease_closed_invalid"

# Compare with total active count
akash query market lease list --state active --node "$NODE" 2>&1 | \
  grep -c "state: active"
```

## Expected behavior

An active lease should have `reason` set to an empty value or a sentinel like `lease_active` or `none`. The `reason` field should only contain a closure reason after the lease transitions to a closed state.

Alternatively, if `lease_closed_invalid` is being set, the `state` field should transition to `closed`.

## Actual behavior

All 16 active leases show:

```yaml
lease:
  state: active
  reason: lease_closed_invalid
```

Example (DSEQ 125039):

```yaml
lease:
  closed_on: "0"
  created_at: "125079"
  id:
    dseq: "125039"
    owner: akash10xzjz7vr3e2kewxrpku0gs0fyc0yx9t9hnprsf
    provider: akash1e4a8vj57pwtcxgamqrfdl4nrqvlpmz5g8f32p8
  reason: lease_closed_invalid
  state: active
```

Note that `closed_on: "0"` also confirms the lease was never actually closed.

## Impact

- The state machine allows logically inconsistent states
- External tools and dashboards relying on the `reason` field may incorrectly treat these leases as closed
- If `lease_closed_invalid` triggers downstream logic (like settlement or escrow release), it could cause incorrect fund transfers on otherwise active leases
