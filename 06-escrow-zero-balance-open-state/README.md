# Bug 06: Escrow payments open with zero balance

## Summary

Active leases have escrow payments in `state: open` with `balance: 0`, `unsettled: 0`, and `withdrawn: 0`, while maintaining a non-zero `rate`. A payment with no remaining balance and no settlement activity should not remain in open state.

## Severity

High. The escrow state machine does not transition payments to a closed or depleted state when the balance reaches zero. Combined with Bug 04 (lease state inconsistency), this suggests the lease/escrow lifecycle has multiple state tracking issues.

## Steps to reproduce

```bash
NODE="https://testnetrpc.akashnet.net:443"

# Query active leases and inspect escrow payment state
akash query market lease list --state active --node "$NODE"

# Look for payments where balance=0 but state=open and rate>0
```

## Expected behavior

When an escrow payment's balance reaches 0:
- The payment state should transition to `closed` or `depleted`
- The associated lease should be notified that funds are exhausted
- The provider should stop serving the deployment

## Actual behavior

Example from DSEQ 125039:

```yaml
escrow_payment:
  state:
    balance:
      amount: "0.000000000000000000"
      denom: uact
    rate:
      amount: "0.860647000000000000"
      denom: uact
    state: open
    unsettled:
      amount: "0.000000000000000000"
      denom: uact
    withdrawn:
      amount: "0"
      denom: uact
```

The payment has:
- balance = 0 (no funds remaining)
- rate = 0.86 uact per block (non-zero cost)
- withdrawn = 0 (nothing was ever withdrawn)
- unsettled = 0 (nothing pending settlement)
- state = open (still considered active)

This means the provider is serving a deployment that has no funds and was never paid.

## Additional finding: no lease has ever settled funds

This issue extends beyond active leases. Across the entire chain, all 132 closed leases also show `withdrawn: 0`. No provider has ever been paid for any lease on this testnet.

```
Total closed leases: 132
Leases with any withdrawal: 0
Total withdrawn across all closed leases: 0
```

This means the escrow settlement mechanism has never executed a single payment to any provider, despite hundreds of leases being created, matched, and closed.

## Impact

- Providers serve deployments without receiving payment
- The escrow module does not enforce the expected lifecycle
- Funds accounting may not reconcile (0 balance, 0 withdrawn, but deployment was created with a deposit)
- No provider on the entire chain has ever received payment for any lease, active or closed
