# Bug 07: Orders permanently stuck in open state

## Summary

All market orders on the chain remain in `state: open` regardless of what happens to their parent deployment or associated leases. Orders are never transitioned to `matched` or `closed`, even when the deployment is explicitly closed or when a lease has been created and subsequently terminated.

## Severity

High. The order state machine does not respond to lifecycle events from the deployment or lease modules. This leads to orphaned orders that can never be cleaned up, preventing proper resource accounting and order book management.

## Steps to reproduce

```bash
NODE="https://testnetrpc.akashnet.net:443"

# 1. Show that deployment 124435 is closed
akash query deployment get \
  --owner akash1qyke2v5rhrjkpctpwav3qm0x42ey3mgw9qlhy6 \
  --dseq 124435 --node "$NODE"
# Output: state: closed, settled_at: "124483"

# 2. Show that the order for the same dseq is still open
akash query market order list \
  --owner akash1qyke2v5rhrjkpctpwav3qm0x42ey3mgw9qlhy6 \
  --dseq 124435 --node "$NODE"
# Output: state: open

# 3. Count total open orders across the chain
akash query market order list --state open --node "$NODE" -o json --limit 200
# Returns 200 open orders from 49 different owners (pagination limit hit)
```

## Expected behavior

When a deployment is closed:
- All associated orders should transition to `closed`
- No new bids should be accepted for closed orders

When a lease is created from an order:
- The order should transition to `matched`

## Actual behavior

- 200+ orders remain in `open` state (pagination limit hit, actual number is higher)
- Orders stay open even when their parent deployment has been closed and settled
- Specific example: deployment dseq 124435 was closed at block 124483, but its order (created at block 124436) is still open
- 49 different owners have orphaned open orders

## Impact

- Order book is polluted with stale entries that can never be matched
- Providers may waste resources evaluating orders for deployments that no longer exist
- On-chain storage grows unbounded with orphaned orders
