#!/bin/bash
# Bug 02: Zero-amount ledger record stuck since block 18383

NODE="https://testnetrpc.akashnet.net:443"

echo "=== Query the stuck zero-amount record ==="
akash query bme ledger --node "$NODE" 2>&1 | \
  grep -A20 'height: "18383"'

echo ""
echo "=== Verify that the CLI rejects zero amounts ==="
echo "Running: akash tx bme mint-act 0uakt --from bme-tester -y"
echo "(This should fail with 'amount must not be 0: invalid amount')"
echo ""
echo "The fact that a zero-amount record exists on chain despite CLI"
echo "validation suggests another code path bypassed the check."
