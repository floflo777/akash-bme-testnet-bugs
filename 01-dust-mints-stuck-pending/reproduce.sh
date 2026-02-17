#!/bin/bash
# Bug 01: Dust mints permanently stuck in pending
# Run against testnet-8

NODE="https://testnetrpc.akashnet.net:443"
CHAIN="testnet-8"

echo "=== Step 1: Check current stuck records ==="
echo "Counting pending vs total ledger records..."
TOTAL=$(akash query bme ledger --node "$NODE" 2>&1 | grep "total:" | awk '{print $2}' | tr -d '"')
PENDING=$(akash query bme ledger --node "$NODE" 2>&1 | grep -c "ledger_record_status_pending")
echo "Total records: $TOTAL"
echo "Stuck pending: $PENDING"

echo ""
echo "=== Step 2: Show stuck records (dust amounts) ==="
akash query bme ledger --node "$NODE" 2>&1 | \
  grep -B10 "ledger_record_status_pending" | \
  grep -E "(height|amount|status)" | head -30

echo ""
echo "=== Step 3: To reproduce, run: ==="
echo "akash tx bme mint-act 1uakt --from <wallet> --node $NODE --chain-id $CHAIN -y"
echo ""
echo "Then wait 2+ minutes and check:"
echo "akash query bme ledger --owner <your-address> --node $NODE"
echo ""
echo "The record will remain in ledger_record_status_pending permanently."
