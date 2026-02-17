# Bug 01: Dust mints permanently stuck in pending

## Summary

Minting very small amounts of AKT to ACT (1 uakt) creates ledger records that remain in `ledger_record_status_pending` permanently. These records are never settled by the epoch processor and accumulate over time.

## Severity

Critical. 30 out of 101 ledger records (29.7%) are stuck in pending state. The oldest has been pending since block 18383, which is over 8 days. These records will never be processed and represent permanent state bloat.

## Root cause

When minting 1 uakt at a price of ~$0.336/AKT, the expected ACT output is approximately 0.336 uact. Since token amounts are integers, this rounds down to 0 uact. The epoch processor cannot mint 0 tokens, so the record stays in pending state forever.

## Steps to reproduce

```bash
# 1. Mint a dust amount
akash tx bme mint-act 1uakt \
  --from <wallet> \
  --node https://testnetrpc.akashnet.net:443 \
  --chain-id testnet-8 \
  -y

# 2. Wait for at least 2 epochs (~2 minutes)
sleep 120

# 3. Query the ledger for your address
akash query bme ledger \
  --owner <your-address> \
  --node https://testnetrpc.akashnet.net:443

# The record will still show status: ledger_record_status_pending
```

## Expected behavior

The transaction should either:
- Be rejected at submission time with a "below minimum amount" error, or
- Be processed by the epoch and the record moved to completed (even if 0 ACT is minted)

## Actual behavior

The transaction is accepted (code 0, gas charged), the AKT is transferred to the BME vault, and a ledger record is created. But the record remains in `ledger_record_status_pending` permanently. The user's AKT is gone and no ACT is ever received.

## On-chain evidence

As of block ~129500:

```
Total ledger records: 101
Stuck in pending:     30 (29.7%)
  - 29 records with amount = 1 uakt
  - 1 record with amount = 0 uakt

Oldest stuck record: block 18383 (8+ days old)
Multiple distinct addresses affected.
```

## Confirmed transaction

```
TX: 7589DDDDC354E81F1131C539CCDE02FD84ABED04372251CBFAEA80A74BDC3264
Block: 124984
Amount: 1 uakt
Status: pending (permanently)
Wallet: akash17swj98mahz4m6602ckj8qsawrjreda9gm8glg9
```

## Impact

- Users lose AKT with no ACT received in return
- Permanent state bloat in the ledger module
- 29.7% of all ledger records are stuck, indicating this is not rare
- No mechanism exists to clean up these records
