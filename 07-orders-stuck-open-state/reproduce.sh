#!/bin/bash
# Bug 07: Orders permanently stuck in open state

NODE="https://testnetrpc.akashnet.net:443"

echo "=== Step 1: Verify deployment 124435 is closed ==="
akash query deployment get \
  --owner akash1qyke2v5rhrjkpctpwav3qm0x42ey3mgw9qlhy6 \
  --dseq 124435 --node "$NODE" 2>&1 | grep -E "state:|settled_at:"

echo ""
echo "=== Step 2: Verify order 124435 is still open ==="
akash query market order list \
  --owner akash1qyke2v5rhrjkpctpwav3qm0x42ey3mgw9qlhy6 \
  --dseq 124435 --node "$NODE" 2>&1 | grep "state:"

echo ""
echo "=== Step 3: Count all open orders on chain ==="
akash query market order list --state open --node "$NODE" -o json --limit 200 2>&1 | \
  python3 -c "
import json,sys
d=json.load(sys.stdin)
orders=d.get('orders',[])
owners=set()
for o in orders:
    owners.add(o.get('id',{}).get('owner',''))
print(f'Open orders: {len(orders)} from {len(owners)} unique owners')
"
