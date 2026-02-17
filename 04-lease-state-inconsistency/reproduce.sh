#!/bin/bash
# Bug 04: All active leases have contradictory state

NODE="https://testnetrpc.akashnet.net:443"

echo "=== Active leases with reason=lease_closed_invalid ==="
INVALID=$(akash query market lease list --state active --node "$NODE" 2>&1 | \
  grep -c "lease_closed_invalid")
ACTIVE=$(akash query market lease list --state active --node "$NODE" 2>&1 | \
  grep -c "state: active")

echo "Active leases: $ACTIVE"
echo "With reason=lease_closed_invalid: $INVALID"
echo ""

echo "=== Sample lease showing contradictory state ==="
akash query market lease list --state active --node "$NODE" 2>&1 | \
  head -45
