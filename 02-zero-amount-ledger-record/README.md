# Bug 02: Zero-amount ledger record stuck since block 18383

## Summary

A ledger record exists with `coins_to_burn.amount = "0"` in pending state since block 18383. This record can never be processed and has been stuck for over 8 days.

## Severity

High. A zero-amount record should never exist in the ledger. It indicates a validation gap at the transaction submission layer.

## Steps to reproduce

```bash
# Query the ledger and look for the zero-amount record
akash query bme ledger \
  --node https://testnetrpc.akashnet.net:443 2>&1 | \
  grep -A15 "height: \"18383\""
```

## Expected behavior

A transaction with amount 0 should be rejected before creating a ledger record. The CLI does reject `akash tx bme mint-act 0uakt` with `"amount must not be 0: invalid amount"`, but this record exists, indicating either:
- An older version accepted zero-amount transactions, or
- A code path bypasses the validation (e.g., through deployment escrow flows)

## Actual behavior

A ledger record exists at height 18383 with:

```yaml
id:
  height: "18383"
  source: akash1xdtnt3pfk5md7ket6uy3wntpsp0v5zlla0efs6
pending_record:
  coins_to_burn:
    amount: "0"
    denom: uakt
  denom_to_mint: uact
status: ledger_record_status_pending
```

This record has been stuck since block 18383 (near the beginning of the testnet) and will never be processed.

## Impact

- State bloat with unprocessable records
- Suggests a validation gap in at least one code path for creating ledger records
- If the zero-amount path is still reachable, it could be used to spam the ledger
