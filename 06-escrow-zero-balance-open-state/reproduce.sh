#!/bin/bash
# Bug 06: Escrow payments open with zero balance

NODE="https://testnetrpc.akashnet.net:443"

echo "=== Active leases with escrow details ==="
akash query market lease list --state active --node "$NODE" 2>&1 | \
  grep -A25 "escrow_payment:" | head -60

echo ""
echo "=== Count of open payments with zero balance ==="
echo "Checking all active leases for balance=0 + state=open..."
akash query market lease list --state active --node "$NODE" 2>&1 | \
  grep -B5 -A5 'amount: "0.000000000000000000"' | \
  grep -c "state: open"
